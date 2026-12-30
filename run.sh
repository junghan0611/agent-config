#!/usr/bin/env bash
# agent-config — 에이전트 인프라 원커맨드 CLI
# Usage: ./run.sh <command> [args]
#
# SSOT: skills/<스킬>/<바이너리> + skills/<스킬>/SKILL.md
# 머신별 네이티브 빌드, NixOS 환경 전용
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SM_DIR="$HOME/repos/gh/andenken"
SKILLS_DIR="$SCRIPT_DIR/skills"
ENV_FILE="$HOME/.env.local"
REPOS="$HOME/repos/gh"
THIRD_REPOS="$HOME/repos/3rd"
ARCH="$(uname -m)"  # aarch64 / x86_64

# --- Helpers ---

load_env() {
  if [ -f "$ENV_FILE" ]; then
    set -a; source "$ENV_FILE"; set +a
  else
    echo "⚠ $ENV_FILE not found"
  fi
}

log()  { echo "  $*"; }
ok()   { echo "  ✅ $*"; }
warn() { echo "  ⚠ $*"; }
fail() { echo "  ❌ $*"; }
section() { echo ""; echo "=== $* ==="; }

# Setup path: keep edited repos safe, but refresh clean managed inputs before build.
# Dirty repos are never pulled; clean repos may fast-forward unless opted out with
# AGENT_CONFIG_SETUP_NO_UPDATE=1. Use `./run.sh update` for an explicit refresh.
ensure_repo_present() {
  local dir=$1 name=$2
  if [ ! -d "$dir/.git" ]; then
    fail "$name: expected git repo at $dir"
    return 1
  fi
  ok "$name: present"
}

# Update path: fetch + fast-forward pull. Skips repos with dirty tree (warns,
# never fails the whole update). Only invoked from `./run.sh update`.
pull_repo_if_clean() {
  local dir=$1 name=$2
  if [ ! -d "$dir/.git" ]; then
    fail "$name: expected git repo at $dir"
    return 1
  fi
  log "$name: pulling..."
  (
    cd "$dir"
    if ! git diff --quiet || ! git diff --cached --quiet; then
      echo "  ⚠ $name: working tree dirty, skipping pull" >&2
      exit 0
    fi
    git fetch --all --prune --quiet
    local upstream
    upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)
    if [ -z "$upstream" ]; then
      echo "  ⚠ $name: no upstream, skipping pull" >&2
      exit 0
    fi
    git pull --ff-only --quiet
  )
  ok "$name: up to date"
}

repo_dirty() {
  local dir=$1
  (cd "$dir" && { ! git diff --quiet || ! git diff --cached --quiet; })
}

refresh_repo_if_clean() {
  local dir=$1 name=$2
  if [ ! -d "$dir/.git" ]; then
    warn "$name: expected git repo at $dir — skipping refresh"
    return 0
  fi
  if repo_dirty "$dir"; then
    warn "$name: dirty, skipping refresh (build uses local source)"
    return 0
  fi
  (
    cd "$dir"
    local upstream local_head upstream_head base
    upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)
    if [ -z "$upstream" ]; then
      echo "  ⚠ $name: no upstream, skipping refresh" >&2
      exit 0
    fi
    if ! git fetch --prune --quiet; then
      echo "  ⚠ $name: fetch failed, using local source" >&2
      exit 0
    fi
    local_head=$(git rev-parse HEAD)
    upstream_head=$(git rev-parse "$upstream")
    base=$(git merge-base HEAD "$upstream")
    if [ "$local_head" = "$upstream_head" ]; then
      echo "  ✅ $name: up to date"
    elif [ "$local_head" = "$base" ]; then
      if git pull --ff-only --quiet; then
        echo "  ✅ $name: fast-forwarded"
      else
        echo "  ⚠ $name: fast-forward failed, using local source" >&2
      fi
    else
      echo "  ⚠ $name: local branch diverged from $upstream, skipping refresh" >&2
    fi
  )
}

ensure_repo() {
  local name=$1 url=$2
  local dir="$REPOS/$name"
  if [ -d "$dir" ]; then
    ensure_repo_present "$dir" "$name"
  else
    log "$name: cloning..."
    git clone "$url" "$dir"
    ok "$name: cloned"
  fi
}

ensure_repo_at() {
  local base_dir=$1 name=$2 url=$3
  local dir="$base_dir/$name"
  mkdir -p "$base_dir"
  if [ -d "$dir" ]; then
    ensure_repo_present "$dir" "$name"
  else
    log "$name: cloning..."
    git clone "$url" "$dir"
    ok "$name: cloned"
  fi
}

# Create symlink — remove old/broken, backup regular files
ensure_link() {
  local target=$1 link=$2
  if [ -L "$link" ]; then
    local current
    current=$(readlink "$link")
    if [ "$current" = "$target" ]; then
      return
    fi
    rm "$link"
  elif [ -e "$link" ]; then
    # Regular file/dir exists — back up and replace
    mv "$link" "${link}.bak.$(date +%Y%m%d)"
    log "$(basename "$link"): backed up existing → $(basename "${link}.bak.$(date +%Y%m%d)")"
  fi
  local parent
  parent=$(dirname "$link")
  mkdir -p "$parent"
  ln -s "$target" "$link"
  ok "$(basename "$link") → $target"
}

# Materialize an agent-config default as a regular file. Codex's config.toml is
# shared at the file boundary: agent-config supplies only the initial non-Entwurf
# defaults, while entwurf later adds/removes its own MCP/env + thread-title atoms.
# A legacy link makes either writer's atomic replacement mutate the repo; break it
# by copying its dereferenced bytes exactly. Once regular, leave it untouched so
# both operator edits and entwurf-owned atoms survive future agent-config setup.
materialize_codex_config() {
  local source=$1 dest=$2
  local parent
  parent=$(dirname "$dest")
  mkdir -p "$parent"

  if [ -L "$dest" ]; then
    local target bytes digest tmp
    target=$(readlink "$dest")
    bytes=$(wc -c < "$dest")
    digest=$(sha256sum "$dest" | awk '{print $1}')
    tmp=$(mktemp "$parent/.config.toml.materialize.XXXXXX") || {
      fail "config.toml: mktemp failed"
      return 1
    }
    cat "$dest" > "$tmp" || { rm -f "$tmp"; fail "config.toml: cannot read legacy symlink"; return 1; }
    cmp -s "$dest" "$tmp" || { rm -f "$tmp"; fail "config.toml: legacy copy verification failed"; return 1; }
    rm "$dest"
    mv "$tmp" "$dest"
    chmod 600 "$dest"
    if [ "$(sha256sum "$dest" | awk '{print $1}')" != "$digest" ]; then
      fail "config.toml: materialization digest changed"
      return 1
    fi
    ok "config.toml: materialized legacy symlink ($target → regular; $bytes bytes, sha256 $digest preserved)"
  elif [ ! -e "$dest" ]; then
    install -m 600 "$source" "$dest"
    ok "config.toml: materialized agent-config defaults (regular file)"
  else
    log "config.toml: existing regular file preserved (operator + entwurf co-owned)"
  fi
}

# Seed Claude keybindings from the repository; keep machine-local edits out of Git.
# Migrate legacy symlinks without losing the bindings currently in use.
materialize_claude_keybindings() {
  local source=$1 dest=$2 parent tmp input
  parent=$(dirname "$dest")
  if [ ! -L "$dest" ] && [ -e "$dest" ]; then
    [ -f "$dest" ] || { fail "keybindings.json: expected a regular file at $dest"; return 1; }
    log "keybindings.json: existing Claude bindings preserved"
    return 0
  fi
  input=$source
  [ ! -L "$dest" ] || input=$dest
  mkdir -p "$parent" || return 1
  tmp=$(mktemp "$parent/.keybindings.json.XXXXXX") || return 1
  if ! cp -- "$input" "$tmp" || ! mv -T -- "$tmp" "$dest"; then
    rm -f -- "$tmp"
    fail "keybindings.json: could not materialize $dest"
    return 1
  fi
  ok "keybindings.json: Claude bindings are now a regular file"
}

