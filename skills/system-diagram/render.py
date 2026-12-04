#!/usr/bin/env python3
"""Turn a semantic diagram JSON into local Graphviz DOT or SVG."""
import argparse
from html import escape
import json
from pathlib import Path
import re
import subprocess

ROLE = {
	"actor": ("사람·팀", "#E4F4ED"),
	"system": ("시스템", "#E7F0FB"),
	"data": ("자료", "#F0EBF8"),
}
STATUS = {
	"observed": ("관측", "solid", "#285D57"),
	"documented": ("문서", "dashed", "#425D80"),
	"proposed": ("제안", "dashed", "#78539A"),
	"unknown": ("모름", "dotted", "#885B1A"),
}
FONT = "Noto Sans CJK KR"


def text(value):
	if not isinstance(value, str) or not value.strip() or any(ord(c) < 32 for c in value):
		raise ValueError("Expected nonempty single-line text")
	return escape(value, quote=True)


def fields(obj, allowed):
	if not isinstance(obj, dict) or set(obj) - set(allowed.split()):
		raise ValueError(f"Unexpected fields; expected: {allowed}")


def rows(obj, key, limit=None):
	values = obj.get(key, [])
	if not isinstance(values, list) or (limit is not None and len(values) > limit):
		raise ValueError(f"{key}: expected an array" + (f" of at most {limit} entries" if limit else ""))
	return values


def dot(spec):
	fields(spec, "question nodes edges notes")
	question = text(spec["question"])
	notes = [text(value) for value in rows(spec, "notes", 3)]
	legend = ["[내 담당] 직접 맡는 일   ★ 핵심: 그림의 중심", "관측 — 실선   문서/제안 — 점선(라벨로 구분)   모름 — 점선(촘촘)"]
	header = '<TABLE BORDER="0" CELLBORDER="0" CELLPADDING="3">' + ''.join(
		f'<TR><TD><FONT POINT-SIZE="{size}">{line}</FONT></TD></TR>'
		for size, line in [(22, question), *((10, line) for line in legend + notes)]) + '</TABLE>'
	out = ["digraph diagram {",
		f'graph [rankdir=LR, bgcolor="#F7F9FC", pad=0.3, nodesep=0.4, ranksep=0.65, fontname="{FONT}", labelloc=t, label=<{header}>];',
		f'node [shape=plain, fontname="{FONT}"];',
		f'edge [fontname="{FONT}", fontsize=11, penwidth=1.6];']
	ids = {}
	for node in rows(spec, "nodes"):
		fields(node, "id title role mine core detail unknown")
		ident = node["id"]
		if not isinstance(ident, str) or not re.fullmatch(r"[a-zA-Z][a-zA-Z0-9_-]*", ident) or ident in ids:
			raise ValueError(f"Invalid or duplicate node id: {ident!r}")
		ref = ids[ident] = f"n{len(ids)}"
		role, color = ROLE[node.get("role", "system")]
		for flag in ("mine", "core"):
			if type(node.get(flag, False)) is not bool:
				raise ValueError(f"{ident}: {flag} must be boolean")
		badges = " · ".join(value for flag, value in [("mine", "[내 담당]"), ("core", "★ 핵심")] if node.get(flag))
		lines = [(10, role)]
		if badges:
			lines.append((12, f'<FONT COLOR="#283D70"><B>{badges}</B></FONT>'))
		lines.append((16, f'<B>{text(node["title"])}</B>'))
		lines += [(11, text(item)) for item in rows(node, "detail", 2)]
		lines += [(11, f'<FONT COLOR="#885B1A"><B>모름:</B>&#160;{text(item)}</FONT>') for item in rows(node, "unknown", 2)]
		label = ''.join(f'<TR><TD ALIGN="LEFT"><FONT POINT-SIZE="{size}">{line}</FONT></TD></TR>' for size, line in lines)
		border = 3 if node.get("core") else 1
		out.append(f'{ref} [label=<<TABLE BORDER="{border}" CELLBORDER="0" CELLPADDING="5" COLOR="#586D86" BGCOLOR="{color}">{label}</TABLE>>];')
	if not ids:
		raise ValueError("At least one node is required")
	for edge in rows(spec, "edges"):
		fields(edge, "from to label status basis direction")
		start, end = ids[edge["from"]], ids[edge["to"]]
		status = edge["status"]
		word, style, color = STATUS[status]
		direction = edge.get("direction", "none" if status == "unknown" else "forward")
		if direction not in ("forward", "both", "none"):
			raise ValueError("direction must be forward, both or none")
		if status in ("observed", "documented") and "basis" not in edge:
			raise ValueError("observed/documented edges require a short basis")
		label = f'[{word}] {text(edge["label"])}'
		if "basis" in edge:
			label += f'<BR/><FONT POINT-SIZE="9">{text(edge["basis"])}</FONT>'
		label = f'<TABLE BORDER="0" CELLBORDER="0" CELLPADDING="3"><TR><TD>{label}</TD></TR></TABLE>'
		out.append(f'{start} -> {end} [label=<{label}>, style={style}, color="{color}", fontcolor="{color}", dir={direction}];')
	return '\n'.join(out + ['}', ''])


def main():
	parser = argparse.ArgumentParser(description=__doc__)
	parser.add_argument("spec", type=Path)
	parser.add_argument("output", type=Path, help=".dot (stdlib only) or .svg (requires dot on PATH)")
	args = parser.parse_args()
	try:
		if args.output.suffix not in (".dot", ".svg"):
			raise ValueError("Output must end in .dot or .svg")
		source = dot(json.loads(args.spec.read_text(encoding="utf-8")))
		if args.output.suffix == '.svg':
			try:
				result = subprocess.run(["dot", "-Tsvg"], input=source.encode(), capture_output=True, timeout=20, check=True)
			except FileNotFoundError:
				raise ValueError("Graphviz dot is unavailable; use .dot or provide dot on PATH") from None
			except subprocess.CalledProcessError as err:
				raise ValueError(err.stderr.decode(errors="replace").strip() or "dot failed") from None
			args.output.write_bytes(result.stdout)
		else:
			args.output.write_text(source, encoding="utf-8")
	except (ValueError, KeyError, TypeError, OSError, subprocess.TimeoutExpired) as err:
		parser.error(str(err))


if __name__ == '__main__':
	main()
