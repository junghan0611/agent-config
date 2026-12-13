#!/usr/bin/env python3
"""Open the local markup window and save one PNG at a preannounced path."""
import argparse
import datetime as dt
import fcntl
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import os
from pathlib import Path
import secrets
import shutil
import subprocess
import sys
import tempfile
import time
from zoneinfo import ZoneInfo


ASSETS = Path(__file__).resolve().parent
MAX_BYTES = 32 * 1024 * 1024
WINDOW_SECONDS = 30 * 60
PNG_HEADER = b'\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR'
PNG_END = b'\x00\x00\x00\x00IEND\xaeB`\x82'


def next_path(folder):
	stamp = dt.datetime.now(ZoneInfo('Asia/Seoul')).replace(microsecond=0)
	while any(folder.glob(stamp.strftime('%Y%m%dT%H%M%S') + '--*')):
		stamp += dt.timedelta(seconds=1)
	return folder / stamp.strftime('%Y%m%dT%H%M%S--draw.png')


def save_png(path, data):
	# Stage next to the target; hard-link the finished file without replacing anything.
	with tempfile.NamedTemporaryFile(dir=path.parent, prefix='.draw-') as tmp:
		tmp.write(data)
		tmp.flush()
		os.fsync(tmp.fileno())
		os.link(tmp.name, path)


class DrawServer(HTTPServer):
	def __init__(self, path):
		super().__init__(('127.0.0.1', 0), Handler)
		self.path = path
		self.token = secrets.token_urlsafe(32)
		self.host = f'127.0.0.1:{self.server_port}'
		self.origin = f'http://{self.host}'
		self.finished = False
		self.timeout = 0.5

	def get_request(self):
		sock, address = super().get_request()
		sock.settimeout(5)
		return sock, address


class Handler(BaseHTTPRequestHandler):
	def log_message(self, *_):
		pass

	def reply(self, status, data, content_type='application/json; charset=utf-8'):
		self.send_response(status)
		self.send_header('Content-Type', content_type)
		self.send_header('Content-Length', str(len(data)))
		self.send_header('Cache-Control', 'no-store')
		self.send_header('X-Content-Type-Options', 'nosniff')
		self.send_header('X-Frame-Options', 'DENY')
		self.end_headers()
		self.wfile.write(data)

	def result(self, status, **fields):
		self.reply(status, json.dumps(fields).encode())

	def do_GET(self):
		if self.headers.get('Host') != self.server.host:
			self.result(HTTPStatus.FORBIDDEN, error='Unexpected host')
			return
		assets = {'/': ('index.html', 'text/html; charset=utf-8'),
			'/markup.js': ('markup.js', 'text/javascript; charset=utf-8')}
		if self.path not in assets:
			self.result(HTTPStatus.NOT_FOUND, error='Not found')
			return
		name, media = assets[self.path]
		self.reply(HTTPStatus.OK, (ASSETS / name).read_bytes(), media)

	def do_POST(self):
		srv = self.server
		if (self.path not in ('/save', '/cancel') or self.headers.get('Host') != srv.host
				or self.headers.get('Origin') != srv.origin
				or not secrets.compare_digest(self.headers.get('X-Draw-Token', '').encode(), srv.token.encode())):
			self.result(HTTPStatus.FORBIDDEN, error='Not this draw window')
			return
		if self.path == '/cancel':
			srv.finished = True
			self.result(HTTPStatus.OK, cancelled=True)
			return
		length = self.headers.get('Content-Length', '')
		if self.headers.get('Content-Type') != 'image/png' or not length.isascii() or not length.isdigit() or len(length) > 8:
			self.result(HTTPStatus.BAD_REQUEST, error='Expected a bounded PNG')
			return
		size = int(length)
		if size < 45 or size > MAX_BYTES:
			self.result(HTTPStatus.REQUEST_ENTITY_TOO_LARGE, error='PNG must be at most 32 MiB')
			return
		data = self.rfile.read(size)
		if len(data) != size or not data.startswith(PNG_HEADER) or not data.endswith(PNG_END):
			self.result(HTTPStatus.BAD_REQUEST, error='Expected a complete PNG')
			return
		try:
			save_png(srv.path, data)
		except FileExistsError:
			self.result(HTTPStatus.CONFLICT, error='Destination already exists; open a new draw session')
			return
		except OSError:
			self.result(HTTPStatus.INTERNAL_SERVER_ERROR, error='Could not save to the screenshot folder')
			return
		srv.finished = True
		self.result(HTTPStatus.OK, path=str(srv.path))


def serve(folder):
	# A local folder lock keeps the announced timestamp unique among live draw windows.
	fd = os.open(folder, os.O_RDONLY | os.O_DIRECTORY)
	try:
		try:
			fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
		except BlockingIOError as error:
			raise RuntimeError('A draw window is already open for this folder; finish it or wait for expiry') from error
		path = next_path(folder)
		with DrawServer(path) as server:
			print(json.dumps({'url': f'{server.origin}/#{server.token}', 'path': str(path)}), flush=True)
			# The launcher needs the receipt, not a pipe held open by the window.
			with open(os.devnull, 'w') as null:
				os.dup2(null.fileno(), sys.stdout.fileno())
				os.dup2(null.fileno(), sys.stderr.fileno())
			deadline = time.monotonic() + WINDOW_SECONDS
			while not server.finished and time.monotonic() < deadline:
				server.handle_request()
	finally:
		os.close(fd)


def launch(folder):
	if not (os.environ.get('DISPLAY') or os.environ.get('WAYLAND_DISPLAY')):
		raise RuntimeError('No graphical display on this host; run draw on your desktop')
	edge = shutil.which('microsoft-edge')
	opener = [edge] if edge else [shutil.which('xdg-open')]
	if not opener[0]:
		raise RuntimeError('Install Microsoft Edge or a desktop browser with xdg-open')
	server = subprocess.Popen([sys.executable, __file__, '--serve', '--dir', str(folder)],
		stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, text=True, start_new_session=True)
	try:
		with server.stdout:
			line = server.stdout.readline()
		if not line:
			raise RuntimeError('Draw window could not start')
		receipt = json.loads(line)
		url = receipt['url']
		cmd = [edge, f'--app={url}'] if edge else [*opener, url]
		subprocess.Popen(cmd, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
			stderr=subprocess.DEVNULL, start_new_session=True)
	except BaseException:
		server.terminate()
		server.wait()
		raise
	print(f"Planned PNG: {receipt['path']} (press Save PNG in the window)")


def main():
	parser = argparse.ArgumentParser(description=__doc__)
	parser.add_argument('--dir', type=Path, default=Path.home() / 'sync' / 'screenshot')
	parser.add_argument('--serve', action='store_true', help=argparse.SUPPRESS)
	args = parser.parse_args()
	try:
		folder = args.dir.expanduser().resolve(strict=True)
		(serve if args.serve else launch)(folder)
	except (OSError, RuntimeError) as error:
		parser.exit(1, f'draw: {error}\n')


if __name__ == '__main__':
	main()