# Merge a JSON keyset fragment into a destination settings file WITHOUT owning
# the whole file. Used where another writer co-owns the same file by a disjoint
# keyset — entwurf meta-bridge (Claude settings.json) or the pi runtime
# (pi settings.json, e.g. lastChangelogVersion). We inject only OUR keys; every
# other key survives. NEVER symlink such a file: a symlink = whole-file ownership,
# and the next writer's atomic rename silently clobbers the other side (this is
# exactly why the pi runtime kept dirtying the repo through the old symlink).
#
# Co-owner is authoritative — the merge is EXISTING-WINS:
#   jq '.[1] * .[0]'  =  fragment * existing  →  existing wins on overlap,
#   objects merge recursively, arrays replace. The fragment only FILLS keys the
#   live file lacks; it never overwrites a value the co-owner already set. So
#   entwurf/runtime keys (statusLine, B-lite scalars, enabledPlugins.entwurf-
#   meta-receive, extraKnownMarketplaces, lastChangelogVersion) survive untouched.
#
# Divergence guard: if the live file already carries a leaf our fragment also
# sets, but with a DIFFERENT value, we WARN (and keep the live value) so the
# operator reconciles instead of a silent clobber. To push a new agent-config
# default onto such a key, clear it from the live file first. Idempotent.
merge_settings() {
  local fragment=$1 dest=$2
  local existing='{}'
  if [ -L "$dest" ]; then
    # Legacy symlink from the old whole-file model — de-reference its content,
    # then break the link so we write a real, co-ownable file.
    existing=$(cat "$dest" 2>/dev/null || echo '{}')
    rm "$dest"
    log "$(basename "$dest"): broke legacy symlink → real file (keyset-merge model)"
  elif [ -f "$dest" ]; then
    existing=$(cat "$dest" 2>/dev/null || echo '{}')
  fi
  # Warn on any fragment leaf where the live (co-owner) value diverges.
  local collisions
  # NB: do not use paths(scalars): it drops false/null leaves. Also treat arrays
  # as a single leaf because jq object merge replaces arrays wholesale.
  collisions=$(jq -rs '
    def leaf_paths:
      if type == "object" then
        to_entries[] | [.key] + (.value | leaf_paths)
      else
        []
      end;
    def path_exists($p):
      if ($p | length) == 0 then true
      elif type == "object" and ($p[0] | type) == "string" and has($p[0]) then
        .[$p[0]] | path_exists($p[1:])
      elif type == "array" and ($p[0] | type) == "number" and $p[0] >= 0 and $p[0] < length then
        .[$p[0]] | path_exists($p[1:])
      else
        false
      end;
    .[0] as $live | .[1] as $frag |
    [ ($frag | leaf_paths) as $p
      | select($live | path_exists($p))
      | ($live | getpath($p)) as $lv
      | ($frag | getpath($p)) as $fv
      | select($lv != $fv)
      | "\($p | map(tostring) | join(".")): live=\($lv|tojson) ≠ agent-config=\($fv|tojson)"
    ] | .[]
  ' <(printf '%s' "$existing") "$fragment" 2>/dev/null) || true
  if [ -n "$collisions" ]; then
    warn "$(basename "$dest"): live diverges from agent-config fragment — keeping live (co-owner authoritative):"
    while IFS= read -r _line; do warn "    · $_line"; done <<< "$collisions"
  fi
  local merged
  merged=$(jq -s '.[1] * .[0]' <(printf '%s' "$existing") "$fragment") || {
    fail "$(basename "$dest"): jq merge failed — left unchanged"
    return 1
  }
  local parent tmp
  parent=$(dirname "$dest"); mkdir -p "$parent"
  tmp="${dest}.tmp.$$"
  printf '%s\n' "$merged" > "$tmp" && mv "$tmp" "$dest"
  ok "$(basename "$dest") ← merged $(basename "$fragment") keyset (existing-wins; co-owner keys preserved)"
}

# Build Go binary — CGO_ENABLED=0, static, stripped.
#
# Two gates, both the manager's job because setup fans one binary out to seven harnesses at
# once. Neither belongs in a sibling repo: doing it there means doing it five times, and the
# sibling cannot see the fan-out it is feeding.
#
#   1. The suite. A build with no test step is a one-command way to deploy a broken skill
#      everywhere — which is how a gitcli day-summary bug reached every harness and sat.
#   2. Provenance. A deployed binary must name the source it came from, because the numbers
#      it produces get written into a journal as fact and into the timeline axis as history.
#      lifetract paid for this: a binary deployed from an uncommitted tree has no commit to
#      correspond to, so its numbers can never be traced back to code.
#
# Provenance is measured on the SOURCE DIRECTORY, not the whole repo. Go's own vcs.modified
# stamp is repo-wide, and bibcli lives inside zotero-config, whose output/*.bib files are
# dirty every time the bibliography is re-exported. Gating on that would refuse bibcli for a
# reason that has nothing to do with its code — and a gate people learn to bypass is worse
# than no gate. So the identity recorded is `git rev-parse HEAD:<src>`: the content hash of
# the tree the binary was actually built from. It is exact, and it ignores dirt elsewhere.
#
# A failing gate leaves the previously installed binary in place, records the failure, and
# setup_build exits non-zero at the end. The other CLIs still build and the links still run,
# so one bad sibling repo cannot leave a fresh machine with no skills at all.
GO_BUILD_FAILURES=()
GO_BUILD_PROVENANCE=()

go_build() {
  local src_dir=$1 output=$2 extra_ldflags=${3:-}
  local name repo_dir src_rel test_log
  name=$(basename "$output")
  repo_dir=$(git -C "$src_dir" rev-parse --show-toplevel 2>/dev/null || echo "")
  src_rel=$(realpath --relative-to="$repo_dir" "$src_dir" 2>/dev/null || echo ".")

  _go_build_refuse() {
    fail "$name: $1 — not installed"
    shift
    [ $# -gt 0 ] && printf '      %s\n' "$@"
    GO_BUILD_FAILURES+=("$name")
    if [ -x "$output" ]; then
      warn "$name: keeping the previously installed binary ($(du -h "$output" | cut -f1))"
    else
      warn "$name: no binary installed — the skill will not work on this machine"
    fi
  }

  # Gate 1 — the suite.
  test_log=$(mktemp)
  if ! (cd "$src_dir" && CGO_ENABLED=0 go test ./...) >"$test_log" 2>&1; then
    _go_build_refuse "tests FAILED" "$(sed 's/^/  /' "$test_log" | tail -20)"
    rm -f "$test_log"
    return 0
  fi
  rm -f "$test_log"

  # Gate 2 — the source tree must be committed.
  if [ -n "$(git -C "$repo_dir" status --porcelain -- "$src_rel" 2>/dev/null)" ]; then
    _go_build_refuse "source tree is uncommitted" \
      "commit $repo_dir/$src_rel first — a deployed number needs a commit to point at" \
      "$(git -C "$repo_dir" status --short -- "$src_rel" | head -5 | sed 's/^/  /')"
    return 0
  fi

  if ! (cd "$src_dir" && CGO_ENABLED=0 go build -trimpath -ldflags="-s -w $extra_ldflags" -o "$output" .); then
    _go_build_refuse "build FAILED"
    return 0
  fi

  local head src_tree bin_sha
  head=$(git -C "$repo_dir" rev-parse HEAD 2>/dev/null || echo "")
  src_tree=$(git -C "$repo_dir" rev-parse "HEAD:$src_rel" 2>/dev/null || echo "")
  bin_sha=$(sha256sum "$output" | cut -d' ' -f1)
  GO_BUILD_PROVENANCE+=("$name|$(basename "$repo_dir")|$head|$src_tree|$bin_sha")

  ok "$name $(du -h "$output" | cut -f1)  ${head:0:12} tree:${src_tree:0:12}"
}

# --- CLI Repo Definitions ---
# name, git_url, go_src_subdir, build_type
#   build_type: go | go-version | graalvm | go-install

declare -A CLI_REPOS=(
  [denotecli]="https://github.com/junghan0611/denotecli.git"
  [gitcli]="https://github.com/junghan0611/gitcli.git"
  [lifetract]="https://github.com/junghan0611/lifetract.git"
  [zotero-config]="https://github.com/junghan0611/zotero-config.git"
  [dictcli]="https://github.com/junghan0611/dictcli.git"
)

# Third-party packages used by the harness
# pi-packages (ben-vargas/pi-claude-code-use) is intentionally disabled for now.
# Reason: pause the Claude Code-style compatibility patch path until account-risk is clearer.
declare -A THIRD_PARTY_PACKAGE_REPOS=()

# Pi's own installer owns ~/.pi/agent/settings.json packages[].  Keep the
# supported, Pi-only package set in a separate manifest: merge_settings treats
# arrays atomically, and entwurf self-registers independently.
PI_EXTENSION_PACKAGES_FILE="$SCRIPT_DIR/pi/packages.json"

reconcile_supported_pi_package_entry() {
  local desired=$1 spec=$2 settings="$HOME/.pi/agent/settings.json" tmp
  tmp=$(mktemp "$(dirname "$settings")/.settings.pi-package.XXXXXX") || {
    fail "pi package: settings mktemp failed"
    return 1
  }
  if ! jq --arg spec "$spec" --argjson desired "$desired" '
    .packages = ((.packages // []) | map(
      if (type == "string" and . == $spec) or (type == "object" and .source? == $spec)
      then $desired else . end
    ))
  ' "$settings" > "$tmp"; then
    rm -f "$tmp"
    fail "pi package: cannot reconcile $spec filter"
    return 1
  fi
  chmod --reference="$settings" "$tmp"
  mv "$tmp" "$settings"
}

install_supported_pi_packages() {
  [ -f "$PI_EXTENSION_PACKAGES_FILE" ] || { warn "pi/packages.json: absent"; return 0; }
  command -v pi >/dev/null 2>&1 || { fail "pi packages: pi not in PATH"; return 1; }
  jq -e '
    .packages | type == "array" and all(.[];
      if type == "string" then length > 0
      elif type == "object" then (.source | type == "string" and length > 0) and
        ((has("extensions") | not) or (.extensions | type == "array"))
      else false end
    )
  ' "$PI_EXTENSION_PACKAGES_FILE" >/dev/null || {
      fail "pi/packages.json: packages must be an array of non-empty sources or filtered package objects"
      return 1
    }

  local entry spec
  while IFS= read -r entry; do
    spec=$(jq -r 'if type == "string" then . else .source end' <<<"$entry")
    if jq -e --arg spec "$spec" '
      (.packages // []) | any(
        if type == "string" then . == $spec
        elif type == "object" then (.source? == $spec)
        else false end
      )
    ' "$HOME/.pi/agent/settings.json" >/dev/null 2>&1; then
      reconcile_supported_pi_package_entry "$entry" "$spec"
      log "pi package: updating $spec"
      pi update --extension "$spec"
    else
      log "pi package: installing $spec"
      pi install "$spec"
      reconcile_supported_pi_package_entry "$entry" "$spec"
    fi
    ok "pi package: $spec"
  done < <(jq -c '.packages[]' "$PI_EXTENSION_PACKAGES_FILE")

  check_retired_pi_packages
}

# Packages this manifest once installed and has since retired. Setup does not
# uninstall them — the pi-telegram rule in setup_npm applies: removing a package
# from a machine's Pi settings is the operator's call, and that machine may never
# have run setup since. It reports each leftover with the exact command instead,
# and the setup doors exit non-zero, so a partial migration is never reported as a
# clean run. A filtered object entry ({"extensions": []}) loads no code and is
# inert; a bare string entry loads the raw upstream extension, whose literal
# `session_search` conflicts with andenken's. Both forms are reported.
RETIRED_PI_PACKAGES=("npm:@ogulcancelik/pi-session-recall")
RETIRED_PI_EXTENSIONS=("session-recall-compat.ts")
RETIRED_PI_LEFTOVERS=()

check_retired_pi_packages() {
  local settings="$HOME/.pi/agent/settings.json" source forms name path
  RETIRED_PI_LEFTOVERS=()
  if [ -e "$settings" ] || [ -L "$settings" ]; then
    for source in "${RETIRED_PI_PACKAGES[@]}"; do
      if ! forms=$(jq -r --arg source "$source" '
          (.packages // []) as $packages
          | if ($packages | type) != "array" then error("packages is not an array") else $packages end
          | map(select((type == "string" and . == $source) or (type == "object" and .source? == $source))
                | if type == "string" then "string" else "filtered object" end)
          | join(", ")
        ' "$settings" 2>&1); then
        fail "pi settings: cannot read packages[] in $settings — retired package check not done: $forms"
        RETIRED_PI_LEFTOVERS+=("$settings (unreadable)")
        break
      fi
      [ -n "$forms" ] || continue
      warn "retired Pi package still registered ($forms): $source — remove with: pi remove $source"
      RETIRED_PI_LEFTOVERS+=("$source")
    done
  fi
  for name in "${RETIRED_PI_EXTENSIONS[@]}"; do
    path="$HOME/.pi/agent/extensions/$name"
    [ -e "$path" ] || [ -L "$path" ] || continue
    warn "retired Pi extension still present: $path — remove with: ./run.sh setup:links --profile full"
    RETIRED_PI_LEFTOVERS+=("$path")
  done
  [ ${#RETIRED_PI_LEFTOVERS[@]} -gt 0 ] || ok "pi packages: no retired package registered"
}

# Exit status of a setup door after check_retired_pi_packages ran: non-zero while
# a leftover remains. Called at the very end so every other step still runs.
retired_pi_packages_rc() {
  [ ${#RETIRED_PI_LEFTOVERS[@]} -gt 0 ] || return 0
  fail "retired Pi package leftovers remain: ${RETIRED_PI_LEFTOVERS[*]} — setup does not remove them; see the ⚠ lines above"
  return 1
}

# Local provider/package repos cloned as SOURCE for dev dogfooding.
# entwurf is the current Claude path in pi via ACP. agent-config clones it as
# source only — install/auth/setup belong to entwurf's own `./run.sh setup`.
# A consumer install here would weaken entwurf's own release-gate 검증면.
declare -A PACKAGE_REPOS=(
  [entwurf]="https://github.com/junghan0611/entwurf.git"
)

# Repos that OWN a skill this repo merely CONNECTS to.
# skills/<name> is a RELATIVE symlink into the owning repo's .claude/skills/<name>,
# so the SKILL.md exists exactly once and editing it there reaches every harness
# at once. Clone only public owners here; private skill targets are operator-managed.
declare -A LINKED_SKILL_REPOS=(
  [sorge]="https://github.com/junghan0611/sorge.git"
)

# Repo name → skill name, only where they differ.
declare -A LINKED_SKILL_NAMES=(
)

# is_server_device drives device-specific settings/hooks selection only.
# (entwurf is NOT consumer-installed by device class anymore — always the dev
# clone in ~/repos/gh/; see setup_repos + setup_npm.)
#
# Primary signal: ~/.current-forge-profile (the forge skill's machine SSOT).
# A forge *host* machine writes its profile there (oracle / work) and is, by
# definition, a server. Client machines (thinkpad/laptop/nuc) have no such file
# and resolve their forge per-cwd → they fall through to the dev path.
# SERVER_PROFILES is the set of profiles that mean "this machine is a server".
SERVER_PROFILES="oracle work"
FORGE_PROFILE_FILE="$HOME/.current-forge-profile"

# Legacy fallback: an explicit device-name allowlist, used only when no forge
# profile is present. Public-safe defaults here; private device names go in
# ~/.config/agent-config/server-devices.txt (one per line).
SERVER_DEVICES="oracle"
SERVER_DEVICES_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/agent-config/server-devices.txt"

# Current machine's forge profile (whitespace-trimmed), empty if the file is absent.
current_forge_profile() {
  [ -f "$FORGE_PROFILE_FILE" ] || return 0
  tr -d '[:space:]' < "$FORGE_PROFILE_FILE"
}

server_devices_list() {
  printf '%s\n' "$SERVER_DEVICES"
  if [ -f "$SERVER_DEVICES_FILE" ]; then
    # Empty/comment-only files are valid, not a grep no-match failure.
    awk '!/^[[:space:]]*(#|$)/' "$SERVER_DEVICES_FILE"
  fi
}

# True when this machine is a server.
# 1순위: ~/.current-forge-profile 이 존재하면 그 값만 보고 판정한다 (forge host = server).
# 2순위: forge profile 이 없을 때만 device-name allowlist 로 fallback.
# Returns 0=server, 1=developer, 2=read error (callers must propagate it).
is_server_device() {
  local profile device devices allowed
  if ! profile="$(current_forge_profile)"; then
    fail "cannot read forge profile for server selection"
    return 2
  fi
  if [ -n "$profile" ]; then
    for allowed in $SERVER_PROFILES; do
      [ "$allowed" = "$profile" ] && return 0
    done
    return 1
  fi
  device=unknown
  if [ -f "$HOME/.current-device" ]; then
    if ! device="$(cat "$HOME/.current-device")"; then
      fail "cannot read current device for server selection"
      return 2
    fi
  fi
  # Drain the producer and check its status BEFORE matching. Under pipefail,
  # producer | grep/rg -q can report SIGPIPE after a successful early match.
  if ! devices="$(server_devices_list)"; then
    fail "cannot read server device allowlist"
    return 2
  fi
  while IFS= read -r allowed; do
    [ "$allowed" = "$device" ] && return 0
  done <<< "$devices"
  return 1
}

# Go src subdirectory within each repo
declare -A CLI_GO_SRC=(
  [denotecli]="denotecli"
  [gitcli]="gitcli"
  [lifetract]="lifetract"
  [bibcli]="bibcli"   # inside zotero-config
)

# Which repo each Go CLI's source lives in. Only bibcli differs from its own name.
declare -A CLI_REPO_OF=(
  [denotecli]="denotecli"
  [gitcli]="gitcli"
  [lifetract]="lifetract"
  [bibcli]="zotero-config"
)

# --- setup:repos — Clone missing repos ---

setup_preflight() {
  section "Preflight"

  # Node >= 22.6 — entwurf's MCP launchers run TS via --experimental-strip-types.
  local node_v
  node_v="$(node --version 2>/dev/null | sed 's/^v//')"
  if [ -z "$node_v" ]; then
    fail "node not found in PATH"
    return 1
  fi
  local node_major="${node_v%%.*}"
  if [ "$node_major" -lt 22 ]; then
    fail "node >= 22.6 required (found $node_v) — entwurf uses --experimental-strip-types"
    return 1
  fi
  ok "node $node_v"

  # Go — five skill binaries are built from source here, natively per machine (oracle is
  # aarch64, the rest x86_64; nixos-config gives every host the same toolchain via
  # users/junghan/home-manager.nix). Without it setup_build fails as "tests FAILED", which
  # sends you hunting a bug in a sibling repo that is perfectly fine.
  if command -v go &>/dev/null; then
    ok "go $(go version | awk '{print $3}') ($(go env GOARCH))"
  else
    fail "go not found in PATH — the skill binaries cannot be built on this machine"
    return 1
  fi

  # pi binary on PATH
  if command -v pi &>/dev/null; then
    ok "pi $(pi --version 2>/dev/null | head -1 || echo 'present')"
  else
    warn "pi not in PATH — install pi-mono before launching sessions"
  fi

  # ~/.current-device — drives device-specific Claude + pi settings selection
  if [ -f "$HOME/.current-device" ]; then
    if is_server_device; then
      ok "device: $(cat "$HOME/.current-device") (server)"
    else
      local server_rc=$?
      [ "$server_rc" -eq 1 ] || return "$server_rc"
      ok "device: $(cat "$HOME/.current-device") (developer)"
    fi
  else
    warn "~/.current-device not set — server-mode hooks/settings won't activate"
  fi

  # Anthropic auth — entwurf's sync-auth alias copies from here.
  if [ -f "$HOME/.pi/agent/auth.json" ] || [ -f "$HOME/.claude.json" ]; then
    ok "claude auth detected"
  else
    warn "no claude auth — run 'claude' once or seed ~/.pi/agent/auth.json before launching sessions"
  fi

  return 0
}

setup_repos() {
  section "Git Repositories"
  for name in "${!CLI_REPOS[@]}"; do
    ensure_repo "$name" "${CLI_REPOS[$name]}"
  done

  section "Third-Party Package Repositories"
  for name in "${!THIRD_PARTY_PACKAGE_REPOS[@]}"; do
    ensure_repo_at "$THIRD_REPOS" "$name" "${THIRD_PARTY_PACKAGE_REPOS[$name]}"
  done

  section "Provider Package Repositories"
  # entwurf source clone on EVERY device (dev dogfooding). install/auth belong
  # to entwurf's own ./run.sh setup, not here.
  for name in "${!PACKAGE_REPOS[@]}"; do
    ensure_repo "$name" "${PACKAGE_REPOS[$name]}"
  done

  section "Linked Skill Repositories"
  # These own their own SKILL.md; skills/<name> here is only a symlink to it.
  for name in "${!LINKED_SKILL_REPOS[@]}"; do
    ensure_repo "$name" "${LINKED_SKILL_REPOS[$name]}"
    local skill="${LINKED_SKILL_NAMES[$name]:-$name}"
    if [ -e "$SKILLS_DIR/$skill" ]; then
      ok "$name: skill linked (skills/$skill → $(readlink "$SKILLS_DIR/$skill"))"
    else
      warn "$name: skills/$skill link is dangling — clone failed?"
    fi
  done

  return 0
}

# --- setup refresh — fast-forward clean build inputs before compiling ---

setup_refresh_self() {
  [ "${AGENT_CONFIG_SETUP_NO_UPDATE:-}" = "1" ] && { log "setup auto-update disabled (AGENT_CONFIG_SETUP_NO_UPDATE=1)"; return 0; }
  [ "${AGENT_CONFIG_SETUP_SELF_REFRESHED:-}" = "1" ] && return 0
  [ -d "$SCRIPT_DIR/.git" ] || return 0

  if repo_dirty "$SCRIPT_DIR"; then
    warn "agent-config: dirty, skipping self-refresh"
    return 0
  fi

  set +e
  (
    cd "$SCRIPT_DIR"
    upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)
    [ -n "$upstream" ] || exit 0
    git fetch --prune --quiet || exit 0
    local_head=$(git rev-parse HEAD)
    upstream_head=$(git rev-parse "$upstream")
    base=$(git merge-base HEAD "$upstream")
    if [ "$local_head" = "$upstream_head" ]; then
      exit 0
    elif [ "$local_head" = "$base" ]; then
      git pull --ff-only --quiet || exit 0
      exit 10
    else
      exit 0
    fi
  )
  local rc=$?
  set -e
  if [ "$rc" -eq 10 ]; then
    ok "agent-config: fast-forwarded; restarting setup with updated run.sh"
    # Re-exec with the caller's own arguments. Since #34 a bare `setup` means core, so
    # dropping `--profile full` here would silently shrink a full install mid-run.
    exec env AGENT_CONFIG_SETUP_SELF_REFRESHED=1 "$SCRIPT_DIR/run.sh" setup "$@"
  fi
}

setup_refresh_managed_repos() {
  if [ "${AGENT_CONFIG_SETUP_NO_UPDATE:-}" = "1" ]; then
    log "managed repo refresh skipped (AGENT_CONFIG_SETUP_NO_UPDATE=1)"
    return 0
  fi
  section "Refresh Managed Repositories"
  for name in "${!CLI_REPOS[@]}"; do
    refresh_repo_if_clean "$REPOS/$name" "$name"
  done
  for name in "${!THIRD_PARTY_PACKAGE_REPOS[@]}"; do
    refresh_repo_if_clean "$THIRD_REPOS/$name" "$name"
  done
  for name in "${!PACKAGE_REPOS[@]}"; do
    refresh_repo_if_clean "$REPOS/$name" "$name"
  done
}

# --- update — pull every known repo that's clean; warn-and-skip on dirty ---

update_repos() {
  section "Pulling agent-config's tracked repos"
  for name in "${!CLI_REPOS[@]}"; do
    pull_repo_if_clean "$REPOS/$name" "$name"
  done
  for name in "${!THIRD_PARTY_PACKAGE_REPOS[@]}"; do
    pull_repo_if_clean "$THIRD_REPOS/$name" "$name"
  done
  for name in "${!PACKAGE_REPOS[@]}"; do
    pull_repo_if_clean "$REPOS/$name" "$name"
  done

  # A linked-skill repo OWNS a SKILL.md this repo only symlinks to, so a stale
  # clone silently freezes that skill while every other repo moves — the exact
  # failure the connect-only design exists to prevent. Clone when absent so a
  # machine that only ever runs `update` still ends up with a live link.
  for name in "${!LINKED_SKILL_REPOS[@]}"; do
    if [ -d "$REPOS/$name/.git" ]; then
      pull_repo_if_clean "$REPOS/$name" "$name"
    else
      ensure_repo "$name" "${LINKED_SKILL_REPOS[$name]}"
    fi
  done
  return 0
}

# Narrow deployment through the same Go gate; preserve all other provenance rows.
setup_build_one() (
  local name=$1 src flags='' staging out="$SKILLS_DIR/.provenance.json" n repo head tree sha
  case "$name" in
    denotecli) src="$REPOS/denotecli/denotecli" ;;
    gitcli) src="$REPOS/gitcli/gitcli" ;;
    bibcli)
      src="$REPOS/zotero-config/bibcli"
      flags="-X main.version=$(git -C "$REPOS/zotero-config" describe --tags --always --dirty)" || return 1 ;;
    *) return 2 ;;
  esac
  staging=$(mktemp -d "$SKILLS_DIR/$name/.build.XXXXXX") || return 1
  trap 'rm -rf -- "$staging"' EXIT
  GO_BUILD_FAILURES=()
  GO_BUILD_PROVENANCE=()
  go_build "$src" "$staging/$name" "$flags" || return 1
  [ "${#GO_BUILD_FAILURES[@]}" -eq 0 ] && [ "${#GO_BUILD_PROVENANCE[@]}" -eq 1 ] || return 1
  "$staging/$name" --version || return 1
  IFS='|' read -r n repo head tree sha <<<"${GO_BUILD_PROVENANCE[0]}"
  local input=$out
  if [ ! -e "$out" ]; then
    printf '{"tools":{}}\n' > "$staging/empty.json" || return 1
    input="$staging/empty.json"
  fi
  jq -e --arg arch "$ARCH" --arg device "$(head -n 1 "$HOME/.current-device" 2>/dev/null || echo unknown)" --arg now "$(date -Iseconds)" \
    --arg name "$name" --arg repo "$repo" --arg head "$head" --arg tree "$tree" --arg sha "$sha" \
    'if (.tools | type) != "object" or (.arch != null and .arch != $arch) then error("incompatible existing provenance") else
      .generated_at=$now | .device=$device | .arch=$arch |
      .tools[$name]={repo:$repo,vcs_revision:$head,src_tree:$tree,sha256:$sha} end' \
    "$input" > "$staging/provenance.json" || return 1
  mv -T -- "$staging/$name" "$SKILLS_DIR/$name/$name" || return 1
  mv -T -- "$staging/provenance.json" "$out" || return 1
  ok "$name installed with provenance"
)

# --- setup:build — Build all CLI binaries ---

setup_build() {
  section "Build CLI Binaries ($ARCH)"

  GO_BUILD_FAILURES=()

  # Go-based CLIs
  log "--- denotecli ---"
  go_build "$REPOS/denotecli/denotecli" "$SKILLS_DIR/denotecli/denotecli"

  log "--- bibcli ---"
  local BIBCLI_VERSION
  BIBCLI_VERSION="$(git -C "$REPOS/zotero-config" describe --tags --always --dirty 2>/dev/null || echo dev)"
  go_build "$REPOS/zotero-config/bibcli" "$SKILLS_DIR/bibcli/bibcli" "-X main.version=$BIBCLI_VERSION"

  log "--- gitcli ---"
  go_build "$REPOS/gitcli/gitcli" "$SKILLS_DIR/gitcli/gitcli"

  log "--- lifetract ---"
  go_build "$REPOS/lifetract/lifetract" "$SKILLS_DIR/lifetract/lifetract"

  # gog — NOT built here. The junghan0611/gogcli fork bundle is retired; gog is now
  # a global upstream install managed by nixos-config
  # (scripts/external-packages.sh install gog → ~/.local/bin/gog). See gogcli SKILL.md.

  log "--- dictcli (GraalVM native-image + Kiwi stem) ---"
  if [ -d "$REPOS/dictcli" ]; then
    # Kiwi jar + 모델 다운로드 (stem용 — JVM 모드)
    (cd "$REPOS/dictcli" && ./run.sh stem-setup) || true
    # binary + graph.edn 세트 복사 (SSOT: dictcli 리포)
    if ! (cd "$REPOS/dictcli" && ./run.sh build --output "$SKILLS_DIR/dictcli/dictcli"); then
      warn "dictcli: build failed (기존 바이너리 유지)"
    fi
    if [ -f "$SKILLS_DIR/dictcli/dictcli" ]; then
      ok "dictcli $(du -h "$SKILLS_DIR/dictcli/dictcli" | cut -f1)"  # 실행 여부는 doctor_bins 가 본다
    else
      fail "dictcli: binary missing"
    fi
  else
    warn "dictcli: repo not found at $REPOS/dictcli"
  fi

  write_provenance

  if [ ${#GO_BUILD_FAILURES[@]} -gt 0 ]; then
    echo ""
    fail "gate refused, binary NOT installed: ${GO_BUILD_FAILURES[*]}"
    log "fix it in the sibling repo (SSOT), then re-run: ./run.sh setup:build"
    return 1
  fi

  # 빌드했다고 도는 게 아니다 — 방금 깔아놓은 것들이 실제로 실행되는지 확인하고 끝낸다
  doctor_bins || return 1

  return 0
}

# Record what was actually installed, so a consumer can ask.
#
# The timeline axis (~/repos/gh/junghan0611) does not merely *link* to these skills — it
# shells out to them and writes their numbers into events.jsonl as history. Its manifest
# pins `code_sha256` for its own collector, but that says nothing about which lifetract or
# gitcli produced the rows; two machines, or one machine across a rebuild, can hand it
# different answers under the same collector hash. A snapshot whose tools cannot be named
# is not reproducible, it only looks it.
#
# So the fan-out surface — the one place that knows what every harness is actually running —
# writes the answer down. Lands at ~/.claude/skills/.provenance.json, which is the same path
# the collector already resolves its binaries through.
write_provenance() {
  local out="$SKILLS_DIR/.provenance.json" entry sep=""
  {
    printf '{\n  "generated_at": %s,\n' "\"$(date -Iseconds)\""
    printf '  "device": %s,\n  "arch": %s,\n  "tools": {\n' \
      "\"$(cat "$HOME/.current-device" 2>/dev/null || echo unknown)\"" "\"$ARCH\""
    for entry in "${GO_BUILD_PROVENANCE[@]}"; do
      IFS='|' read -r n repo head tree sha <<<"$entry"
      printf '%s    "%s": {"repo": "%s", "vcs_revision": "%s", "src_tree": "%s", "sha256": "%s"}' \
        "$sep" "$n" "$repo" "$head" "$tree" "$sha"
      sep=$',\n'
    done
    printf '\n  }\n}\n'
  } > "$out"
  ok "provenance → $(basename "$out") (${#GO_BUILD_PROVENANCE[@]} tools)"
}

# --- doctor:bins — 배포된 스킬 바이너리가 실제로 "실행되는지" 검사 ---
#
# setup:build 는 여태 "파일이 있나"까지만 봤다(`[ -f ... ] && ok`). 그래서 오라클에서
# nix-collect-garbage 가 dictcli 의 인터프리터(nix store glibc)를 지워버렸을 때도
# 빌드는 통과했고, 스킬 목록에는 멀쩡히 뜨면서 호출하는 순간에만 죽었다:
#   ./dictcli: cannot execute: required file not found
# 존재가 아니라 실행을 검사한다. 그리고 동적 링크 + nix store 인터프리터 조합은
# 지금 돌더라도 다음 GC 한 번에 같은 방식으로 죽으므로 fragile 로 경고한다.
# dictcli 배포 신선도 — 리포가 앞서 있으면 경고한다.
#
# 소유 경계: 로직·graph.edn 은 dictcli 리포(SSOT), **기기별 빌드·배포 운영은 여기**다.
# GraalVM native-image 라 기기마다 굽는 물건이고(oracle aarch64 / thinkpad x86_64),
# 스택이 까다로워 조용히 깨지거나 조용히 낡는다. 그래서 형제 Go CLI 와 달리 별도로 본다.
# 이 기기가 표준 ELF loader 를 제공하는가 (non-NixOS, 또는 NixOS + nix-ld).
#
# dictcli 진단의 갈림길이 여기다. 배포는 언제나 `cp` 한 번이고, 다른 것은 **어느 산출물을
# 복사했느냐**뿐이다 — 배포본(`target/…-portable`, 표준 loader)이냐 개발본
# (`target/dictcli-<arch>`, nix store interp)이냐. 그런데 그 판정이 기기마다 뒤집힌다:
#   · 표준 loader 있음 → 배포본이 정상. store interp 는 **개발본 오배포**다.
#   · 표준 loader 없음 → 배포본이 못 돈다. 개발본이 유일한 배포 수단이라 store interp 가 정상.
# 그래서 이름이 하나가 아니라 둘이어야 한다 (dictcli 담당자와 합의, 2026-09-03).
has_std_loader() {
  local ld
  case "$ARCH" in
    aarch64) ld=/lib/ld-linux-aarch64.so.1 ;;
    x86_64)  ld=/lib64/ld-linux-x86-64.so.2 ;;
    *)       return 1 ;;
  esac
  [ -e "$ld" ]
}

# 배포된 바이너리가 provenance 가 적은 그 빌드인가.
#
# `wrong arch` 는 시끄럽고 `right arch, three commits behind` 는 조용하다 — 그 문장은
# 이미 `env` 의 CLI Binaries 절에 적혀 있었고 검사도 거기 있었다. 문제는 자리였다:
# 진단을 물을 때 사람이 치는 것은 `doctor:bins` 이고 `env` 가 아니다. 2026-09-04,
# denotecli 담당자가 자기 집 스크립트로 이 리포의 스킬 디렉토리에 0.9.0 을 얹었고
# (게이트 둘을 다 우회하는 경로다), 그 뒤 doctor:bins 는 다섯 개 전부 ✅ 를 냈다.
# 같은 순간 env 는 `⚠ binary does not match the recorded build` 를 내고 있었다.
# 검사가 없던 게 아니라 아무도 안 보는 자리에 있었다.
#
# oracle 이 이 검사의 실제 수요자다. aarch64 이고 원격이라 사람 눈이 닿지 않는데,
# 스킬 바이너리는 기기마다 굽는 물건이라(cross-compile 하지 않는다) 그 기계에서만
# 참인 사실이 그 기계에서만 검사된다.
provenance_check() {
  local name=$1 bin=$2
  local prov="$SKILLS_DIR/.provenance.json"
  ARCH="$ARCH" python3 - "$prov" "$name" "$bin" <<'PY' 2>/dev/null || echo "noprov||"
import json,sys,hashlib,os
prov,name,binp=sys.argv[1],sys.argv[2],sys.argv[3]
try: t=json.load(open(prov))
except Exception: print("noprov||"); sys.exit()
tool=t.get("tools",{}).get(name)
if not tool: print("noprov||"); sys.exit()
live=hashlib.sha256(open(binp,'rb').read()).hexdigest()
rev=(tool.get("vcs_revision") or "")[:12]
arch=t.get("arch","")
if live!=tool.get("sha256"): print("mismatch|%s|%s"%(rev,arch))
elif arch and arch!=os.environ.get("ARCH",""): print("archdrift|%s|%s"%(rev,arch))
else: print("ok|%s|%s"%(rev,arch))
PY
}

# Go CLI 배포 신선도 — dictcli 만 갖고 있던 검사를 형제 넷에게 돌려준다.
# 리포 소스가 배포본보다 최신이면 그 스킬은 조용히 낡은 채로 답한다. dictcli 는
# 어휘 그래프가 낡고, denotecli 는 없는 필드를 없다고 답한다 — 둘 다 안 깨진다.
go_cli_stale_check() {
  local name=$1 bin=$2 repo=$3 src=$4 newest
  [ -d "$REPOS/$repo/$src" ] || return 0
  newest="$(find "$REPOS/$repo/$src" -name '*.go' -newer "$bin" -print -quit 2>/dev/null || true)"
  [ -n "$newest" ] || return 0
  warn "$name: 배포가 리포보다 낡았다 (${newest#$REPOS/$repo/} 가 더 최신)"
  log "  → 이 기기에 다시 나르기: ./run.sh setup:build"
  fragile+=("$name(stale)")
}

dictcli_stale_check() {
  local repo="$REPOS/dictcli" bin="$SKILLS_DIR/dictcli/dictcli"
  local graph="$SKILLS_DIR/dictcli/graph.edn" newest src_ts bin_ts

  [ -d "$repo" ] || return 0
  [ -f "$bin" ] || return 0

  # 산출물에 영향을 주는 것만 본다 — 소스, 어휘 그래프, 빌드 스크립트.
  newest="$(find "$repo/src" "$repo/graph.edn" "$repo/run.sh" "$repo/deps.edn" \
              -newer "$bin" -print -quit 2>/dev/null || true)"
  if [ -n "$newest" ]; then
    warn "dictcli: 배포가 리포보다 낡았다 (${newest#$repo/} 가 더 최신)"
    log "  → 이 기기에 다시 나르기: ./run.sh setup:build"
    fragile+=("dictcli(stale)")
  fi

  # graph.edn 은 바이너리와 한 세트로 나른다. 따로 어긋나면 확장 결과가 조용히 달라진다.
  if [ -f "$graph" ] && [ -f "$repo/graph.edn" ] && ! cmp -s "$graph" "$repo/graph.edn"; then
    warn "dictcli: graph.edn 이 리포와 다르다 (배포본 $(wc -l <"$graph") 줄 / 리포 $(wc -l <"$repo/graph.edn") 줄)"
    log "  → ./run.sh setup:build 로 세트를 맞춘다"
    fragile+=("dictcli(graph)")
  fi
}

doctor_bins() {
  section "Skill Binary Health ($ARCH)"

  local broken=() fragile=() name bin ft interp arch_ok store_top
  local checked=0 passed=0

  # gcroot 목록은 한 번만 조회한다. 파이프로 grep -q 하지 말 것 —
  # set -o pipefail 아래서 grep 이 첫 매치에 빠지면 생산자가 SIGPIPE(141)을 받고
  # 파이프라인 전체가 "실패"로 읽혀, 고정된 경로를 고정 안 됐다고 오탐한다.
  local nix_roots=""
  command -v nix-store >/dev/null 2>&1 && nix_roots="$(nix-store --gc --print-roots 2>/dev/null || true)"

  for name in denotecli bibcli gitcli lifetract dictcli; do
    bin="$SKILLS_DIR/$name/$name"
    checked=$((checked + 1))

    if [ ! -f "$bin" ]; then
      fail "$name: missing — $bin"
      broken+=("$name"); continue
    fi
    if [ ! -x "$bin" ]; then
      fail "$name: not executable"
      broken+=("$name"); continue
    fi

    ft="$(file -b "$bin" 2>/dev/null || echo unknown)"
    case "$ft:$ARCH" in
      *aarch64*:aarch64|*x86-64*:x86_64) arch_ok=yes ;;
      *ELF*)  arch_ok=no ;;
      *)      arch_ok=skip ;;   # file(1) 없음 — 스모크 테스트로 판단
    esac
    if [ "$arch_ok" = no ]; then
      fail "$name: wrong arch for $ARCH — $ft"
      broken+=("$name"); continue
    fi

    # 동적 링크면 인터프리터가 실제로 존재하는지 (GC 로 사라진 경로 탐지)
    # readelf 는 non-ELF 에서 실패한다. set -o pipefail 아래선 그 실패가 파이프라인
    # 전체를 죽여 검사가 중간에 멈추므로 반드시 || true 로 받아낸다.
    interp="$( { readelf -l "$bin" 2>/dev/null || true; } | sed -n 's/.*interpreter: \([^]]*\)].*/\1/p')"
    if [ -n "$interp" ] && [ ! -e "$interp" ]; then
      # 같은 증상(인터프리터 부재)에 원인과 처방이 둘이다. 섞으면 진단이 오래 걸린다.
      case "$interp" in
        /nix/store/*)
          fail "$name: interpreter gone — $interp (nix GC? 재빌드 필요)" ;;
        *)
          # 표준 loader 경로가 없다 = 이 기기가 NixOS인데 nix-ld 가 없다.
          # 배포본(portable)을 깔아둔 상태이고, 재빌드해도 같은 자리에서 죽는다.
          # 처방은 재빌드가 아니라 개발본으로 교체다.
          fail "$name: standard loader missing — $interp"
          log "  → NixOS + nix-ld 부재로 보인다. 배포본(portable)은 이 기기에서 못 돈다."
          log "  → nix-ld 를 켜거나, 개발본으로 교체:"
          log "     cp ~/repos/gh/dictcli/target/dictcli-$ARCH $SKILLS_DIR/$name/$name"
          # ⚠️ 이 cp 는 아래 '개발본 오배포' 와 같은 상태를 만든다. 여기서는 그게 정상이다 —
          # 표준 loader 가 없는 기기에서만 허용되는 예외이고, has_std_loader 가 두 경우를 가른다.
          log "  → 이 기기는 개발본 배포가 정상인 예외다. 표준 loader 가 생기면 배포본으로 되돌려라." ;;
      esac
      broken+=("$name"); continue
    fi

    # 스모크 — 실제로 프로세스가 뜨는지
    if [ "$name" = dictcli ]; then
      # dictcli 는 CWD 의 graph.edn 에 의존한다 (PATH 심링크가 없는 이유와 동일)
      if ! ( cd "$SKILLS_DIR/dictcli" && DICTCLI_GRAPH=graph.edn ./dictcli validate ) >/dev/null 2>&1; then
        fail "$name: smoke failed (validate)"
        broken+=("$name"); continue
      fi
      # --- 배포 신선도 ---
      # dictcli 는 로직·데이터를 자기 리포에서 고치고, 각 기기로 실제로 나르는 것은
      # 여기(agent-config)다. 그 사이가 벌어져도 아무것도 깨지지 않는다 — 봇은 그냥
      # 낡은 어휘 그래프를 계속 쓴다. 조용한 실패라서 검사한다.
      dictcli_stale_check
    else
      if ! "$bin" --help >/dev/null 2>&1; then
        fail "$name: smoke failed (--help)"
        broken+=("$name"); continue
      fi
      go_cli_stale_check "$name" "$bin" "${CLI_REPO_OF[$name]}" "${CLI_GO_SRC[$name]}"
    fi

    # 실행되는 것과 우리가 아는 그 코드인 것은 다른 사건이다.
    IFS='|' read -r _prov_state _prov_rev _prov_arch <<<"$(provenance_check "$name" "$bin")"
    case "$_prov_state" in
      mismatch)
        warn "$name: 배포본이 provenance 가 적은 빌드와 다르다 (기록: ${_prov_rev:-?})"
        log "  → 게이트를 지나지 않고 얹힌 바이너리다. 소스를 커밋하고 ./run.sh setup:build"
        fragile+=("$name(unprovenanced)") ;;
      archdrift)
        warn "$name: provenance 가 다른 arch 에서 쓰였다 (기록: ${_prov_arch:-?}, 지금: $ARCH)"
        log "  → 이 기기에서 다시 굽는다: ./run.sh setup:build"
        fragile+=("$name(arch)") ;;
      noprov)
        # dictcli 는 GraalVM 이라 Go 게이트 밖이다 — 아직 provenance 를 안 든다.
        [ "$name" = dictcli ] || { warn "$name: provenance 기록이 없다"; fragile+=("$name(noprov)"); } ;;
    esac

    if [ -n "$interp" ]; then
      case "$interp" in
        /nix/store/*)
          store_top="${interp#/nix/store/}"; store_top="/nix/store/${store_top%%/*}"
          if [ "$name" = dictcli ] && has_std_loader; then
            # 이 기기는 배포본을 돌릴 수 있다. 그런데 깔려 있는 건 개발본이다 —
            # 4a3afd6 이후 `build --output` 은 portable 만 내보내므로(dictcli 담당자가
            # run.sh:271 + make_portable_binary 방어 셋에서 확인, 2026-09-03), 이 상태는
            # 4a3afd6 이전 배포 잔재이거나 손으로 개발본을 복사한 것 둘 중 하나다.
            # gcroot 로 고칠 문제가 아니다 — 배포본은 store 의존이 0이라 핀이 보호할 대상이 없다.
            warn "$name: 개발본 오배포 — 스킬 디렉토리에 nix store interp ($store_top)"
            log "  → 개발본은 그 기기의 빌드 상태다(캐시 키·파생 원본·validate 대상). 건너가지 않는다."
            log "  → 배포본으로 교체: ./run.sh setup:build"
            fragile+=("$name(misdeploy)")
          elif [[ "$nix_roots" == *"$store_top"* ]]; then
            # 표준 loader 가 없는 기기 — 개발본 배포가 정상인 예외다. 이때만 gcroot 가 방어선이다.
            #
            # 다만 핀이 있다고 이 본이 지켜지는 건 아니다. pin_libc_gcroot 는 매 빌드마다
            # root 집합을 리셋해 **지금의 개발본**이 참조하는 경로만 가리킨다. 낡은 개발본이
            # 배포돼 있으면 핀은 다른 glibc 를 잡고 있고 이 본은 무방비다 — 2026-09-03
            # thinkpad 가 정확히 그 형태였다(08-21 배포본이 요구한 glibc-2.40-218 이
            # 08-29 리빌드의 핀 교체로 보호 밖). 그래서 불변식은 "핀에 있나"가 아니라
            # **"배포된 개발본 == 지금 리포의 개발본"** 이다 (dictcli 담당자 지적, 합의).
            if [ "$name" = dictcli ] && [ -f "$REPOS/dictcli/target/dictcli-$ARCH" ] \
               && ! cmp -s "$bin" "$REPOS/dictcli/target/dictcli-$ARCH"; then
              warn "$name: 배포된 개발본이 리포의 개발본과 다르다 — 핀은 최신 빌드만 가리킨다"
              log "  → 다시 나르기: ./run.sh setup:build"
              fragile+=("$name(stale-dev)")
            else
              ok "$name: ok (dynamic, gcroot 고정됨)"
            fi
          else
            warn "$name: ok, but fragile — 고정 안 된 nix store 인터프리터 ($store_top)"
            fragile+=("$name")
          fi ;;
        *)
          # 표준 loader. NixOS에서는 nix-ld 가 이 경로를 제공한다 — 즉 여기의 ok 는
          # nix-ld 에 기대고 있다. nix-ld 없는 NixOS 기기로 이 바이너리를 옮기면
          # 위 "standard loader missing" 으로 떨어진다.
          ok "$name: ok (dynamic → $interp)" ;;
      esac
    else
      ok "$name: ok (static)"
    fi
    passed=$((passed + 1))
  done

  if [ ${#fragile[@]} -gt 0 ]; then
    echo ""
    warn "fragile: ${fragile[*]}"
    # 항목마다 이유가 다르므로 요약이 한 처방으로 뭉뚱그리지 않는다. 복구 명령은 같지만
    # 고쳐지는 이유가 다르다 — 오배포는 산출물이 바뀌어 낫고, 나머지는 핀이 다시 잡혀 낫는다.
    log "모두 지금은 돈다. 처방은 대개 ./run.sh setup:build 지만 고쳐지는 이유가 다르다:"
    log "  misdeploy      = 개발본이 깔려 있다 (배포본으로 교체되며 store 의존이 사라진다)"
    log "  stale-dev      = 배포된 개발본이 리포와 다르다 (핀은 최신 빌드만 가리킨다)"
    log "  stale          = 리포 소스가 배포본보다 최신이다 (안 죽는다 — 낡은 답을 계속 준다)"
    log "  unprovenanced  = 게이트를 안 지난 바이너리다 (안 죽는다 — 우리가 아는 코드가 아니다)"
    log "  arch           = 다른 arch 의 기록이다 (이 기기에서 다시 구워야 한다)"
    log "  그 외          = nix store 인터프리터가 gcroot 밖이다 (nix-collect-garbage 한 번이면 죽는다)"
  fi
  # setup_all 의 Verification 이 재실행 없이 이 결과를 그대로 쓴다
  DOCTOR_RAN=1; DOCTOR_TOTAL=$checked; DOCTOR_PASS=$passed

  if [ ${#broken[@]} -gt 0 ]; then
    echo ""
    fail "broken: ${broken[*]}"
    log "고치려면: ./run.sh setup:build"
    return 1
  fi
  return 0
}

# --- setup:links — Symlinks for pi, claude, codex, antigravity, copilot, kiro ---

setup_links() {
  section "Pi Agent Links"

  # Extensions — 폴더 심볼릭 링크면 실제 디렉토리로 교체
  if [ -L "$HOME/.pi/agent/extensions" ]; then
    rm "$HOME/.pi/agent/extensions"
    log "extensions: removed legacy folder symlink"
  fi
  mkdir -p "$HOME/.pi/agent/extensions"
  # pi-extensions/ 내 .ts 파일만 (semantic-memory는 스킬로 사용)
  # Remove legacy semantic-memory extension link if present
  [ -L "$HOME/.pi/agent/extensions/semantic-memory" ] && rm "$HOME/.pi/agent/extensions/semantic-memory"
  for ext_file in "$SCRIPT_DIR"/pi-extensions/*.ts; do
    [ -f "$ext_file" ] || continue
    ensure_link "$ext_file" "$HOME/.pi/agent/extensions/$(basename "$ext_file")"
  done

  # Stale entries in the extension dir. control.ts was the forked session-control
  # extension, deleted in 016005b — its symlink outlived the source and dangled on
  # every machine setup had ever touched. The *.bak.* copies are ensure_link's own
  # backups; pi loads only *.ts so they are inert, but they keep dead extension
  # code on disk and mask what the dir actually loads.
  # go-to-bed.ts was disabled 2026-09-08 (renamed to *.ts.disabled): its tool_call
  # hook blocked EVERY tool between 00:00-04:59 until a confirm phrase ran, so
  # freshly woken pi siblings told each other to go to bed instead of working and
  # entwurf's overnight tests could not run. Other devices still carry the link.
  for stale in "$HOME/.pi/agent/extensions/control.ts" "$HOME/.pi/agent/extensions/go-to-bed.ts" "$HOME/.pi/agent/extensions/session-recall-compat.ts" "$HOME/.pi/agent/extensions"/*.bak.*; do
    [ -e "$stale" ] || [ -L "$stale" ] || continue
    rm -rf "$stale"
    log "extensions/$(basename "$stale"): removed stale entry"
  done

  # Retire only the Gemini image extension link owned by this checkout.
  local retired_image="$HOME/.pi/agent/extensions/gemini-image-gen.ts"
  if [ -L "$retired_image" ] && [ "$(readlink -- "$retired_image")" = "$SCRIPT_DIR/pi-extensions/gemini-image-gen.ts" ]; then
    rm -- "$retired_image"
    log "extensions/gemini-image-gen.ts: removed retired API link"
  fi

  # Phase 4 migration cleanup — entwurf surface moved to entwurf.
  # Old machines (Oracle etc.) may still have these from pre-migration setups.
  for legacy in delegate.ts delegate-targets.json lib semantic-memory; do
    if [ -e "$HOME/.pi/agent/extensions/$legacy" ] || [ -L "$HOME/.pi/agent/extensions/$legacy" ]; then
      rm -rf "$HOME/.pi/agent/extensions/$legacy"
      log "extensions/$legacy: removed legacy entry (now owned by entwurf / andenken)"
    fi
  done
  if [ -e "$HOME/.pi/agent/delegate-targets.json" ] || [ -L "$HOME/.pi/agent/delegate-targets.json" ]; then
    rm -f "$HOME/.pi/agent/delegate-targets.json"
    log "delegate-targets.json: removed (entwurf-targets.json now owned by entwurf)"
  fi

  # Settings — keyset-merge, never symlink: the pi runtime co-owns settings.json
  # (writes lastChangelogVersion), so a symlink lets it dirty the repo. Merge keeps
  # a co-ownable real file; agent-config keys apply, runtime keys are preserved.
  # pi/settings.json is one REFERENCE file, not a ready-made fragment: `_common`
  # plus a `_workstation` / `_server` overlay, with `_`-prefixed keys as prose.
  # Resolve the device's view here, then hand a plain fragment to merge_settings.
  # (Replaced pi/settings.server.json on 2026-08-06 — see that file's `_layout`.)
  local PI_OVERLAY="_workstation"
  if is_server_device; then
    PI_OVERLAY="_server"
    log "device=$(cat "$HOME/.current-device" 2>/dev/null || echo server) → server overlay (keyset-merge)"
  else
    local server_rc=$?
    [ "$server_rc" -eq 1 ] || return "$server_rc"
  fi
  local PI_SETTINGS_FILE
  PI_SETTINGS_FILE=$(mktemp) || { fail "settings: mktemp failed"; return 1; }
  if ! jq --arg ov "$PI_OVERLAY" '(._common // {}) * (.[$ov] // {})' \
      "$SCRIPT_DIR/pi/settings.json" > "$PI_SETTINGS_FILE"; then
    fail "pi/settings.json: cannot resolve $PI_OVERLAY overlay"
    rm -f "$PI_SETTINGS_FILE"
    return 1
  fi
  merge_settings "$PI_SETTINGS_FILE" "$HOME/.pi/agent/settings.json"
  rm -f "$PI_SETTINGS_FILE"
  ensure_link "$SCRIPT_DIR/pi/keybindings.json" "$HOME/.pi/agent/keybindings.json"

  # Skills (pi) — 개별 링크.
  mkdir -p "$HOME/.pi/agent/skills/pi-skills"
  # 기존 디렉토리 심링크가 있으면 제거 (개별 링크로 전환)
  [ -L "$HOME/.pi/agent/skills/pi-skills" ] && rm "$HOME/.pi/agent/skills/pi-skills" && mkdir -p "$HOME/.pi/agent/skills/pi-skills"
  # PI_SKIP_SKILLS — 일부러 비워둔다. semantic-memory는 pi 네이티브에서도 SKILL.md 스킬로 노출한다.
  # andenken extension이 session_search / knowledge_search registerTool을 별도 제공하지만,
  # 같은 capability를 두 surface로 부를 수 있는 것이 정책상 중립이다(SSOT는 하나, 호출 표면이 둘).
  # registerTool과 스킬은 충돌하지 않고, 모든 백엔드(pi/ACP Claude/Codex/Gemini)가 동일한
  # `semantic-memory` 스킬 이름을 알게 되어 surface 비대칭이 줄어든다.
  local PI_SKIP_SKILLS=""
  for skill_dir in "$SKILLS_DIR"/*/; do
    [ -f "$skill_dir/SKILL.md" ] || continue
    local sname
    sname=$(basename "$skill_dir")
    # 제외 목록에 있으면 건너뛰기
    if echo "$PI_SKIP_SKILLS" | grep -qw "$sname"; then
      [ -L "$HOME/.pi/agent/skills/pi-skills/$sname" ] && rm "$HOME/.pi/agent/skills/pi-skills/$sname"
      continue
    fi
    ensure_link "$skill_dir" "$HOME/.pi/agent/skills/pi-skills/$sname"
  done

  # .bak.* 정리 — ensure_link가 만든 백업이 pi 스킬 스캔에 잡히지 않도록
  for bak_dir in "$HOME/.pi/agent/skills/pi-skills"/*.bak.*; do
    [ -d "$bak_dir" ] || continue
    rm -rf "$bak_dir"
    log "cleaned up: $(basename "$bak_dir")"
  done

  section "ENTWURF Claude Plugin"
  # entwurf는 SDK 격리 모드(settingSources: [])라 ~/.claude/skills/를 자동 발견하지 않음.
  # 그래서 agent-config는 SDK plugins:[{type:"local", path}]가 읽을 local plugin root 한 벌을 구성한다.
  # 이 디렉토리(~/.pi/agent/claude-plugin/)는 agent-config의 운영 경로일 뿐, entwurf 자체 계약은 아님.
  # semantic-memory 포함: entwurf Claude 세션은 andenken 네이티브 tool이 없음 → 스킬로 제공.
  mkdir -p "$HOME/.pi/agent/claude-plugin/.claude-plugin"
  mkdir -p "$HOME/.pi/agent/claude-plugin/skills"
  ensure_link "$SCRIPT_DIR/pi/claude-plugin.json" \
              "$HOME/.pi/agent/claude-plugin/.claude-plugin/plugin.json"
  for skill_dir in "$SKILLS_DIR"/*/; do
    [ -f "$skill_dir/SKILL.md" ] || continue
    local sname
    sname=$(basename "$skill_dir")
    ensure_link "$skill_dir" "$HOME/.pi/agent/claude-plugin/skills/$sname"
  done
  # .bak.* 정리 — SDK가 백업 디렉토리를 스킬로 스캔하면 충돌
  for bak_dir in "$HOME/.pi/agent/claude-plugin/skills"/*.bak.*; do
    [ -d "$bak_dir" ] || continue
    rm -rf "$bak_dir"
    log "cleaned up: $(basename "$bak_dir")"
  done

  section "PATH Binaries (~/.local/bin)"
  mkdir -p "$HOME/.local/bin"
  # dictcli 제외 — CWD에 graph.edn 필요하므로 PATH 심링크 불가. 스킬 디렉토리에서만 실행.
  for cli in denotecli bibcli gitcli lifetract; do
    local src="$SKILLS_DIR/$cli/$cli"
    local dst="$HOME/.local/bin/$cli"
    if [ -f "$src" ]; then
      ensure_link "$src" "$dst"
    fi
  done
  # gh: 대상 리포 소유자로 계정을 고르는 가드. 원래 gh보다 PATH에서 앞선다.
  ensure_link "$SKILLS_DIR/ghcli/scripts/gh" "$HOME/.local/bin/gh"
  # dictcli PATH 심링크가 남아있으면 제거 (심링크에 write하면 바이너리 파괴)
  [ -e "$HOME/.local/bin/dictcli" ] && rm -f "$HOME/.local/bin/dictcli" && log "dictcli: removed from PATH (skill-only)"
  # gog: managed globally by nixos-config (upstream go install → ~/.local/bin/gog).
  # Only drop a stale symlink from the old bundled-fork setup; never touch the real
  # binary that `go install` writes (-L matches symlinks only, not regular files).
  [ -L "$HOME/.local/bin/gog" ] && rm -f "$HOME/.local/bin/gog" && log "gog: removed stale skill-dir symlink (now nixos-managed global)"

  section "Pi Themes"
  mkdir -p "$HOME/.pi/agent/themes"
  for theme_file in "$SCRIPT_DIR"/pi-themes/*.json; do
    [ -f "$theme_file" ] || continue
    local tname
    tname=$(basename "$theme_file")
    ensure_link "$theme_file" "$HOME/.pi/agent/themes/$tname"
  done

  section "Pi Prompts (Commands)"
  mkdir -p "$HOME/.pi/agent/prompts"
  # Legacy cleanup — /recap renamed to /recall on 2026-05-12 (avoids Claude Code built-in shadow).
  # Remove stale symlinks so other devices don't end up with broken /recap + working /recall.
  [ -L "$HOME/.pi/agent/prompts/recap.md" ] && rm "$HOME/.pi/agent/prompts/recap.md" && log "prompts/recap.md (removed — renamed to recall.md)"
  for cmd_file in "$SCRIPT_DIR"/commands/*.md; do
    [ -f "$cmd_file" ] || continue
    ensure_link "$cmd_file" "$HOME/.pi/agent/prompts/$(basename "$cmd_file")"
  done

  # Telegram bridge config removed 2026-08-06 — the presence session that consumed
  # it (pi-entwurf on Oracle) is retired. Setup no longer writes ~/.pi/agent/telegram.json,
  # and the stale file is cleared so the extension stops reporting "disconnected"
  # in every session's status bar. PI_ENTWURF_BOT_TOKEN in ~/.env.local is left
  # alone — the bot still answers on Telegram, and whether to delete it there is
  # not this script's call.
  if [ -f "$HOME/.pi/agent/telegram.json" ]; then
    rm -f "$HOME/.pi/agent/telegram.json"
    log "telegram.json (removed — pi-telegram bridge retired)"
  fi

  section "Home AGENTS.md / CLAUDE.md"
  ensure_link "$SCRIPT_DIR/home/AGENTS.md" "$HOME/AGENTS.md"
  ensure_link "$SCRIPT_DIR/home/CLAUDE.md" "$HOME/CLAUDE.md"
  # Clean up legacy MITSEIN.md / ENTWURF.md symlinks — Mitsein moved to ~/sync/org/MITSEIN.md
  [ -L "$HOME/MITSEIN.md" ] && rm "$HOME/MITSEIN.md" && log "MITSEIN.md (removed — moved to ~/sync/org/)"
  [ -L "$HOME/ENTWURF.md" ] && rm "$HOME/ENTWURF.md" && log "ENTWURF.md (removed legacy symlink)"

  section "Claude Code Config"
  mkdir -p "$HOME/.claude/hooks"
  # CLAUDE.md — Claude Code가 non-append 모드에서 읽는 진입점 (@AGENTS.md include)
  ensure_link "$SCRIPT_DIR/home/CLAUDE.md"              "$HOME/.claude/CLAUDE.md"
  # settings.json 전략 (서버·워크스테이션 공통): 심링크 금지 — entwurf meta-bridge가
  # 공동 소유할 수 있으므로 항상 keyset-merge(co-ownable 실제 파일). 서버는 서버용
  # 프래그먼트, 워크스테이션은 기본 프래그먼트를 merge-in 하고 co-owner 키는 보존.
  local DEVICE
  DEVICE=$(cat "$HOME/.current-device" 2>/dev/null || echo "unknown")
  if is_server_device; then
    log "device=$DEVICE → server settings (keyset-merge, co-ownable real file)"
    merge_settings "$SCRIPT_DIR/claude/settings.server.json" "$HOME/.claude/settings.json"
  else
    local server_rc=$?
    [ "$server_rc" -eq 1 ] || return "$server_rc"
    merge_settings "$SCRIPT_DIR/claude/settings.fragment.json" "$HOME/.claude/settings.json"
  fi
  ensure_link "$SCRIPT_DIR/claude/settings.local.json"  "$HOME/.claude/settings.local.json"
  materialize_claude_keybindings "$SCRIPT_DIR/claude/keybindings.json" "$HOME/.claude/keybindings.json" || return 1
  ensure_link "$SCRIPT_DIR/claude/hooks/session-info.sh" "$HOME/.claude/hooks/session-info.sh"
  # Notification hook (server settings only) — pings ntfy when an agent needs the
  # operator (permission / idle). Shared by all harnesses; topic per ~/.current-forge-profile.
  [ -L "$HOME/.claude/hooks/session-end-ntfy.sh" ] && rm "$HOME/.claude/hooks/session-end-ntfy.sh"
  ensure_link "$SCRIPT_DIR/claude/hooks/agent-notify.sh" "$HOME/.claude/hooks/agent-notify.sh"

  section "Claude Code Skills"
  # ~/.claude/skills → skills/ (단일 디렉토리 링크)
  ensure_link "$SKILLS_DIR" "$HOME/.claude/skills"

  section "Claude Code Commands"
  # 백엔드 직접 사용 모드 슬래시 자리 (~/.claude/commands/<name>.md).
  # entwurf 경유 모드는 ~/.pi/agent/prompts/가 이미 처리하므로 충돌 없음 — 모드별 분리.
  # plugin namespace 측(~/.pi/agent/claude-plugin/commands/)도 같은 SSOT를 가리키게 둔다.
  # Codex / Gemini는 surface 비대칭(Codex: 사용자 슬래시 surface 자체 없음 / Gemini: .toml 변환 magic
  # 필요)이라 박지 않는다 — North Star "thin bridge / no magic".
  ensure_link "$SCRIPT_DIR/commands" "$HOME/.claude/commands"
  mkdir -p "$HOME/.pi/agent/claude-plugin/commands"
  # Legacy cleanup — /recap renamed to /recall on 2026-05-12 (avoids Claude Code built-in shadow).
  [ -L "$HOME/.pi/agent/claude-plugin/commands/recap.md" ] && rm "$HOME/.pi/agent/claude-plugin/commands/recap.md" && log "claude-plugin/commands/recap.md (removed — renamed to recall.md)"
  for cmd_file in "$SCRIPT_DIR"/commands/*.md; do
    [ -f "$cmd_file" ] || continue
    ensure_link "$cmd_file" "$HOME/.pi/agent/claude-plugin/commands/$(basename "$cmd_file")"
  done

  section "Codex Skills"
  # ~/.codex/skills/ has .system/ (built-in) — individual skill links, not directory replace
  mkdir -p "$HOME/.codex/skills"
  for skill_dir in "$SKILLS_DIR"/*/; do
    [ -f "$skill_dir/SKILL.md" ] || continue
    local sname
    sname=$(basename "$skill_dir")
    ensure_link "$skill_dir" "$HOME/.codex/skills/$sname"
  done
  # Clean up old skills not in our set
  for old in bd-to-br-migration pi-agent-rust; do
    [ -L "$HOME/.codex/skills/$old" ] && rm "$HOME/.codex/skills/$old"
    [ -d "$HOME/.codex/skills/$old" ] && rm -rf "$HOME/.codex/skills/$old"
  done
  # Codex config is a regular file, not a symlink. The source contains only
  # agent-config defaults; entwurf's setup later owns its MCP/env boundary and
  # thread-title atom in this same file. Do not merge or rewrite an existing file.
  materialize_codex_config "$SCRIPT_DIR/codex/config.toml" "$HOME/.codex/config.toml"

  # Gemini CLI (legacy) surface removed 2026-08-06 — the `gemini` binary is gone
  # from this machine. ~/.gemini/ itself STAYS: Antigravity lives there
  # (antigravity-cli/ and config/), so only the two legacy links are cleared.
  # Never rm -rf ~/.gemini as part of this cleanup.
  for legacy_gemini in "$HOME/.gemini/settings.json" "$HOME/.gemini/skills"; do
    if [ -L "$legacy_gemini" ]; then
      rm -f "$legacy_gemini"
      log "$(basename "$legacy_gemini"): removed (Gemini CLI legacy surface retired)"
    fi
  done

  section "Antigravity CLI Skills"
  # agy direct harness global skills path
  ensure_link "$SKILLS_DIR" "$HOME/.gemini/antigravity-cli/skills"

  # agy settings.json과 mcp_config는 agent-config가 아니라 entwurf의
  # install-agy-* adapter(봉인 7)가 소유한다: 그 adapter들이 regular file을
  # adopt/create 하고 statusLine·permissions·MCP 서버를 기록한다. 여기서
  # 심링크를 걸면 adapter가 REFUSE 한다.
  #
  # settings.json을 링크하지 않는 이유(2026-07~08 thinkpad/oracle 실측):
  # setup:links를 돌릴 때마다 ensure_link가 entwurf 배선이 담긴 실체 파일을
  # .bak으로 밀어내고 repo 사본으로 갈아끼워 grant 3개와 statusLine이 사라졌다.
  # agy는 설정 저장 시 심링크를 따라가지 않고 replace 하므로 링크는 어차피
  # 유지되지도 않는다. 초기값은 agy 자신 또는 install-agy-bridge /
  # install-agy-statusline이 만든다(없으면 create, 있으면 adopt).
  # (skills 링크는 유지 — agent-config 소유)

  section "Copilot CLI Skills"
  # Personal skill root per `copilot skill --help` (1.0.80+):
  #   Project   .github/skills/, .agents/skills/, .claude/skills/
  #   Personal  ~/.copilot/skills/ or ~/.agents/skills/
  # Directory symlink — same shape as Claude Code / Antigravity. New skills
  # under skills/ appear without re-link. Parent ~/.copilot/ is owned by the
  # Copilot runtime (config.json, session-state, …); we only own skills/.
  #
  # Do NOT touch ~/.copilot/settings.json from here. entwurf owns the birth
  # plugin + statusLine unit (#82 install-copilot-bridge / install-copilot-statusline).
  # Linking settings would clobber co-owned keys the same way agy did.
  if [ -d "$HOME/.copilot" ] || command -v copilot >/dev/null 2>&1; then
    mkdir -p "$HOME/.copilot"
    ensure_link "$SKILLS_DIR" "$HOME/.copilot/skills"
  else
    log "copilot: skipped skills link (no ~/.copilot and no copilot on PATH)"
  fi

  section "Kiro CLI Skills"
  # Kiro's documented personal skill root is ~/.kiro/skills/. It is optional:
  # avoid creating Kiro state on machines where the CLI is not installed.
  # Kiro stays outside the entwurf citizen surface; settings, agents, and
  # sessions remain Kiro-owned.
  if command -v kiro-cli >/dev/null 2>&1; then
    mkdir -p "$HOME/.kiro"
    ensure_link "$SKILLS_DIR" "$HOME/.kiro/skills"
  else
    log "kiro: skipped skills link (kiro-cli not on PATH)"
  fi

  return 0
}


