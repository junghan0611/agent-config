import copy
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from xml.etree import ElementTree

from render import dot

ROOT = Path(__file__).resolve().parent
EXAMPLE = json.loads((ROOT / 'examples/library.json').read_text(encoding='utf-8'))


class DiagramTest(unittest.TestCase):
	def test_owner_core_and_unknown_independent(self):
		result = dot(EXAMPLE)
		lines = [line for line in result.splitlines() if line.startswith(('n1 [', 'n2 [', 'n3 ['))]
		self.assertIn('[내 담당]', lines[0])
		self.assertNotIn('★ 핵심', lines[0])
		self.assertIn('BORDER="1"', lines[0])
		self.assertIn('★ 핵심', lines[1])
		self.assertIn('BORDER="3"', lines[1])
		self.assertNotIn('[내 담당]', lines[1])
		self.assertIn('[내 담당] · ★ 핵심', lines[2])
		self.assertIn('모름:', lines[2])
		self.assertIn('기록 보존 기간', lines[2])

	def test_direction_and_evidence_in_text_and_style(self):
		result = dot(EXAMPLE)
		for label, style in [('관측', 'solid'), ('문서', 'dashed'), ('제안', 'dashed'), ('모름', 'dotted')]:
			line = next(line for line in result.splitlines() if f'[{label}]' in line)
			self.assertIn(f'style={style}', line)
			self.assertIn('dir=' + ('none' if label == '모름' else 'forward'), line)
			if label in ('관측', '문서'):
				self.assertIn('POINT-SIZE="9"', line)

	def test_text_escaped_and_output_stable(self):
		spec = copy.deepcopy(EXAMPLE)
		spec['nodes'][0]['title'] = '<IMG SRC="file"/> & label'
		result = dot(spec)
		self.assertIn('&lt;IMG SRC=&quot;file&quot;/&gt; &amp; label', result)
		self.assertEqual(dot(spec), result)

	def test_reject_bad_inputs(self):
		for case in ('duplicate', 'dangling', 'bad-status', 'missing-basis', 'bad-flag', 'coordinates'):
			with self.subTest(case=case):
				spec = copy.deepcopy(EXAMPLE)
				if case == 'duplicate': spec['nodes'].append(spec['nodes'][0])
				if case == 'dangling': spec['edges'][0]['to'] = 'nowhere'
				if case == 'bad-status': spec['edges'][0]['status'] = 'believed'
				if case == 'missing-basis': del spec['edges'][0]['basis']
				if case == 'bad-flag': spec['nodes'][0]['mine'] = 'yes'
				if case == 'coordinates': spec['nodes'][0]['at'] = [0, 0]
				with self.assertRaises((ValueError, KeyError)):
					dot(spec)

	@unittest.skipUnless(shutil.which('dot'), 'Graphviz required for SVG smoke')
	def test_real_svg(self):
		with tempfile.TemporaryDirectory() as directory:
			output = Path(directory) / 'diagram.svg'
			run = subprocess.run([sys.executable, str(ROOT / 'render.py'), str(ROOT / 'examples/library.json'), str(output)], capture_output=True, check=True, timeout=25)
			self.assertFalse(run.stderr)
			svg = ElementTree.parse(output).getroot()
			words = ''.join(svg.itertext())
			for needle in ('[내 담당]', '★ 핵심', '모름:', '공용 책장'):
				self.assertIn(needle, words)


if __name__ == '__main__':
	unittest.main()
