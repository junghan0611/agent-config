#!/usr/bin/env bash
# deploy-db-install — receiver half of deploy-db.sh. Runs on the target (piped over ssh or run
# locally) inside $HOME/repos/gh/andenken/data:  bash -s -- MODE STAGE HOSTED_QUERY ENTRY...
#
#   MODE local    Cyborg: queries embed with local Ollama bge-m3 (fast). Semantic smoke on both axes,
#                 then ~/.env.local gets ANDENKEN_SESSION_PROFILE / ANDENKEN_MD_PROFILE.
#   MODE db-only  every other machine (Andenken probes/hosted-query/README.md, v2026.12.7):
#                 `verify sessions|md --db-only` + provider-free `search-sessions --mode recent`.
#                 No ~/.env.local change. HOSTED_QUERY (or "-") is an operator-approved PUBLIC query:
#                 when given, run it through openrouter-bge-m3-query-1024 on both axes with that
#                 query's SHA-256 as the only allowlist entry (needs the store's attest:query), and
#                 require an unapproved query to be refused. The key and allowlist live only in that
#                 smoke process; nothing persistent is written.
#
# STAGE holds the entries and .sums (sha256sum format, paths relative to the entries).
# Swap = rename old entries into .old-<stage> → rename new entries in → sha256 in place →
# checks again on the live root. Any failure after the first rename puts every old entry back,
# deletes entries the target did not have before, and exits non-zero. Success deletes .old-<stage>.
# Exit: 0 ok, 2 usage, 10 runtime missing, 18 checksum, 19 checks, 20 rollback failed, 75 busy.
set -euo pipefail
MODE="$1"; STAGE="$2"; HOSTED_QUERY="$3"; shift 3; ENTRIES=("$@")
case "$MODE" in local|db-only) ;; *) echo "bad mode $MODE" >&2; exit 2 ;; esac
[ "$HOSTED_QUERY" = - ] || [ "$MODE" = db-only ] || { echo "a hosted query applies to db-only targets only" >&2; exit 2; }
D="$HOME/repos/gh/andenken/data"; A="$HOME/repos/gh/andenken"
cd "$D"
[[ "$STAGE" =~ ^\.incoming-[0-9]{8}T[0-9]{6}-[0-9a-f]{8}$ ]] || { echo "bad stage name" >&2; exit 2; }
[ ${#ENTRIES[@]} -gt 0 ] || { echo "no entries named" >&2; exit 2; }
for e in "${ENTRIES[@]}"; do
	case "$e" in sessions.lance|session-manifest.json|durable-manifest.json|s0-held.json|session-policy.json|md.lance|md-manifest.json) ;;
		*) echo "entry $e is not part of the DB set" >&2; exit 2 ;; esac
done
[ -d "$STAGE" ] && [ ! -L "$STAGE" ] && [ -f "$STAGE/.sums" ] || { echo "stage $STAGE missing" >&2; exit 2; }
[ "$(stat -c %a "$STAGE")" = 700 ] && [ "$(stat -c %u "$STAGE")" = "$(id -u)" ] || { echo "stage $STAGE is not 0700 and owned by this user" >&2; exit 2; }
OLD=".old-${STAGE#.incoming-}"
[ ! -e "$OLD" ] || { echo "$OLD already exists" >&2; exit 2; }

(cd "$STAGE" && sha256sum --quiet --strict -c .sums) || { rm -rf "$STAGE"; echo "staged sha256 mismatch — nothing replaced" >&2; exit 18; }

# Busy: the sessions writer lock, or any Andenken node process (indexer / cli / candidate) on this host.
if pgrep -f "$A/(cli|indexer)\.ts|candidate-build|sync-sessions|warm-local" >/dev/null; then
	echo "an Andenken process is running — nothing replaced" >&2; rm -rf "$STAGE"; exit 75