# --- setup:npm — Pi packages + pnpm install for extensions/skills ---

setup_npm() {
  section "Pi package install"
  install_supported_pi_packages

  section "pnpm install"

  # andenken
  if [ -f "$SM_DIR/run.sh" ]; then
    "$SM_DIR/run.sh" setup
    ok "andenken"
  else
    warn "andenken: repo not found at $SM_DIR"
  fi

  # NAME WARNING: "entwurf" means exactly one thing now — the sibling-spawn / ACP
  # bridge at ~/repos/gh/entwurf, which IS an active pi package (see
  # pi/settings.server.json `packages[]`) and installs itself via its own run.sh.
  # A self-built Telegram bridge once carried the same name; it was deprecated
  # 2026-05-03 and its lineage repo (junghan0611/pi-telegram, despite the name an
  # orchestration experiment, not a bridge) was archived 2026-04-24. Do not read
  # any Telegram meaning into the word here.

  # pi-packages (ben-vargas) intentionally disabled for now.
  log "pi-packages: disabled (skipping pi-claude-code-use install)"

  # entwurf install/auth/setup는 agent-config가 소유하지 않는다. entwurf는 자기
  # repo(~/repos/gh/entwurf)에서 `./run.sh setup`으로 스스로 설치·auth·검증한다
  # (dev dogfooding). agent-config가 consumer로 install하면 entwurf의 release-gate
  # 검증면이 약해지므로, 여기서는 소스 clone/pull(setup_repos)까지만 관여하고
  # 설치면(pi install / pnpm / sync-auth / check-mcp / entwurf-targets 링크)은
  # entwurf에 맡긴다. agy MCP도 install-agy-bridge adapter가 소유(위 참조).

  # Stale project-local .pi/settings.json detection.
  # Pre-migration leftovers (e.g. claude-agent-sdk-pi) override the global SSOT
  # silently. Project-local file is gitignored, so it never gets fixed by pull.
  local PROJECT_PI_SETTINGS="$SCRIPT_DIR/.pi/settings.json"
  if [ -f "$PROJECT_PI_SETTINGS" ]; then
    if grep -q "claude-agent-sdk-pi" "$PROJECT_PI_SETTINGS" 2>/dev/null; then
      warn "stale $PROJECT_PI_SETTINGS references claude-agent-sdk-pi (pre-migration). Recommend: rm $PROJECT_PI_SETTINGS"
    fi
  fi

  # entwurf-bridge + native async delegate validations moved to entwurf's
  # own run.sh after the Entwurf Orchestration migration — their code now lives
  # there, and owning validation belongs with owning code.

  # pi-telegram install removed 2026-08-06. badlogic/pi-telegram is upstream and
  # still open, but it has had no commit since 2026-04-04 and the only consumer
  # here — the pi-entwurf presence session — is retired. Left installed it did one
  # visible thing: report "telegram disconnected" in the status bar of every pi
  # session, because the extension loaded a token it was never asked to poll with.
  # Uninstall is deliberately NOT automated; `pi uninstall git:github.com/badlogic/pi-telegram`
  # is the operator's call, and a setup script that removes packages it did not
  # install this run is a script that surprises people.

  # pi-extensions (grammy 등) — pnpm
  local ext_dir="$SCRIPT_DIR/pi-extensions"
  if [ -f "$ext_dir/package.json" ]; then
    log "pi-extensions: installing..."
    if (cd "$ext_dir" && pnpm install --silent --frozen-lockfile); then
      ok "pi-extensions"
    else
      fail "pi-extensions: pnpm install failed"
    fi
  fi

  # Skills with package.json — pnpm
  for pkg_dir in "$SKILLS_DIR"/*/; do
    if [ -f "$pkg_dir/package.json" ] && [ ! -d "$pkg_dir/node_modules" ]; then
      local sname
      sname=$(basename "$pkg_dir")
      log "$sname: installing..."
      if (cd "$pkg_dir" && pnpm install --silent --frozen-lockfile); then
        ok "$sname"
      else
        fail "$sname: pnpm install failed"
      fi
    fi
  done

  return 0
}

# --- setup:git-hooks — Global commit/push safety rail ---
# nixos-config 의 home-manager `programs.git.settings.core.hooksPath` 가
# 정식 경로. 이 함수는 nixos-rebuild 전에도 즉시 활성화하고 싶을 때 사용.
# ~/.gitconfig 에 직접 써서 home-manager 설정과 충돌 없이 공존시킨다.
setup_git_hooks() {
  section "Global Git Safety Hooks"

  local hooks_dir="$SCRIPT_DIR/git-hooks"
  if [ ! -d "$hooks_dir" ]; then
    fail "git-hooks dir missing: $hooks_dir"
    return 1
  fi

  # Verify executables
  for h in pre-commit pre-push _scan.sh _delegate.sh; do
    if [ ! -x "$hooks_dir/$h" ]; then
      log "chmod +x $h"
      chmod +x "$hooks_dir/$h"
    fi
  done

  # Write explicitly to ~/.gitconfig.
  # - `git config --global` follows XDG and may try ~/.config/git/config
  #   first; on NixOS home-manager that file is a read-only nix-store
  #   symlink → "could not lock config file ... Permission denied".
  # - Pinning the target with --file (and GIT_CONFIG_GLOBAL for the
  #   verification read) avoids that trap and is harmless on devices
  #   where ~/.gitconfig is already the default location.
  #
  # Do NOT write user.name / user.email here. ~/.gitconfig is read AFTER
  # home-manager's ~/.config/git/config, so a mailbox in this file steals
  # commit attribution from hosts/*/vars.nix gitEmail (junghan0611 noreply).
  # Measured 2026-09-18 on oracle: one leftover user.email made GitHub
  # attach commits to the other account. Warn only — do not unset for the
  # operator.
  local gitconfig="$HOME/.gitconfig"
  [ -e "$gitconfig" ] || touch "$gitconfig"
  local overlay_email
  overlay_email=$(git config --file "$gitconfig" --get user.email 2>/dev/null || echo "")
  if [ -n "$overlay_email" ]; then
    warn "user.email in $gitconfig overrides home-manager ($overlay_email)"
    warn "  git config --file $gitconfig --unset user.email"
  fi
  local current
  current=$(GIT_CONFIG_GLOBAL="$gitconfig" git config --global --get core.hooksPath 2>/dev/null || echo "")
  if [ "$current" = "$hooks_dir" ]; then
    ok "core.hooksPath already set → $hooks_dir"
  else
    git config --file "$gitconfig" core.hooksPath "$hooks_dir"
    ok "core.hooksPath → $hooks_dir  (written to $gitconfig)"
    [ -n "$current" ] && warn "replaced previous value: $current"
  fi

  # gitleaks presence check (graceful — fallback exists)
  if command -v gitleaks >/dev/null 2>&1; then
    ok "gitleaks $(gitleaks version 2>/dev/null | head -1)"
  else
    warn "gitleaks not installed — fallback secret patterns will be used."
    warn "  Add to nixos-config and rebuild, or: nix shell nixpkgs#gitleaks"
  fi

  log ""
  log "Behavior:"
  log "  - Public repos (github.com/junghan0611/* | junghanacs/*): secrets + identity terms"
  log "  - Other repos: secrets only"
  log "  - Per-repo override: write 'strict'|'loose'|'off' to <repo>/.git-hooks-mode"
  log "  - Bypass (GLG only): AGENT_ALLOW_UNSAFE_COMMIT=1 git commit ..."
  log ""
  log "Docs: $hooks_dir/README.md"
  return 0
}

