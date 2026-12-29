#!/usr/bin/env bash
# agenda-stamp.sh — reverse datetree에 타임스탬프 엔트리 추가
#
# Usage:
#   agenda-stamp.sh "제목" [tag1:tag2] [device]
#   agenda-stamp.sh "제목" [tag1:tag2] [device] --body "본문 내용"
#   agenda-stamp.sh "제목" [tag1:tag2] [device] --body-file /tmp/body.txt
#   agenda-stamp.sh --help
#
# 본문은 타임스탬프 아래에 들어감:
#   **** 제목 :tag1:tag2:
#   <2026-03-16 Mon 11:29>
#   본문 내용 (여러 줄 가능)
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  agenda-stamp.sh "제목" [tag1:tag2] [device]
  agenda-stamp.sh "제목" [tag1:tag2] [device] --body "본문 내용"
  agenda-stamp.sh "제목" [tag1:tag2] [device] --body-file /tmp/body.txt
  agenda-stamp.sh --help
EOF
}

DESC=""
TAGS=""
DEVICE=""
BODY=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --body)
      BODY="${2:-}"
      shift 2
      ;;
    --body-file)
      BODY="$(cat "${2:-}")"
      shift 2
      ;;
    --)
      shift
      break
      ;;
    *)
      if [[ -z "$DESC" ]]; then
        DESC="$1"
      elif [[ -z "$TAGS" ]]; then
        TAGS="$1"
      elif [[ -z "$DEVICE" ]]; then
        DEVICE="$1"
      fi
      shift
      ;;
  esac
done

DESC="${DESC:?Usage: agenda-stamp.sh "제목" [tag1:tag2] [device] [--body "..."|--body-file path]}"
DEVICE="${DEVICE:-$(cat ~/.current-device 2>/dev/null || echo 'unknown')}"

ORG_DIR="${HOME}/org/botlog/agenda"

# Keep one local writer across file discovery, creation and update. Never wait.
LOCK_DIR="${HOME}/.local/state/agent-config"
mkdir -p -- "$LOCK_DIR"
exec 9>>"$LOCK_DIR/agenda-stamp.lock"
if flock -n -E 75 9; then
  :
else
  rc=$?
  if [ "$rc" -eq 75 ]; then
    echo 'agenda-busy: another stamp is writing; no entry written' >&2
  fi
  exit "$rc"
fi

# Derive all civil-date strings and the initial filename from the same instant.
CLOCK=$(TZ='Asia/Seoul' date '+%Y-%m-%d %a %H:%M|%Y|%m|%B|%Y-%m-%d %A|%Y%m%dT%H%M%S')
IFS='|' read -r TIMESTAMP YEAR MONTH_NUM MONTH_NAME DAY_ENTRY ID <<< "$CLOCK"

# 태그 검증
ORG_TAGS=""
if [ -n "$TAGS" ]; then
  VALIDATED=""
  IFS=':' read -ra TAG_ARRAY <<< "$TAGS"
  for tag in "${TAG_ARRAY[@]}"; do
    [ -z "$tag" ] && continue
    if echo "$tag" | grep -qP '[^a-z0-9]'; then
      echo "WARNING: invalid tag '$tag'. Skipping." >&2
      continue
    fi
    [ -n "$VALIDATED" ] && VALIDATED="${VALIDATED}:${tag}" || VALIDATED="$tag"
  done
  [ -n "$VALIDATED" ] && ORG_TAGS=" :${VALIDATED}:"
fi

# from 식별자 자동 생성 — agent@device
AGENT="${AGENT_ID:-pi}"
FROM="${AGENT}@${DEVICE}"

# 엔트리를 임시 파일로 (멀티라인 안전)
ENTRY_FILE=$(mktemp)
trap 'rm -f -- "$ENTRY_FILE" || :' EXIT
echo "**** ${DESC}${ORG_TAGS}" > "$ENTRY_FILE"
echo "<${TIMESTAMP}>" >> "$ENTRY_FILE"
echo "from: ${FROM}" >> "$ENTRY_FILE"
if [ -n "$BODY" ]; then
  echo "$BODY" >> "$ENTRY_FILE"
fi

# python으로 reverse datetree 삽입
export _AG_DIR="$ORG_DIR" _AG_DEVICE="$DEVICE" _AG_ID="$ID" _AG_TIME="$TIMESTAMP"
export _AG_YEAR="$YEAR" _AG_MNUM="$MONTH_NUM" _AG_MNAME="$MONTH_NAME" _AG_DAY="$DAY_ENTRY" _AG_ENTRY="$ENTRY_FILE"
python3 << 'PYEOF'
import os
from pathlib import Path
import stat
import subprocess
import sys
import tempfile