fi
[ -e .sync-sessions.lock ] || : > .sync-sessions.lock
exec 9<>.sync-sessions.lock
flock -n 9 || { echo "sessions writer lock busy — nothing replaced" >&2; rm -rf "$STAGE"; exit 75; }

# Preflight BEFORE touching anything. Key value is never printed or put in an argv.
KEY=""
if [ "$MODE" = local ]; then
	curl -sf "http://127.0.0.1:11435/api/tags" 2>/dev/null | grep -q '"bge-m3' || { echo "no local Ollama bge-m3 on 127.0.0.1:11435 — nothing replaced" >&2; rm -rf "$STAGE"; exit 10; }
elif [ "$HOSTED_QUERY" != - ]; then
	KEY=$(bash -c 'source "$HOME/.env.local" >/dev/null 2>&1; printf %s "${OPENROUTER_API_KEY:-}"' 2>/dev/null || true)
	[ -n "$KEY" ] || { echo "hosted query requested but no OPENROUTER_API_KEY here — nothing replaced" >&2; rm -rf "$STAGE"; exit 10; }
	QSHA=$(printf %s "$HOSTED_QUERY" | sha256sum | cut -d' ' -f1)
fi
# One Andenken call in a scrubbed environment pinned to a data root ($1): only HOME/PATH survive, the
# rest is set by builtin export inside the subshell. $2 = plain|hosted.
run() {
	local root="$1" kind="$2"; shift 2
	(
		for v in $(compgen -e); do case "$v" in HOME|PATH) ;; *) unset "$v" ;; esac; done
		export ANDENKEN_ENV_MODE=process-only ANDENKEN_DATA="$root" ANDENKEN_DISABLE_RECALL_TRACKING=1
		cd "$A"
		if [ "$MODE" = local ]; then
			export ANDENKEN_SESSION_PROFILE=ollama-bge-m3-1024 ANDENKEN_MD_PROFILE=ollama-bge-m3-1024
		else
			export ANDENKEN_DB_ONLY=1
			if [ "$kind" = hosted ]; then
				for ax in SESSION MD; do
					export "ANDENKEN_${ax}_QUERY_PROFILE=openrouter-bge-m3-query-1024"
					export "ANDENKEN_${ax}_QUERY_API_KEY=$KEY"
					export "ANDENKEN_${ax}_QUERY_PUBLIC_SHA256=$QSHA"
				done
			fi
		fi
		if [ "$1" = verify ]; then exec "$A/run.sh" "$@"; fi
		exec node "$A/node_modules/tsx/dist/cli.mjs" "$A/cli.ts" "$@"
	)
}
count() { python3 -c 'import json,sys; d=json.load(sys.stdin); print(len(d.get("results") or []))' 2>/dev/null || echo 0; }
# All checks for one root; prints one summary line, returns non-zero on any failure.
checks() {
	local root="$1" n s m
	n=$(run "$root" plain search-sessions probe --mode recent --limit 3 2>/dev/null | count)
	[ "$n" -ge 1 ] || { echo "recent read returned no rows"; return 1; }
	if [ "$MODE" = local ]; then
		s=$(run "$root" plain search-sessions "memory corpus" --limit 3 2>/dev/null | count)
		m=$(run "$root" plain search-md "memory" --limit 3 2>/dev/null | count)
		[ "$s" -ge 1 ] && [ "$m" -ge 1 ] || { echo "semantic (ollama) sessions=$s md=$m"; return 1; }
		echo "recent $n rows; semantic (ollama) sessions $s, md $m rows"; return 0
	fi
	run "$root" plain verify sessions --db-only >/dev/null 2>&1 || { echo "verify sessions --db-only failed"; return 1; }
	run "$root" plain verify md --db-only >/dev/null 2>&1 || { echo "verify md --db-only failed"; return 1; }
	if [ "$HOSTED_QUERY" = - ]; then
		echo "db-only verify sessions+md ok; recent $n rows; stored recent only — semantic not enabled"; return 0
	fi
	s=$(run "$root" hosted search-sessions "$HOSTED_QUERY" --limit 3 2>/dev/null | count)
	m=$(run "$root" hosted search-md "$HOSTED_QUERY" --limit 3 2>/dev/null | count)
	[ "$s" -ge 1 ] && [ "$m" -ge 1 ] || { echo "hosted approved query sessions=$s md=$m"; return 1; }
	for axis in search-sessions search-md; do
		if run "$root" hosted "$axis" "$HOSTED_QUERY (unapproved)" --limit 1 >/dev/null 2>&1; then
			echo "unapproved hosted query was not refused ($axis)"; return 1
		fi
	done
	echo "db-only verify sessions+md ok; recent $n rows; hosted approved query sessions $s, md $m rows; unapproved refused"
}
if ! out=$(checks "$D/$STAGE"); then rm -rf "$STAGE"; echo "staged DB checks failed ($MODE): $out — nothing replaced" >&2; exit 19; fi
echo "staged DB checks ($MODE): $out"
mkdir "$OLD"
NEW_ONLY=()  # entries this target did not have before: rollback deletes them
rollback() {
	local ok=0 e
	for e in "${ENTRIES[@]}"; do
		if [ -e "$OLD/$e" ]; then rm -rf "./$e" && mv "$OLD/$e" "./$e" || ok=1
		elif [[ " ${NEW_ONLY[*]} " == *" $e "* ]]; then rm -rf "./$e" || ok=1; fi
	done
	[ "$ok" -eq 0 ] && rmdir "$OLD" 2>/dev/null || true
	rm -rf "$STAGE"
	return $ok
}
fail() { local code=$1; shift; echo "$*" >&2; rollback || { echo "ROLLBACK FAILED — old entries remain in $D/$OLD" >&2; exit 20; }; echo "rolled back to the previous DB set" >&2; exit "$code"; }