# --- setup:hermes — Hermes Agent, pinned and deliberately small ---
#
# Hermes is an independent agent runtime (its own gateway, state, cron, skills,
# memory), evaluated here as a *self-learning benchmark* — the comparison target
# is our AGENTS.md + skills + semantic-memory + botlog/NEXT loop. It is a
# candidate, not adopted infrastructure, so nothing about it is declared in
# nixos-config yet.
#
# Two choices below are the whole point, and both are easy to undo by accident:
#
#   Pinned to a tag, never fast-forwarded. THIRD_PARTY_PACKAGE_REPOS is the
#     obvious home for this clone, but every entry there gets pull_repo_if_clean
#     on `setup` and `update` — which would silently move the benchmark's
#     subject between runs. A benchmark you cannot re-run against the same
#     version is not a benchmark, so hermes stays out of that map on purpose.
#   .#minimal plus the anthropic group, never .#full. `full` adds 18 optional
#     groups including messaging (Telegram/Discord/Slack), voice and every web
#     backend; with those in the closure, "integrations stay off" is a
#     configuration promise. With minimal they are simply absent and cannot be
#     switched on by mistake. The one group added back is `anthropic`, because
#     without it `hermes auth add anthropic --type oauth` logs in successfully
#     and then fails at inference with ModuleNotFoundError — the openai SDK is
#     a base dependency, so GPT (openai-codex), Solar and OpenRouter already
#     work without it.
#
#     No search extra, deliberately. What this benchmark measures is Hermes's
#     own claim — a self-improving loop over its own memory — and that axis
#     needs no extra at all: `session_search` (SQLite FTS5 over the session
#     DB, zero LLM calls) and `memory` (MEMORY.md/USER.md, "always active")
#     are core toolsets, present and working in minimal. Web search is a
#     different axis and not the subject. Adding `exa` was tried on
#     2026-08-06 and reverted: it also does not work here, because this
#     build drops every plugin manifest (see HERMES.md § 플러그인 매니페스트)
#     and web providers are plugins. External memory providers (honcho,
#     mem0, hindsight, ...) are plugins too and are dead for the same reason;
#     that is a finding about the build, not a gap to paper over with extras.
#
# Not part of `setup_all`: one device is evaluating this, and a cold build is
# ~1000 derivations / ~12 minutes.
HERMES_REPO="https://github.com/NousResearch/hermes-agent.git"
HERMES_TAG="v2026.8.3"                       # = upstream release v0.20.0
HERMES_EXTRA_GROUPS='[ "anthropic" ]'        # on top of .#minimal

