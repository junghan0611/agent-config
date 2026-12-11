#!/usr/bin/env python3
"""Herdr App copy install on a disposable home; no desktop needed."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class HerdrSetupTest(unittest.TestCase):
	def setUp(self):
		tmp = tempfile.TemporaryDirectory()
		self.addCleanup(tmp.cleanup)
		self.home = Path(tmp.name) / 'app'
		self.keys = self.home / 'keys.json'
		self.mod = self.home / 'mods/tmux-prefix'

	def setup(self, *flags, ok=True):
		r = subprocess.run(['bash', 'run.sh', 'setup:herdr-app', *flags], cwd=ROOT,
			env={**os.environ, 'HERDR_APP_HOME': str(self.home)}, capture_output=True, text=True, timeout=5)
		self.assertEqual(r.returncode == 0, ok, r.stdout + r.stderr)

	def test_baseline_copy_and_unchanged_reinstall(self):
		self.setup()
		base = json.loads(self.keys.read_bytes())
		shared = json.loads((ROOT / 'herdr/app/keys.json').read_bytes())
		self.assertNotIn('ctrl-b', base['global'])
		self.assertNotIn('ctrl-b', base['terminal'])
		self.assertNotIn('mod:tmux-prefix', base)
		self.assertEqual(base['global'].get('alt-pagedown'), shared['global'].get('alt-pagedown'))
		self.assertEqual(base['terminal']['ctrl-shift-v'], shared['terminal']['ctrl-shift-v'])
		self.assertFalse(self.keys.is_symlink())
		self.assertFalse(self.mod.exists())
		self.setup()
		self.assertEqual(list(self.home.glob('keys.json.before-install.*')), [])

	def test_prefix_and_disable_keep_backups(self):
		self.setup()
		base = self.keys.read_bytes()
		self.setup('--prefix')
		content = json.loads(self.keys.read_bytes())
		self.assertEqual(content['global']['ctrl-b'], 'mod.open:tmux-prefix')
		self.assertEqual(content['terminal']['ctrl-b'], 'mod.open:tmux-prefix')
		self.assertEqual(content['terminal']['ctrl-shift-v'], 'terminal.paste')
		self.assertEqual(content['mod:tmux-prefix']['ctrl-b'], 'tmux-prefix.send-prefix')
		self.assertEqual({p.name for p in self.mod.iterdir()}, {'main.js', 'mod.json'})
		self.assertEqual(next(self.home.glob('keys.json.before-install.*')).read_bytes(), base)
		self.setup()
		self.assertEqual(self.keys.read_bytes(), base)
		self.assertTrue(self.mod.is_dir())

	def test_refuses_modified_mod_without_touching_keys(self):
		self.setup()
		base = self.keys.read_bytes()
		self.mod.mkdir(parents=True)
		(self.mod / 'main.js').write_text('custom')
		self.setup('--prefix', ok=False)
		self.assertEqual(self.keys.read_bytes(), base)
		self.assertEqual((self.mod / 'main.js').read_text(), 'custom')

	def test_refuses_keys_symlink(self):
		self.home.mkdir()
		target = self.home / 'elsewhere'
		target.write_text('custom')
		self.keys.symlink_to(target)
		self.setup('--prefix', ok=False)
		self.assertEqual(target.read_text(), 'custom')
		self.assertFalse(self.mod.exists())


if __name__ == '__main__':
	unittest.main()