for e in "${ENTRIES[@]}"; do
	if [ -e "./$e" ]; then mv "./$e" "$OLD/$e" || fail 18 "could not move old $e aside"; else NEW_ONLY+=("$e"); fi
done
for e in "${ENTRIES[@]}"; do mv "$STAGE/$e" "./$e" || fail 18 "move of $e failed"; done
sha256sum --quiet --strict -c "$STAGE/.sums" || fail 18 "in-place sha256 mismatch"

out=$(checks "$D") || fail 19 "live DB checks failed ($MODE): $out"
echo "live DB checks ($MODE): $out"

# Both profile lines are written in ONE rename: a temp file next to the real ~/.env.local (symlink
# followed) gets the full new content, then `mv` replaces it. A failure before the rename leaves the
# file untouched; nothing can end with only one of the two lines updated.
write_env() {
	local env tmp
	env=$(readlink -f "$HOME/.env.local") || return 1
	[ ! -d "$env" ] || return 1
	tmp=$(mktemp "$env.deploy-XXXXXX") || return 1
	{ [ -e "$env" ] && cat "$env" || true; } | grep -v -E '^export (ANDENKEN_SESSION_PROFILE|ANDENKEN_MD_PROFILE)=' > "$tmp" || true
	printf 'export ANDENKEN_SESSION_PROFILE=%s\nexport ANDENKEN_MD_PROFILE=%s\n' ollama-bge-m3-1024 ollama-bge-m3-1024 >> "$tmp" || { rm -f "$tmp"; return 1; }
	if [ -e "$env" ]; then chmod --reference="$env" "$tmp"; else chmod 600 "$tmp"; fi || { rm -f "$tmp"; return 1; }
	mv -f "$tmp" "$env" || { rm -f "$tmp"; return 1; }
}
if [ "$MODE" = local ]; then write_env || fail 19 "could not write the profile to ~/.env.local"; fi
rm -rf "$OLD" "$STAGE"
echo "installed in $D ($MODE); old generation deleted$([ "$MODE" = local ] && echo "; ~/.env.local profiles = ollama-bge-m3-1024" || echo "; ~/.env.local untouched")"