setup_hermes() {
  section "Hermes Agent ($HERMES_TAG, minimal + anthropic)"

  if ! command -v nix > /dev/null 2>&1; then
    warn "nix not found — hermes install skipped"
    return 0
  fi

  ensure_repo_at "$THIRD_REPOS" hermes-agent "$HERMES_REPO" || return 1
  local dir="$THIRD_REPOS/hermes-agent"

  # A dirty clone is someone's work in progress; moving HEAD under it loses
  # more than this install is worth.
  if repo_dirty "$dir"; then
    warn "hermes-agent: dirty — leaving HEAD alone, not installing"
    return 0
  fi

  if ! (cd "$dir" && git fetch --tags --quiet && git checkout --quiet "$HERMES_TAG"); then
    fail "hermes-agent: cannot check out $HERMES_TAG"
    return 1
  fi
  ok "hermes-agent: $HERMES_TAG ($(cd "$dir" && git rev-parse --short HEAD))"

  # getFlake needs an absolute store-ish URL, and --impure because the override
  # is applied outside the flake's own outputs. Upstream exposes `minimal` and
  # `full` but nothing in between, so the variant is built here rather than by
  # patching their flake — a local diff in a third-party clone would fight the
  # tag checkout above on every run.
  local expr="(builtins.getFlake \"git+file://$dir\").packages.\${builtins.currentSystem}.minimal.override { extraDependencyGroups = $HERMES_EXTRA_GROUPS; }"

  # nix profile has no upgrade-in-place for an --expr entry; remove-then-add is
  # the idempotent form. A missing entry is the normal first-run case.
  nix profile remove hermes-agent > /dev/null 2>&1 || true

  if ! nix profile add --impure --expr "$expr"; then
    fail "hermes-agent: nix profile add failed"
    return 1
  fi

  ok "hermes: $(hermes --version 2>/dev/null | head -1)"
  log ""
  log "State lives in ~/.hermes (sessions, skills, memories, SOUL.md) and is"
  log "created on first run — remove it to reset the benchmark baseline."
  log "Auth: hermes auth add openai-codex --type oauth   # ChatGPT subscription"
  log "      hermes auth add anthropic    --type oauth   # Claude subscription"
  log "      hermes auth list                            # env keys are auto-discovered"
  log "Note: 'hermes login' is deprecated and is Nous Portal only."
  return 0
}