agenda_file = os.environ.get('AGENDA_FILE')
year = os.environ['_AG_YEAR']
month_num = os.environ['_AG_MNUM']
month_name = os.environ['_AG_MNAME']
day_entry = os.environ['_AG_DAY']
entry_file = os.environ['_AG_ENTRY']

with open(entry_file, 'r') as f:
    entry_lines = f.read().rstrip('\n').split('\n')

device = os.environ['_AG_DEVICE']
org_dir = os.environ['_AG_DIR']
if not agenda_file:
    found = subprocess.check_output([
        'find', org_dir, '-name', f'*__agenda_{device}.org',
        '(', '-type', 'f', '-o', '-type', 'l', ')', '-print0',
    ])
    candidates = sorted(os.fsdecode(path) for path in found.split(b'\0') if path)
    if len(candidates) > 1:
        raise SystemExit('agenda-ambiguous: set AGENDA_FILE to one exact path; no entry written\n'
                         + '\n'.join(repr(path) for path in candidates))
    if candidates:
        agenda_file = candidates[0]

created = not agenda_file
if created:
    ident = os.environ['_AG_ID']
    agenda_file = os.path.join(org_dir, f'{ident}--agent-agenda__agenda_{device}.org')
    target = Path(agenda_file)
    if os.path.lexists(target):
        raise SystemExit(f'agenda-target-exists: {agenda_file!r}; no entry written')
    timestamp = os.environ['_AG_TIME']
    content = (f'#+title:      agent-agenda\n#+date:       [{timestamp}]\n'
               f'#+filetags:   :{device}:agenda:\n#+identifier: {ident}\n'
               f'#+export_file_name: {ident}.md\n#+category:   Agent\n\n')
    mask = os.umask(0)
    os.umask(mask)
    mode = 0o666 & ~mask
else:
    # Replace the referent, not the symlink, and never create through a dangling link.
    target = Path(agenda_file).resolve(strict=True)
    if not target.is_file():
        raise SystemExit(f'agenda-not-regular: {agenda_file!r}; no entry written')
    with target.open('r+') as f:
        mode = stat.S_IMODE(os.fstat(f.fileno()).st_mode)
        content = f.read()

lines = content.split('\n')

# 헤더 끝 찾기
header_end = 0
for i, line in enumerate(lines):
    if line.startswith('#+') or line.strip() == '':
        header_end = i + 1
    else:
        break

body = lines[header_end:]
header = lines[:header_end]

year_heading = f"* {year}"
month_heading = f"** {year}-{month_num} {month_name}"
day_heading = f"*** {day_entry}"

# 연도 찾기/생성
year_idx = None
for i, line in enumerate(body):
    if line.strip() == year_heading:
        year_idx = i
        break
if year_idx is None:
    body.insert(0, year_heading)
    year_idx = 0

# 월 찾기/생성
month_idx = None
for i in range(year_idx + 1, len(body)):
    if body[i].startswith('* ') and body[i] != year_heading:
        break
    if body[i].strip() == month_heading:
        month_idx = i
        break
if month_idx is None:
    body.insert(year_idx + 1, month_heading)
    month_idx = year_idx + 1

# 일 찾기/생성
day_idx = None
for i in range(month_idx + 1, len(body)):
    if body[i].startswith('* ') or body[i].startswith('** '):
        break
    if body[i].strip() == day_heading:
        day_idx = i
        break
if day_idx is None:
    body.insert(month_idx + 1, day_heading)
    day_idx = month_idx + 1

# 엔트리 삽입 (일 헤딩 바로 다음)
for j, eline in enumerate(entry_lines):
    body.insert(day_idx + 1 + j, eline)

result = '\n'.join(header + body)
# A failed write or close must leave the destination alone. Rename only after close.
temp = None
try:
    with tempfile.NamedTemporaryFile(mode='w', dir=target.parent, prefix='.agenda-stamp-', delete=False) as f:
        temp = f.name
        f.write(result)
        f.flush()
        os.fchmod(f.fileno(), mode)
        os.fsync(f.fileno())
    os.replace(temp, target)
    temp = None
finally:
    if temp is not None:
        os.unlink(temp)

# A lost receipt is not a failed write. Use a separate stream so a failed
# stdout flush does not get retried at Python shutdown and change the exit status.
def notice(message):
    try:
        print(message, file=sys.stderr, flush=True)
    except (OSError, UnicodeError):
        pass


try:
    if sys.stdout is None:
        raise OSError('stdout is closed')
    with os.fdopen(os.dup(sys.stdout.fileno()), 'w',
                   encoding=sys.stdout.encoding, errors=sys.stdout.errors) as receipt:
        print(f'Stamped: {entry_lines[0]}\n{entry_lines[1]}', file=receipt)
except (OSError, UnicodeError):
    notice('agenda-written: entry recorded; stdout receipt unavailable')
if created:
    notice(f'Created: {agenda_file}')
PYEOF
