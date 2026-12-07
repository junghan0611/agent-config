#!/usr/bin/env bash
# deploy-db — install the verified memory DB set into the SAME path on every machine.
#
#   deploy-db.sh [--from DIR] [--dry-run] [--hosted-query TEXT] TARGET...
#
# TARGET is `local` or an ssh alias (oracle, thinkpad, ...). `local` (Cyborg) installs in mode local:
# queries embed with local Ollama bge-m3 (fast, GLG 2026-12-07). Every ssh target installs in mode
# db-only (Andenken v2026.12.7 probes/hosted-query/README.md): db-only verify + provider-free recent,
# no ~/.env.local change. --hosted-query adds a smoke of ONE operator-approved PUBLIC query through
# OpenRouter BGE-M3 on db-only targets (needs that store's attest:query); never pass a private query.
#
# Every machine receives the set at the same path, $HOME/repos/gh/andenken/data. Readers on a db-only
# machine still need the contract's process settings (ANDENKEN_ENV_MODE=process-only,
# ANDENKEN_DB_ONLY=1, ANDENKEN_DATA=<that path>); this script does not configure them.
# The set is exactly the sessions and Garden axes:
#
#   sessions.lance session-manifest.json durable-manifest.json s0-held.json
#   session-policy.json md.lance md-manifest.json
#
# Everything else in data/ (openclaw.lance, recalls.jsonl, locks) is left alone. The receiver
# (deploy-db-install.sh, piped over ssh) checks the staged copy first, swaps under the sessions
# writer lock, checks the live root again, and rolls back on any failure.
set -euo pipefail

FROM="$HOME/repos/gh/andenken/data"
DRY=0
HOSTED=-
TARGETS=()
while [ $# -gt 0 ]; do
	case "$1" in
		--from) FROM="$2"; shift 2 ;;
		--dry-run) DRY=1; shift ;;
		--hosted-query) HOSTED="$2"; [ -n "$HOSTED" ] && [ "$HOSTED" != - ] || { echo "deploy-db: empty --hosted-query" >&2; exit 2; }; shift 2 ;;
		-h|--help) sed -n '2,22p' "$0"; exit 0 ;;
		-*) echo "deploy-db: unknown flag $1" >&2; exit 2 ;;
		*) TARGETS+=("$1"); shift ;;
	esac
done
[ ${#TARGETS[@]} -gt 0 ] || { echo "deploy-db: name at least one TARGET (local or ssh alias)" >&2; exit 2; }
if [ "$HOSTED" != - ]; then
	for T in "${TARGETS[@]}"; do [ "$T" != local ] || { echo "deploy-db: --hosted-query applies to ssh (db-only) targets, not local" >&2; exit 2; }; done
fi

SET=(sessions.lance session-manifest.json durable-manifest.json s0-held.json session-policy.json md.lance md-manifest.json)
REQUIRED=("${SET[@]}")
INSTALL="$(dirname "$(readlink -f "$0")")/deploy-db-install.sh"
for e in "${REQUIRED[@]}"; do
	[ -e "$FROM/$e" ] || { echo "deploy-db: $FROM/$e is missing — not a complete DB set" >&2; exit 2; }
done
PRESENT=()
for e in "${SET[@]}"; do [ -e "$FROM/$e" ] && PRESENT+=("$e"); done

SUMS=$(mktemp); trap 'rm -f "$SUMS"' EXIT
(cd "$FROM" && find "${PRESENT[@]}" -type f -print0 | sort -z | xargs -0 sha256sum) > "$SUMS"
echo "set: ${PRESENT[*]} ($(wc -l < "$SUMS") files, $(du -shc "${PRESENT[@]/#/$FROM/}" | tail -1 | cut -f1)) from $FROM"
echo "set sha256: $(sha256sum "$SUMS" | cut -c1-16)"
[ "$DRY" -eq 1 ] && { echo "dry-run: nothing copied"; exit 0; }

for T in "${TARGETS[@]}"; do
	STAGE=".incoming-$(date +%Y%m%dT%H%M%S)-$(head -c4 /dev/urandom | od -An -tx1 | tr -d ' \n')"
	echo "== $T"
	if [ "$T" = local ]; then
		D="$HOME/repos/gh/andenken/data"; mkdir -m 700 "$D/$STAGE"
		for e in "${PRESENT[@]}"; do cp -a "$FROM/$e" "$D/$STAGE/"; done
		cp "$SUMS" "$D/$STAGE/.sums"
		bash "$INSTALL" local "$STAGE" - "${PRESENT[@]}"
	else
		ssh -o BatchMode=yes "$T" "mkdir -m 700 repos/gh/andenken/data/$STAGE"
		(cd "$FROM" && rsync -a "${PRESENT[@]}" "$T:repos/gh/andenken/data/$STAGE/")
		rsync -a "$SUMS" "$T:repos/gh/andenken/data/$STAGE/.sums"
		ssh -o BatchMode=yes "$T" bash -s -- db-only "$STAGE" "$(printf %q "$HOSTED")" "${PRESENT[@]}" < "$INSTALL"
	fi
done