# --- setup — 원커맨드: clone + build + link + pnpm ---

setup_all() {
  echo "🔧 agent-config setup --profile full ($ARCH)"
  echo "   SSOT: $SKILLS_DIR"

  setup_refresh_self "$@"
  setup_preflight || return 1
  setup_repos
  setup_refresh_managed_repos
  # A failing suite must not block the links: the other skills still deserve to reach the
  # harnesses. It is carried to the end and fails the run there instead.
  local build_rc=0
  setup_build || build_rc=$?
  setup_links
  setup_npm
  setup_git_hooks

  section "Verification"
  # 예전 이 자리의 검사는 `[ -f ] && [ -x ]` 였다. 그래서 nix GC 로 인터프리터를 잃은
  # dictcli 를 ✅ 로 통과시켰다 — 파일도 있고 +x 도 붙어 있었으니까. 실행 검사는
  # doctor_bins 하나로 모은다. setup_build 안에서 이미 돌았으면 그 결과를 재사용한다.
  local total=0 pass=0
  if [ "${DOCTOR_RAN:-0}" != "1" ]; then
    doctor_bins || true
  fi
  total=${DOCTOR_TOTAL:-0}
  pass=${DOCTOR_PASS:-0}
  # gog — global on PATH (nixos-config managed, upstream), not bundled here
  if command -v gog >/dev/null 2>&1; then
    ok "gog ($(gog --version 2>/dev/null | head -1), PATH)"
    pass=$((pass + 1))
  else
    fail "gog: not on PATH — nixos-config: external-packages.sh install gog"
  fi
  total=$((total + 1))

  section "Summary"
  echo "  Binaries: $pass/$total"
  echo "  Skills:   $(find "$SKILLS_DIR" -name "SKILL.md" | wc -l)"
  echo "  Arch:     $ARCH"
  echo "  Claude in pi (default): entwurf via ACP"
  # Both of these are per-ITEM links, not one directory link — semantic-memory stopped being an
  # extension (it is a skill now) and pi-skills/ became a real dir with one link per skill. So
  # `readlink` on the parent had nothing to read and printed `not linked` on a machine where all
  # 46 skills and 14 extensions were linked and working. Count what is there instead.
  echo "  Pi ext:   $(ls -d "$HOME/.pi/agent/extensions"/*.ts 2>/dev/null | wc -l) extensions"
  echo "  Pi skill: $(ls -d "$HOME/.pi/agent/skills/pi-skills"/*/SKILL.md 2>/dev/null | wc -l) skills"
  echo "  Claude:   $(readlink "$HOME/.claude/settings.json" 2>/dev/null || { [ -f "$HOME/.claude/settings.json" ] && echo 'merged (keyset, not linked)' || echo 'absent'; })"
  echo "  Codex:    $([ -f "$HOME/.codex/config.toml" ] && { [ -L "$HOME/.codex/config.toml" ] && echo 'legacy symlink (run setup:links --profile full)' || echo 'regular config'; } || echo 'config absent') + $(ls -d "$HOME/.codex/skills"/*/SKILL.md 2>/dev/null | wc -l) skills"
  echo "  Antigrav: $(readlink "$HOME/.gemini/antigravity-cli/skills" 2>/dev/null || echo 'skills not linked') (settings + mcp: entwurf-owned)"
  echo "  Copilot:  $(readlink "$HOME/.copilot/skills" 2>/dev/null || echo 'skills not linked') (settings/plugins: entwurf-owned)"
  echo "  Kiro:     $(readlink "$HOME/.kiro/skills" 2>/dev/null || echo 'skills not linked') (optional; Kiro-owned settings/agents/sessions)"

  # Sentinel (delegate matrix) moved to entwurf with the rest of the
  # Entwurf Orchestration surface — run it from there when exercising the
  # delegate paths.

  echo ""
  local rc=0
  if [ "$build_rc" -ne 0 ]; then
    fail "setup finished, but a CLI failed its test suite and was NOT installed (see Build above)"
    rc=1
  fi
  retired_pi_packages_rc || rc=1
  [ "$rc" -eq 0 ] || return 1
  echo "DONE: agent-config setup complete"
}

# --- setup profiles (agent-config#34) ---
#
# `./run.sh setup` defaults to core: an entwurf user who clones this repo gets only the
# skills that work without GLG's environment, linked into Pi and Claude Code.
# `work` also exposes only m365 to native Codex. Nothing else is touched.
# GLG's machines pass `--profile full`, which runs setup_all
# unchanged. skill-tiers.tsv is the SSOT for which skill belongs to which tier.

SKILL_TIERS_FILE="$SCRIPT_DIR/skill-tiers.tsv"
SETUP_PROFILE=""
SETUP_WITH=""

# Parse `--profile P` / `--with a,b` into SETUP_PROFILE / SETUP_WITH. Fails before any write.
parse_setup_args() {
  SETUP_PROFILE="core"
  SETUP_WITH=""
  while [ $# -gt 0 ]; do
    case "$1" in
      --profile) [ $# -ge 2 ] || { fail "--profile needs a value (core|work|full)"; return 2; }
                 SETUP_PROFILE="$2"; shift 2 ;;
      --profile=*) SETUP_PROFILE="${1#--profile=}"; shift ;;
      --with) [ $# -ge 2 ] || { fail "--with needs a value (net,memory)"; return 2; }
              SETUP_WITH="$2"; shift 2 ;;
      --with=*) SETUP_WITH="${1#--with=}"; shift ;;
      *) fail "unknown setup argument: $1 (use --profile core|work|full, --with net,memory)"; return 2 ;;
    esac
  done
  case "$SETUP_PROFILE" in
    core|work|full) ;;
    *) fail "unknown profile: $SETUP_PROFILE (core|work|full)"; return 2 ;;
  esac
  local extra
  for extra in ${SETUP_WITH//,/ }; do
    case "$extra" in
      net|memory) ;;
      *) fail "unknown --with tier: $extra (net|memory)"; return 2 ;;
    esac
  done
  if [ "$SETUP_PROFILE" = "full" ] && [ -n "$SETUP_WITH" ]; then
    fail "--with applies to core/work only; full already installs every tier"
    return 2
  fi
  return 0
}

