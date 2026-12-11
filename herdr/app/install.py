#!/usr/bin/env python3
"""Copy the shared Herdr App bindings; opt in to the tmux-prefix mod."""
import argparse
import json
import os
from pathlib import Path
import shutil
import tempfile

APP = Path(__file__).resolve().parent
EXAMPLE = APP.parent / 'layout/tmux-prefix'
MOD = 'tmux-prefix'
MOD_FILES = ('main.js', 'mod.json')


def replace_keys(path, content):
	if path.is_file() and path.read_bytes() == content:
		return
	if path.is_file():
		with tempfile.NamedTemporaryFile(dir=path.parent, prefix='keys.json.before-install.', delete=False) as backup:
			backup.write(path.read_bytes())
		print(f'Backup: {backup.name}')
	with tempfile.NamedTemporaryFile(dir=path.parent, prefix='.keys-install.', delete=False) as stage:
		try:
			stage.write(content)
			stage.close()
			os.replace(stage.name, path)
		finally:
			Path(stage.name).unlink(missing_ok=True)


def install(home, prefix):
	keys_path = home / 'keys.json'
	if keys_path.is_symlink() or (keys_path.exists() and not keys_path.is_file()):
		raise ValueError(f'Refusing to replace a non-regular keys file: {keys_path}')
	content = (APP / 'keys.json').read_bytes()
	keys = json.loads(content)
	if not isinstance(keys, dict) or any(not isinstance(v, dict) for v in keys.values()):
		raise ValueError('Shared keys.json does not contain key sections')
	snippet = json.loads((EXAMPLE / 'keys.json').read_bytes())
	changed = False
	for section, bindings in snippet.items():
		target = keys.setdefault(section, {}) if prefix else keys.get(section)
		if target is None:
			continue
		for key, action in bindings.items():
			if prefix and key not in target:
				target[key] = action
				changed = True
			elif prefix and target[key] != action:
				raise ValueError(f'Conflicting shared key: {section}/{key}')
			elif not prefix and target.get(key) == action:
				del target[key]
				changed = True
		if not prefix and changed and not target and section == f'mod:{MOD}':
			del keys[section]
	if changed:
		content = (json.dumps(keys, ensure_ascii=False, indent=2) + '\n').encode()
	if prefix:
		mods = home / 'mods'
		destination = mods / MOD
		assets = {name: (EXAMPLE / 'mods' / MOD / name).read_bytes() for name in MOD_FILES}
		if mods.is_symlink() or destination.is_symlink():
			raise ValueError(f'Refusing to install through a mod symlink: {destination}')
		if destination.exists():
			for name, blob in assets.items():
				dest = destination / name
				if dest.is_symlink() or not dest.is_file() or dest.read_bytes() != blob:
					raise ValueError(f'Existing mod differs; back it up manually first: {destination}')
		else:
			mods.mkdir(parents=True, exist_ok=True)
			with tempfile.TemporaryDirectory(dir=mods, prefix='.prefix-install.') as tmp:
				staging = Path(tmp) / MOD
				staging.mkdir()
				for name, blob in assets.items():
					(staging / name).write_bytes(blob)
				staging.rename(destination)
	home.mkdir(parents=True, exist_ok=True)
	replace_keys(keys_path, content)
	print(f'{keys_path}: ' + ('Ctrl+B prefix enabled' if prefix else 'prefix-free baseline'))


def main():
	parser = argparse.ArgumentParser(description=__doc__)
	parser.add_argument('--prefix', action='store_true', help='enable Ctrl+B for Herdr; leave tmux Alt+C alone')
	args = parser.parse_args()
	home = Path(os.environ.get('HERDR_APP_HOME') or Path.home() / '.config/herdr-app')
	if not home.is_absolute():
		parser.error('HERDR_APP_HOME must be absolute')
	try:
		install(home, args.prefix)
	except (OSError, ValueError) as err:
		parser.exit(1, f'Herdr App setup: {err}\n')


if __name__ == '__main__':
	main()
