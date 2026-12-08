#!/usr/bin/env python3
"""Remove only explicitly approved, path-bound JSON symbol false positives."""
import json
from pathlib import Path, PurePosixPath
import re
import sys


SYMBOL = re.compile(r'(?:CMD|RSP)_[A-Z0-9_]{1,100}\Z')
FIELD = re.compile(rb'^\s*"key": "((?:CMD|RSP)_[A-Z0-9_]{1,100})",?\s*$')
SNAPSHOT_LAYOUT = 'projects/*/snapshot/project.json'
SNAPSHOT_HEADER = re.compile(rb'diff --git a/(projects/[A-Za-z0-9_-][A-Za-z0-9_.-]*/snapshot/project\.json) b/\1')


def matching_lines(diff, path):
	# Same line numbering as _scan.sh secret_added_content, including the blank
	# separators. Only unquoted, exact safe diff headers can authorize a match.
	wanted = f'diff --git a/{path} b/{path}'.encode()
	number = 0
	in_hunk = matched = False
	for line in diff.split(b'\n'):
		if line.startswith(b'diff --git '):
			number += 1
			matched = bool(SNAPSHOT_HEADER.fullmatch(line)) if path == SNAPSHOT_LAYOUT else line == wanted
			in_hunk = False
		elif line.startswith(b'@@ '):
			number += 1
			in_hunk = True
		elif in_hunk and line.startswith(b'+'):
			number += 1
			if matched and (field := FIELD.fullmatch(line[1:])):
				yield number, field[1].decode('ascii')


def main(diff_file, report_file, path, symbols):
	if path != SNAPSHOT_LAYOUT and (not re.fullmatch(r'[A-Za-z0-9_.\-/]+\.json', path)
			or path.startswith('/') or '..' in PurePosixPath(path).parts):
		return 1
	allowed = set(symbols.splitlines())
	if not allowed or any(not SYMBOL.fullmatch(s) for s in allowed):
		return 1
	lines = dict(matching_lines(Path(diff_file).read_bytes(), path))
	report = Path(report_file)
	findings = json.loads(report.read_text())
	if not isinstance(findings, list) or not findings:
		return 1  # Never convert an empty or malformed scan failure to success.
	kept = []
	for hit in findings:
		n = hit.get('StartLine')
		symbol = lines.get(n) if type(n) is int and n == hit.get('EndLine') else None
		if not (symbol in allowed and hit.get('RuleID') == 'generic-api-key'
		        and hit.get('Secret') == symbol and hit.get('Match') == f'key": "{symbol}"'):
			kept.append(hit)
	report.write_text(json.dumps(kept), encoding='utf-8')
	return int(bool(kept))


if __name__ == '__main__':
	sys.exit(main(*sys.argv[1:]))