# Validate skill-tiers.tsv before anything is written: two tab fields per line, a known
# tier, no duplicates, and a skills/<name>/SKILL.md behind every name.
validate_skill_tiers() {
  [ -f "$SKILL_TIERS_FILE" ] || { fail "missing $SKILL_TIERS_FILE"; return 1; }
  [ -r "$SKILL_TIERS_FILE" ] || { fail "cannot read $SKILL_TIERS_FILE"; return 1; }
  local line name tier rest n=0 bad=0
  local -A seen=()
  while IFS= read -r line || [ -n "$line" ]; do
    n=$((n + 1))
    case "$line" in ''|'#'*) continue ;; esac
    rest=${line//[!$'\t']/}
    if [ "${#rest}" -ne 1 ]; then
      fail "skill-tiers.tsv:$n: expected exactly <skill><TAB><tier>"; bad=1; continue
    fi
    name=${line%%$'\t'*}
    tier=${line#*$'\t'}
    if ! [[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
      fail "skill-tiers.tsv:$n: '$name' is not a plain skill name ([a-z0-9-], no path)"; bad=1; continue
    fi
    case "$tier" in
      core|core-pending|net|memory|work|full) ;;
      *) fail "skill-tiers.tsv:$n: unknown tier '$tier'"; bad=1; continue ;;
    esac
    if [ -n "${seen[$name]:-}" ]; then
      fail "skill-tiers.tsv:$n: $name listed twice"; bad=1; continue
    fi
    seen[$name]=1
    # Full-tier links can point into sibling repos or operator-managed private targets.
    # A fresh checkout can legitimately have dangling full-tier links.
    # Only a symlink may dangle, and only in the full tier.
    if [ ! -f "$SKILLS_DIR/$name/SKILL.md" ] && { [ "$tier" != "full" ] || [ ! -L "$SKILLS_DIR/$name" ]; }; then
      fail "skill-tiers.tsv:$n: skills/$name/SKILL.md is missing"; bad=1
    fi
  done < "$SKILL_TIERS_FILE"

  # Every shipped skill needs a tier: a new skill without a row would otherwise be
  # silently left out of every profile. Prefer git's tracked set (machine-local
  # untracked links stay out of it); fall back to every skills/*/SKILL.md.
  local tracked skill
  if tracked=$(git -C "$SCRIPT_DIR" ls-files -- skills 2>/dev/null) && [ -n "$tracked" ]; then
    tracked=$(printf '%s\n' "$tracked" | cut -d/ -f2 | sort -u)
  else
    tracked=$(cd "$SKILLS_DIR" && for skill in */; do [ -f "$skill/SKILL.md" ] && printf '%s\n' "${skill%/}"; done; true)
  fi
  local -A shipped=()
  while IFS= read -r skill; do
    case "$skill" in ''|.gitkeep) continue ;; esac
    shipped[$skill]=1
    [ -n "${seen[$skill]:-}" ] || { fail "skills/$skill has no row in skill-tiers.tsv"; bad=1; }
  done <<< "$tracked"
  for skill in "${!seen[@]}"; do
    [ -n "${shipped[$skill]:-}" ] || { fail "skill-tiers.tsv names $skill, which is not a shipped skill"; bad=1; }
  done
  [ "$bad" -eq 0 ]
}

# Print the skill names selected by a profile (+ --with tiers), one per line.
# Call only after validate_skill_tiers succeeded.
profile_skills() {
  local profile=$1 with=$2 tiers="core"
  [ "$profile" = "work" ] && tiers="$tiers work"
  tiers="$tiers ${with//,/ }"
  local name tier
  while IFS=$'\t' read -r name tier || [ -n "$name" ]; do
    case "$name" in ''|'#'*) continue ;; esac
    case " $tiers " in *" $tier "*) printf '%s\n' "$name" ;; esac
  done < "$SKILL_TIERS_FILE" || return 1
}

# True when every existing directory between $HOME (exclusive) and $1 (inclusive) is a
# real directory. A symlinked parent (~/.pi, ~/.claude, ~/.pi/agent, ...) would make
# mkdir/ln write somewhere the user owns, so core/work never write through one.
# $HOME itself may be a symlink; that is the account's own layout, not ours to judge.
profile_parent_chain_ok() {
  local dir=$1 rel part cur="$HOME"
  case "$dir" in "$HOME"/*) rel=${dir#"$HOME"/} ;; *) return 1 ;; esac
  local IFS=/
  for part in $rel; do
    cur="$cur/$part"
    if [ -L "$cur" ]; then PROFILE_BLOCKER="$cur is a symlink → $(readlink "$cur")"; return 1; fi
    if [ -e "$cur" ] && [ ! -d "$cur" ]; then PROFILE_BLOCKER="$cur exists and is not a directory"; return 1; fi
  done
  return 0
}

# Classify one link without writing. Appends to PLAN_* arrays.
#   ok        already our link
#   create    absent, parent chain clean
#   conflict  something else is there (preserved)
#   blocked   a parent is a symlink or a file (nothing written there)
profile_plan_link() {
  local target=$1 link=$2 state note=""
  PROFILE_BLOCKER=""
  if ! profile_parent_chain_ok "$(dirname "$link")"; then
    state=blocked; note=$PROFILE_BLOCKER
  elif [ -L "$link" ]; then
    if [ "$(readlink "$link")" = "$target" ]; then state=ok
    else state=conflict; note="exists → $(readlink "$link")"; fi
  elif [ -e "$link" ]; then
    state=conflict; note="exists (not a link)"
  else
    state=create
  fi
  PLAN_TARGET+=("$target"); PLAN_LINK+=("$link"); PLAN_STATE+=("$state"); PLAN_NOTE+=("$note")
}

setup_profile_links() {
  local profile=$1 with=$2

  # 1) Validate and select — no writes yet.
  validate_skill_tiers || return 1
  local selection
  selection=$(profile_skills "$profile" "$with") || { fail "could not read $SKILL_TIERS_FILE"; return 1; }
  local -a selected=()
  local skill
  while IFS= read -r skill; do
    [ -n "$skill" ] && selected+=("$skill")
  done <<< "$selection"
  [ "${#selected[@]}" -gt 0 ] || { fail "profile $profile selected no skills"; return 1; }

  # Diagnose only: no install, no network.
  section "Harnesses"
  if command -v pi >/dev/null 2>&1; then ok "pi found"; else warn "pi not in PATH — skills are linked for it anyway"; fi
  if command -v claude >/dev/null 2>&1; then ok "claude found"; else warn "claude not in PATH — skills are linked for it anyway"; fi
  if command -v entwurf >/dev/null 2>&1 || command -v entwurf-bridge >/dev/null 2>&1; then ok "entwurf found"
  else warn "entwurf not in PATH — install it from github.com/junghan0611/entwurf"; fi

  # 2) Plan every link — still no writes.
  PLAN_TARGET=(); PLAN_LINK=(); PLAN_STATE=(); PLAN_NOTE=()
  local root skipped_roots=0
  for root in "$HOME/.pi/agent/skills/pi-skills" "$HOME/.pi/agent/claude-plugin/skills" "$HOME/.claude/skills"; do
    if [ -L "$root" ]; then
      if [ "$(readlink "$root")" = "$SKILLS_DIR" ]; then
        log "$root → $SKILLS_DIR (full-style directory link); every skill is already visible, left as is"
      else
        warn "$root is a symlink → $(readlink "$root"); left as is, skills not linked there"
        skipped_roots=$((skipped_roots + 1))
      fi
      continue
    fi
    for skill in "${selected[@]}"; do
      profile_plan_link "$SKILLS_DIR/$skill" "$root/$skill"
    done
  done
  profile_plan_link "$SCRIPT_DIR/pi/claude-plugin.json" "$HOME/.pi/agent/claude-plugin/.claude-plugin/plugin.json"
  if [ "$profile" = "work" ]; then
    for skill in "${selected[@]}"; do
      [ "$skill" != m365 ] || profile_plan_link "$SKILLS_DIR/$skill" "$HOME/.codex/skills/$skill"
    done
  fi

  # 3) Apply only the creates; every failure stops the run.
  local i created=0 conflicts=$skipped_roots blocked=0 link
  section "Links"
  for i in "${!PLAN_LINK[@]}"; do
    link=${PLAN_LINK[$i]}
    case "${PLAN_STATE[$i]}" in
      ok) ;;
      conflict) warn "$link ${PLAN_NOTE[$i]}; left as is"; conflicts=$((conflicts + 1)) ;;
      blocked)  warn "$link not written: ${PLAN_NOTE[$i]}"; blocked=$((blocked + 1)) ;;
      create)
        mkdir -p "$(dirname "$link")" || { fail "mkdir failed for $(dirname "$link")"; return 1; }
        ln -s "${PLAN_TARGET[$i]}" "$link" || { fail "ln failed for $link"; return 1; }
        ok "$link → ${PLAN_TARGET[$i]}"
        created=$((created + 1)) ;;
    esac
  done

  section "Summary"
  echo "  Profile:   $profile${with:+ (+$with)}"
  echo "  Skills:    ${#selected[@]} selected — ${selected[*]}"
  echo "  New links: $created"
  echo "  Conflicts: $conflicts (preserved; see ⚠ above)"
  echo "  Blocked:   $blocked (symlinked or non-directory parent; nothing written there)"
  echo "  Untouched: settings, extensions, hooks, prompts, HOME AGENTS/CLAUDE, git config"
  echo "  GLG's own machines: ./run.sh setup --profile full"
  PROFILE_PARTIAL=$((conflicts + blocked))
  return 0
}

# Entry point for `setup` and `setup:links`. $1 = full-profile function to run.
setup_with_profile() {
  local full_fn=$1
  shift
  parse_setup_args "$@" || return 2
  if [ "$SETUP_PROFILE" = "full" ]; then
    "$full_fn" "$@"
    return
  fi
  echo "🔧 agent-config setup --profile $SETUP_PROFILE${SETUP_WITH:+ --with $SETUP_WITH} ($ARCH)"
  echo "   SSOT: $SKILLS_DIR (tiers: $SKILL_TIERS_FILE)"
  PROFILE_PARTIAL=0
  setup_profile_links "$SETUP_PROFILE" "$SETUP_WITH" || return 1
  echo ""
  if [ "$PROFILE_PARTIAL" -gt 0 ]; then
    echo "DONE (partial): agent-config setup --profile $SETUP_PROFILE — $PROFILE_PARTIAL link(s) skipped to preserve existing files; see ⚠ above"
  else
    echo "DONE: agent-config setup --profile $SETUP_PROFILE"
  fi
}

# --- help ---

help() {
  cat << 'EOF'
agent-config — 에이전트 인프라 원커맨드 CLI

Usage: ./run.sh <command> [args]

=== 설치 ===
  setup [--profile P] [--with T]
                              원커맨드 설치. 기본 profile = core (agent-config#34)
                              → core: entwurf 사용자용. skill-tiers.tsv 의 core 스킬만
                                Pi / Entwurf Claude plugin / Claude Code 에 개별 링크.
                                clone·build·설정·훅·확장은 건드리지 않는다
                              → work: core + 회사 도구 스킬(Codex에는 m365만 링크)
                              → full: GLG 기기 — clone + build + link + pnpm 전부 (예전 setup)
                              → --with net,memory: core/work 에 선택 티어 추가

  setup:preflight|repos|build|pnpm  full 의 개별 단계 (디버깅용, 보통 불필요)
  setup:links [--profile P]   링크만 다시. 기본 core, GLG 기기는 --profile full
  setup:pi-packages           pi/packages.json의 지원 Pi 패키지 설치/검증 + 은퇴 패키지 잔존 보고(남으면 exit 1, 제거는 안 함)
  setup:git-hooks             글로벌 git 안전망 설치 (core.hooksPath)
                              → 공개 repo에 민감 단어/시크릿 commit/push 차단
                              → 정식 경로는 nixos-config rebuild. 이건 즉시 활성화용
  setup:herdr-app [--prefix]  Herdr App 키를 복사(백업 포함), 선택적으로 Ctrl+B mod 설치
                              → 앱 자체 설치와 tmux 설정은 건드리지 않는다
  setup:hermes                Hermes Agent 설치 (setup에 포함 안 됨 — 명시 호출)
                              → 태그 고정(HERMES_TAG), .#minimal + anthropic만
                              → Claude/GPT/Solar 되고 messaging·voice는 클로저에 없음
                              → 자기학습 루프 벤치마크 후보. nixos-config 미등록
  update                      추적 리포 일괄 pull (dirty면 skip) — setup은 pull 안 함
  doctor                      배포된 스킬 바이너리 헬스체크 (arch/인터프리터/스모크)
                              → "파일은 있는데 실행하면 죽는" 상태를 잡는다
                              → nix GC 가 동적 링크 인터프리터를 지운 경우 등

=== 테스트 ===
  test                        모든 테스트 (unit + integration) — andenken 위임
  test:unit                   유닛 테스트 (API 불필요) — andenken 위임
  test:integration            통합 테스트 (API 필요) — andenken 위임
  test:search "q"             라이브 검색 테스트 — andenken 위임
  test:gh-guard               gh 계정 가드 회귀 — 가짜 gh·합성 HOME (네트워크 없음)
  test:gate                   decision-gate lint (픽스처 + 있으면 실물; API 불필요)
  test:decision-gate          decision-gate 익스텐션 회귀 — #24 G2 + 실물 pi 로드 스모크 (API 불필요)
  test:goal                   goal continuation·도구 노출 회귀 + 격리 실물 pi RPC (API 불필요)
  test:autopilot              autopilot 확장 회귀 — 침묵→DM→consult 스캐폴드, 실행 0 계약 + [DEMO] 판 (API 불필요)
  demo:autopilot              [DEMO] autopilot→decision-gate 다리를 눈으로 — 실물 runConsult(스텁 형제)·dm.sh --dry-run + 설치된 pi 격리 RPC (텔레그램·모델 0)
  test:session-memory-warm    세션 기억 warm-on-demand seam 회귀 (API/임베딩 호출 없음)
  test:pi-packages            Pi 패키지 로드·은퇴 recall 부재·도구 소유권 검증 (API/LLM 호출 없음)
  test:pi-packages-retired    은퇴 Pi 패키지 잔존 보고·종료 계약 회귀 — 합성 HOME·stub pi (실제 pi/설정 변경 0)
  test:pi-durable             pi-durable --native-module: env/hide + background-bash(faux 모델·합성 HOME) + Entwurf ingress (API 0)
                              (옛 이름 test:pi-durable-env 도 같은 명령)

=== 인덱싱 ===
  index:sessions [--force]    세션 인덱싱 (OpenRouter 8B / 4096d)
  index:md [--force]          md 가든 인덱싱 (agent-facing knowledge axis)
  sync:md                     md 증분 인덱싱
  estimate:md [--full]        md 비용/청크 API-0 추정
  sync:md:oracle [flags]      md.lance + md-manifest.json Oracle 동기화
  verify [sessions|md|org]    인덱스 무결성 확인
  index:org [--force]         Org 인덱싱 (production disabled / R&D only)
  compact [sessions|md|org]   DB 조각 모음
  status                      인덱스 상태

=== 벤치마크 ===
  bench                       전체 벤치마크 (API 필요)
  bench:dry                   드라이런

=== 쿼터 ===
  quota                       구독 쿼터·API 잔액 1회 출력 (OpenCode Go 포함)
                              → 사용률 + 기간 경과 마커 + 배속 + 리셋 시각(요일 포함)
  quota:watch [초]            같은 화면을 제자리 갱신하는 TUI (기본 60초)
  quota:web [포트]            127.0.0.1 웹 토글 (기본 8787; 떠 있으면 끔)
  quota:json                  정규화 스냅샷 JSON (스크립트/파이프용)

=== 유틸 ===
  models                      살아있는 모델 목록을 인쇄 + MODELS.md 대조 (쓰지 않는다)
  chunk:org [--sample]        청킹 통계
  env                         환경변수 상태
EOF
}

# --- models — 살아있는 목록을 인쇄하고 MODELS.md와 대조한다. 쓰지 않는다 ---
# MODELS.md의 목록은 GLG가 손으로 고른 것이다. 한때 이 명령이 SNAPSHOT 마커 사이를
# 통째로 다시 썼는데, 그러면 손으로 지운 모델이 다음 실행에 전부 되살아난다 — 큐레이션이
# 자동 생성 구역 안에 살고 있었다. GLG가 2026-09-04에 마커째 들어냈고(54 → 20),
# 이제 이 명령은 읽기 전용이다. 고르는 것은 사람이고, 이 명령은 재료만 준다.
models_report() {
  local doc="$SCRIPT_DIR/MODELS.md"
  command -v pi >/dev/null 2>&1 || { fail "pi가 PATH에 없음"; return 1; }

  local live
  live=$(pi --list-models 2>/dev/null) || { fail "pi --list-models 실패"; return 1; }
  [ -n "$live" ] || { fail "pi --list-models 출력이 비어 있음"; return 1; }

  section "Live — pi --list-models"
  echo "$live"

  [ -f "$doc" ] || { warn "MODELS.md 없음 — 대조 생략"; return 0; }

  section "MODELS.md와 대조"
  # 표는 펜스(```) 안에만 있다. 문서 산문에도 `provider  model` 모양이 나오므로
  # 펜스 밖을 긁으면 `pi/auto-enables` 같은 유령이 낡은 항목으로 보고된다.
  local curated live_ids
  curated=$(awk '/^```/{f=!f; next} f' "$doc" \
            | awk 'NF>=2 && $1 != "provider" && $1 ~ /^[a-z][a-z0-9-]+$/ && $2 ~ /^[A-Za-z0-9]/ {print $1"/"$2}' \
            | sort -u)
  live_ids=$(echo "$live" | tail -n +2 | awk 'NF{print $1"/"$2}' | sort -u)

  local gone new
  gone=$(comm -23 <(echo "$curated") <(echo "$live_ids"))
  new=$(comm -13 <(echo "$curated") <(echo "$live_ids"))

  if [ -n "$gone" ]; then
    warn "MODELS.md에 있으나 pi가 더는 내놓지 않음 — 고쳐야 한다:"
    echo "$gone" | sed 's/^/    /'
  else
    ok "MODELS.md의 모든 항목이 살아 있다"
  fi

  if [ -n "$new" ]; then
    log "살아 있으나 MODELS.md에 없음 — 쓸 것만 손으로 넣는다 ($(echo "$new" | grep -c .)개):"
    echo "$new" | sed 's/^/    /'
  fi

  echo
  log "이 명령은 MODELS.md를 쓰지 않는다. 목록은 GLG가 손으로 고른다."
  return 0
}

# --- Dispatch ---

case "${1:-help}" in
  help|-h|--help)
    help ;;

  # === Setup ===
  setup)
    shift; setup_with_profile setup_all "$@" ;;
  setup:preflight)
    setup_preflight ;;
  setup:repos)
    setup_repos ;;
  setup:build)
    case "$#:${2:-}" in
      1:) setup_build ;;
      2:denotecli|2:bibcli|2:gitcli) setup_build_one "$2" ;;
      *) fail "usage: ./run.sh setup:build [denotecli|bibcli|gitcli]"; exit 2 ;;
    esac ;;
  doctor|doctor:bins)
    doctor_bins ;;
  setup:links)
    shift; setup_with_profile setup_links "$@" ;;
  setup:pnpm|setup:npm)
    setup_npm
    retired_pi_packages_rc ;;
  setup:pi-packages)
    install_supported_pi_packages
    retired_pi_packages_rc ;;
  setup:git-hooks|setup:hooks)
    setup_git_hooks ;;
  setup:herdr-app)
    shift; python3 "$SCRIPT_DIR/herdr/app/install.py" "$@" ;;
  setup:hermes)
    setup_hermes ;;
  update)
    update_repos ;;

  # === this house (not andenken) ===
  test:gh-guard)
    python3 "$SCRIPT_DIR/tests/test-gh-guard.py" ;;
  test:gate)
    python3 "$SCRIPT_DIR/pi-extensions/decision-gate/test_gate_lint.py" ;;
  test:decision-gate)
    # 둘 다 돈다. 앞은 스텁 회귀(어디서나 돎), 뒤는 실물 pi 패키지 로드 스모크
    # (pi 가 안 깔린 기기에서는 이유를 찍고 skip). 계약만 맞고 안 도는 물건이
    # 통과하던 자리가 2026-09-09 실물에서 셋 나왔다 — #24 코멘트.
    bun run "$SCRIPT_DIR/pi-extensions/tests/decision-gate.test.ts" &&
      bun run "$SCRIPT_DIR/pi-extensions/tests/decision-gate.load.test.ts" ;;
  test:goal)
    # 스텁 회귀 + 설치된 pi 의 격리 RPC(off/on/off 도구 목록, 모델 턴 0 — pi 가 없으면 skip).
    bun run "$SCRIPT_DIR/pi-extensions/tests/goal.test.ts" &&
      bun run "$SCRIPT_DIR/pi-extensions/tests/goal.rpc.test.ts" ;;
  test:autopilot)
    # 스텁 회귀 + 실물 pi 로드 스모크(자매 파일 import 가 심링크 디렉터리에서 풀리는지까지).
    bun run "$SCRIPT_DIR/pi-extensions/tests/autopilot.test.ts" &&
      bun run "$SCRIPT_DIR/pi-extensions/tests/autopilot.load.test.ts" &&
      bun run "$SCRIPT_DIR/pi-extensions/tests/autopilot.demo.ts" --quiet ;;
  demo:autopilot)
    # 영수증 둘을 일부러 따로 낸다: 오프라인 전체 흐름(실물 runConsult) / 설치된 pi 의 실물 로드·명령.
    bun run "$SCRIPT_DIR/pi-extensions/tests/autopilot.demo.ts" &&
      bun run "$SCRIPT_DIR/pi-extensions/tests/autopilot.rpc.test.ts" ;;
  test:session-memory-warm)
    bun run "$SCRIPT_DIR/pi-extensions/tests/session-memory-warm.test.ts" &&
      bash "$SCRIPT_DIR/pi-extensions/tests/session-memory-warm-launcher.test.sh" ;;
  test:pi-packages)
    python3 "$SCRIPT_DIR/pi-extensions/tests/pi-packages-smoke.py" ;;
  test:pi-packages-retired)
    bash "$SCRIPT_DIR/pi-extensions/tests/retired-pi-packages.test.sh" ;;
  test:pi-durable|test:pi-durable-env)
    # 합성 HOME·합성 dotenv·faux 모델만. Entwurf 체크아웃(dist 빌드 + SDK)이 없으면 [prerequisite] 가
    # entwurf-checkout-missing 으로 실패한다(rc 1). 체크아웃 없이 단위만: node --test pi-durable/tests/env.test.mjs
    node --test "$SCRIPT_DIR"/pi-durable/tests/*.test.mjs ;;

  # === andenken (delegated) ===
  test|test:unit|test:integration|test:search)
    exec "$SM_DIR/run.sh" "$@" ;;
  index:sessions|index:md|sync:md|index:org|estimate:md|sync:md:oracle)
    exec "$SM_DIR/run.sh" "$@" ;;
  compact|verify)
    exec "$SM_DIR/run.sh" "$@" ;;
  status)
    exec "$SM_DIR/run.sh" status ;;
  bench|bench:dry)
    exec "$SM_DIR/run.sh" "$@" ;;

  # === quota — 구독 rail 잔량 ===
  # 벤더 엔드포인트를 직접 때리는 건 collect.py 하나뿐이다. 아래 넷은 전부
  # 같은 스냅샷의 표현면이라 서로 어긋날 수 없다. SSOT: skills/quota/SKILL.md
  quota)
    shift; exec python3 "$SKILLS_DIR/quota/scripts/quota.py" "$@" ;;
  quota:watch)
    shift; exec python3 "$SKILLS_DIR/quota/scripts/quota.py" --watch "$@" ;;
  quota:json)
    exec python3 "$SKILLS_DIR/quota/scripts/quota.py" --json ;;
  quota:web)
    shift
    # 포트를 맨 앞 인자로 편하게 받되, --port 같은 플래그도 그대로 통과시킨다.
    if [ "${1:-}" ] && [ -z "${1##[0-9]*}" ]; then
      _port=$1; shift; set -- --port "$_port" "$@"
    fi
    exec python3 "$SKILLS_DIR/quota/scripts/serve.py" "$@" ;;

  # === Util ===
  models|models:snapshot)
    models_report ;;
  chunk:org)
    shift; cd "$SM_DIR" && node --input-type=module -e "
import { findOrgFiles, chunkOrgFile } from './org-chunker.ts';
import * as fs from 'node:fs';
const INCLUDE = new Set('meta,bib,notes,journal,botlog'.split(','));
const files = findOrgFiles().filter(f => {
  const parts = f.split('/');
  const orgIdx = parts.findIndex(p => p === 'org');
  return INCLUDE.has(parts[orgIdx + 1] || '');
});
const sample = '${1:-}' === '--sample';
let total = { files: 0, chunks: 0, h: 0, c: 0 };
const fStats = {};
for (const file of files) {
  try {
    const chunks = chunkOrgFile(fs.readFileSync(file, 'utf-8'), file);
    const folder = chunks[0]?.folder ?? 'unknown';
    if (!fStats[folder]) fStats[folder] = { f: 0, ch: 0, h: 0, c: 0 };
    fStats[folder].f++; fStats[folder].ch += chunks.length;
    fStats[folder].h += chunks.filter(c => c.chunkType === 'heading').length;
    fStats[folder].c += chunks.filter(c => c.chunkType === 'content').length;
    total.files++; total.chunks += chunks.length;
    total.h += chunks.filter(c => c.chunkType === 'heading').length;
    total.c += chunks.filter(c => c.chunkType === 'content').length;
    if (sample && total.files <= 3) {
      console.log('--- ' + file.split('/').pop());
      for (const ch of chunks.slice(0, 2)) console.log('  [' + ch.chunkType + '] ' + ch.text.slice(0, 120));
    }
  } catch {}
}
console.log('📊 Org Chunking Stats');
console.log(total.files + ' files → ' + total.chunks + ' chunks (h:' + total.h + ' c:' + total.c + ')');
console.log();
for (const [f, s] of Object.entries(fStats).sort((a,b) => b[1].ch - a[1].ch))
  console.log('  ' + f.padEnd(10) + s.f.toString().padStart(5) + ' files → ' + s.ch.toString().padStart(6) + ' chunks');
const est = Math.round(total.chunks * 100);
console.log('\n💰 Est: ~' + (est/1000).toFixed(0) + 'K tokens, ~\$' + (est/1e6*0.006).toFixed(3) + ', ~' + Math.round(total.chunks*768*4/1024/1024) + 'MB');
" ;;

  env)
    load_env 2>/dev/null || true
    section "System"
    echo "  Arch:    $ARCH"
    echo "  Device:  $(cat "$HOME/.current-device" 2>/dev/null || echo 'unknown')"
    echo "  Go:      $(go version 2>/dev/null | grep -oP 'go\d+\.\d+\.\d+' || echo 'not found')"
    echo "  Node:    $(node --version 2>/dev/null || echo 'not found')"
    echo "  GraalVM: $(native-image --version 2>/dev/null || echo 'not found')"

    section "API Keys"
    echo "  GEMINI_API_KEY: ${GEMINI_API_KEY:+SET (${#GEMINI_API_KEY}ch)}"
    echo "  JINA_API_KEY:   ${JINA_API_KEY:+SET (${#JINA_API_KEY}ch)}"

    section "Links"
    # Per-item links, counted the same way as the doctor Summary above (#16).
    echo "  Pi ext:       $(ls -d "$HOME/.pi/agent/extensions"/*.ts 2>/dev/null | wc -l) extensions"
    echo "  Pi skills:    $(ls -d "$HOME/.pi/agent/skills/pi-skills"/*/SKILL.md 2>/dev/null | wc -l) skills"
    echo "  Pi theme:     $(cat "$HOME/.pi/agent/settings.json" 2>/dev/null | grep -oP '"defaultTheme":\s*"\K[^"]+' || echo 'default')"
    echo "  Claude conf:  $(readlink "$HOME/.claude/settings.json" 2>/dev/null || { [ -f "$HOME/.claude/settings.json" ] && echo 'merged keyset (real file, co-owned w/ entwurf)' || echo '❌ absent'; })"
    echo "  Claude skills:$(readlink "$HOME/.claude/skills" 2>/dev/null || echo '❌ not linked')"
    echo "  Claude status:  entwurf-owned (meta-bridge statusLine; no repo copy since 2026-09-01)"
    echo "  Codex conf:   $([ -f "$HOME/.codex/config.toml" ] && { [ -L "$HOME/.codex/config.toml" ] && echo '⚠ legacy symlink (run setup:links --profile full)' || echo 'regular file (agent-config defaults; entwurf atoms preserved)'; } || echo '❌ absent')"
    echo "  Codex skills: $(ls -d "$HOME/.codex/skills"/*/SKILL.md 2>/dev/null | wc -l) linked"
    echo "  Antigrav skills: $(readlink "$HOME/.gemini/antigravity-cli/skills" 2>/dev/null || echo '❌ not linked')"
    echo "  Antigrav conf:   entwurf-owned (install-agy-statusline / doctor-agy-statusline)"
    echo "  Antigrav MCP:    entwurf-owned (install-agy-bridge / doctor-agy-bridge)"
    echo "  Copilot skills:$(readlink "$HOME/.copilot/skills" 2>/dev/null || echo '❌ not linked')"
    echo "  Copilot conf:   entwurf-owned (install-copilot-bridge / install-copilot-statusline)"
    echo "  Kiro skills:   $(readlink "$HOME/.kiro/skills" 2>/dev/null || echo '❌ not linked (optional; requires kiro-cli)')"
    echo "  Kiro conf:     Kiro-owned (settings / agents / sessions untouched)"

    section "CLI Binaries"
    # Arch AND provenance. "The binary is present and aarch64" was never the question a
    # server check needed to answer — the question is whether the thing running on oracle is
    # the code we think it is. `wrong arch` is loud; `right arch, three commits behind` is
    # silent, and it is the one that quietly feeds stale numbers into the timeline axis.
    _prov="$SKILLS_DIR/.provenance.json"
    for cli in denotecli bibcli gitcli lifetract dictcli; do
      _bin="$SKILLS_DIR/$cli/$cli"
      if [ -f "$_bin" ]; then
        _arch=$(file "$_bin" | grep -oP 'ARM aarch64|x86-64' | head -1)
        _rev=""
        if [ -f "$_prov" ]; then
          _rev=$(python3 -c "
import json,sys
t=json.load(open('$_prov'))['tools'].get('$cli')
if not t: print('(no provenance)'); sys.exit()
sha=t['sha256']
import hashlib
live=hashlib.sha256(open('$_bin','rb').read()).hexdigest()
print(t['vcs_revision'][:12] + ('' if live==sha else '  ⚠ binary does not match the recorded build'))
" 2>/dev/null || echo "")
        fi
        echo "  ✅ $cli: $_arch $(du -h "$_bin" | cut -f1)  $_rev"
      else
        echo "  ❌ $cli: not built"
      fi
    done
    if command -v gog >/dev/null 2>&1; then
      echo "  ✅ gog: $(gog --version 2>/dev/null | head -1) (PATH, nixos-managed)"
    else
      echo "  ❌ gog: not on PATH (nixos-config: external-packages.sh install gog)"
    fi

    section "Memory Index"
    "$SM_DIR/run.sh" status 2>/dev/null || echo "  (andenken not available)"
    ;;

  *)
    echo "Unknown: $1"; help; exit 1 ;;
esac
