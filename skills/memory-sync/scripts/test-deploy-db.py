#!/usr/bin/env python3
"""Synthetic tests for deploy-db.sh (sender) and deploy-db-install.sh (receiver).

Every case runs under a throwaway HOME with a fake `node` (Andenken CLI), a fake Andenken `run.sh`
(`verify … --db-only`) and a fake `curl` (Ollama probe) first on PATH; no real data root, Ollama,
OpenRouter or ssh host is touched. The fakes record argv and environment so the tests can prove the
key never reaches an argv and the db-only contract variables are what the receiver sets.

Run: python3 -I skills/memory-sync/scripts/test-deploy-db.py   (needs bash, flock, pgrep, sha256sum)
"""

import hashlib
import os
import shutil
import subprocess
import tempfile
import time
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SENDER = os.path.join(HERE, "deploy-db.sh")
RECEIVER = os.path.join(HERE, "deploy-db-install.sh")
SET = ["sessions.lance", "session-manifest.json", "durable-manifest.json", "s0-held.json",
	"session-policy.json", "md.lance", "md-manifest.json"]
KEY = "fixture-token"
PUBLIC_Q = "what is a digital garden"

# Fake Andenken CLI (python, so it can hash). The receiver scrubs the environment, so behaviour comes
# from $HOME/fake-mode:
#   ok          every query returns one row; a hosted query outside the SHA-256 allowlist is refused
#   fail        every query returns no rows
#   fail-live   rows only while ANDENKEN_DATA points at a staging dir (.incoming-*)
#   allow-all   hosted allowlist ignored (an Andenken that does not refuse unapproved queries)
#   verify-fail fake run.sh fails `verify … --db-only`
FAKE_NODE = r"""#!/usr/bin/env python3
import hashlib, json, os, sys
home = os.environ["HOME"]
with open(os.path.join(home, "node-argv.log"), "a") as f: f.write(" ".join(sys.argv) + "\n")
with open(os.path.join(home, "node-env.log"), "a") as f:
	f.write("\n".join(f"{k}={v}" for k, v in os.environ.items()) + "\n--\n")
try:
	mode = open(os.path.join(home, "fake-mode")).read().strip()
except FileNotFoundError:
	mode = "ok"
args = sys.argv[3:]  # cli.mjs cli.ts <cmd> <query> ...
cmd, query = args[0], args[1]
axis = "SESSION" if cmd == "search-sessions" else "MD"
allow = os.environ.get(f"ANDENKEN_{axis}_QUERY_PUBLIC_SHA256")
if allow is not None and mode != "allow-all":
	if hashlib.sha256(query.encode()).hexdigest() not in allow.split(","):
		print(json.dumps({"error": "query not in public allowlist"})); sys.exit(1)
if mode == "fail" or (mode == "fail-live" and ".incoming-" not in os.environ.get("ANDENKEN_DATA", "")):
	print(json.dumps({"results": []}))
else:
	print(json.dumps({"results": [{"x": 1}]}))
"""
FAKE_RUN = r"""#!/bin/sh
printf '%s DB_ONLY=%s DATA=%s\n' "$*" "$ANDENKEN_DB_ONLY" "$ANDENKEN_DATA" >> "$HOME/run-argv.log"
[ "$(cat "$HOME/fake-mode" 2>/dev/null)" = verify-fail ] && exit 1
exit 0
"""
FAKE_CURL = r"""#!/bin/sh
[ -e "$HOME/ollama-up" ] && { echo '{"models":[{"name":"bge-m3:latest"}]}'; exit 0; }
exit 7
"""


def read(p):
	with open(p) as f:
		return f.read()


def write(p, body, mode=None):
	with open(p, "w") as f:
		f.write(body)
	if mode is not None:
		os.chmod(p, mode)


def tree(root):
	"""{relative path: bytes} for every file under root (dirs implied)."""
	out = {}
	for dp, _, fns in os.walk(root):
		for f in fns:
			p = os.path.join(dp, f)
			with open(p, "rb") as fh:
				out[os.path.relpath(p, root)] = fh.read()
	return out


class Base(unittest.TestCase):
	def setUp(self):
		self.tmp = tempfile.mkdtemp(prefix="deploy-db-test-")
		self.home = os.path.join(self.tmp, "home")
		self.andenken = os.path.join(self.home, "repos", "gh", "andenken")
		self.data = os.path.join(self.andenken, "data")
		os.makedirs(os.path.join(self.andenken, "node_modules", "tsx", "dist"))
		os.makedirs(self.data)
		write(os.path.join(self.andenken, "node_modules", "tsx", "dist", "cli.mjs"), "")
		write(os.path.join(self.andenken, "cli.ts"), "")
		write(os.path.join(self.andenken, "run.sh"), FAKE_RUN, 0o755)
		self.bin = os.path.join(self.tmp, "bin")
		os.makedirs(self.bin)
		write(os.path.join(self.bin, "node"), FAKE_NODE, 0o755)
		write(os.path.join(self.bin, "curl"), FAKE_CURL, 0o755)
		self.env = {"HOME": self.home, "PATH": self.bin + os.pathsep + os.environ["PATH"]}

	def tearDown(self):
		shutil.rmtree(self.tmp, ignore_errors=True)

	def mode(self, m):
		write(os.path.join(self.home, "fake-mode"), m)

	def ollama(self):
		write(os.path.join(self.home, "ollama-up"), "")

	def make_set(self, root, tag):
		"""Write a complete synthetic DB set under root whose bytes carry `tag`."""
		for e in SET:
			if e.endswith(".lance"):
				os.makedirs(os.path.join(root, e, "data"), exist_ok=True)
				write(os.path.join(root, e, "data", "part-0.lance"), f"{tag}:{e}\n")
			else:
				write(os.path.join(root, e), f'{{"tag":"{tag}","entry":"{e}"}}\n')

	def stage(self, tag="new", name=".incoming-20260101T000000-aaaaaaaa"):
		st = os.path.join(self.data, name)
		os.makedirs(st)
		os.chmod(st, 0o700)
		self.make_set(st, tag)
		files = sorted(tree(st))
		out = subprocess.run(["sha256sum", *files], cwd=st, capture_output=True, check=True).stdout
		with open(os.path.join(st, ".sums"), "wb") as f:
			f.write(out)
		return name

	def receive(self, mode, name, hosted="-", entries=SET):
		return subprocess.run(["bash", RECEIVER, mode, name, hosted, *entries], env=self.env, capture_output=True, text=True)

	def data_tree(self):
		return {k: v for k, v in tree(self.data).items() if not k.startswith(".sync-sessions.lock")}

	def leftovers(self):
		return sorted(e for e in os.listdir(self.data) if e.startswith((".incoming-", ".old-")))

	def env_file(self):
		p = os.path.join(self.home, ".env.local")
		return read(p) if os.path.exists(p) else None

	def log(self, name):
		p = os.path.join(self.home, name)
		return read(p) if os.path.exists(p) else ""


class LocalMode(Base):
	"""Cyborg: local Ollama queries, ~/.env.local gets the two ollama profiles."""

	def test_fresh_install(self):
		self.ollama()
		p = self.receive("local", self.stage())
		self.assertEqual(p.returncode, 0, p.stderr)
		self.assertEqual(self.leftovers(), [])
		self.assertIn(b"new:", self.data_tree()["sessions.lance/data/part-0.lance"])
		self.assertIn("export ANDENKEN_SESSION_PROFILE=ollama-bge-m3-1024", self.env_file())
		self.assertIn("export ANDENKEN_MD_PROFILE=ollama-bge-m3-1024", self.env_file())
		self.assertNotIn("DB_ONLY", self.log("node-env.log"))

	def test_missing_ollama_refuses_before_swap(self):
		self.make_set(self.data, "old")
		before = self.data_tree()
		p = self.receive("local", self.stage())
		self.assertEqual(p.returncode, 10)
		self.assertEqual(self.data_tree(), before)
		self.assertEqual(self.leftovers(), [])

	def test_hosted_query_is_not_for_local(self):
		self.ollama()
		self.assertEqual(self.receive("local", self.stage(), hosted=PUBLIC_Q).returncode, 2)

	def test_staged_query_failure_changes_nothing(self):
		self.ollama()
		self.mode("fail")
		self.make_set(self.data, "old")
		before = self.data_tree()
		p = self.receive("local", self.stage())
		self.assertEqual(p.returncode, 19)
		self.assertEqual(self.data_tree(), before)
		self.assertEqual(self.leftovers(), [])
		self.assertIsNone(self.env_file())

	def test_live_query_failure_rolls_back_old_and_removes_new_only(self):
		self.ollama()
		self.mode("fail-live")
		self.make_set(self.data, "old")
		os.remove(os.path.join(self.data, "s0-held.json"))  # target never had this entry
		before = self.data_tree()
		p = self.receive("local", self.stage())
		self.assertEqual(p.returncode, 19, p.stderr)
		self.assertIn("rolled back", p.stderr)
		self.assertEqual(self.data_tree(), before)
		self.assertFalse(os.path.exists(os.path.join(self.data, "s0-held.json")))
		self.assertEqual(self.leftovers(), [])
		self.assertIsNone(self.env_file())

	def test_env_write_failure_rolls_back(self):
		self.ollama()
		os.makedirs(os.path.join(self.home, ".env.local"))  # unwritable as a file
		self.make_set(self.data, "old")
		before = self.data_tree()
		p = self.receive("local", self.stage())
		self.assertEqual(p.returncode, 19, p.stderr)
		self.assertEqual(self.data_tree(), before)
		self.assertEqual(self.leftovers(), [])

	def test_env_written_in_one_rename_through_symlink(self):
		self.ollama()
		real = os.path.join(self.tmp, "dotfiles-env")
		write(real, "export OTHER=1\nexport ANDENKEN_MD_PROFILE=stale\n", 0o640)
		os.symlink(real, os.path.join(self.home, ".env.local"))
		p = self.receive("local", self.stage())
		self.assertEqual(p.returncode, 0, p.stderr)
		self.assertTrue(os.path.islink(os.path.join(self.home, ".env.local")))  # symlink kept, target replaced
		body = read(real)
		self.assertIn("export OTHER=1", body)
		self.assertEqual(body.count("ANDENKEN_SESSION_PROFILE=ollama-bge-m3-1024"), 1)
		self.assertEqual(body.count("ANDENKEN_MD_PROFILE=ollama-bge-m3-1024"), 1)
		self.assertNotIn("stale", body)
		self.assertEqual(os.stat(real).st_mode & 0o777, 0o640)
		self.assertEqual([f for f in os.listdir(self.tmp) if ".deploy-" in f], [])


class DbOnlyMode(Base):
	"""Every other machine: Andenken v2026.12.7 DB-only contract, no ~/.env.local change."""

	def test_default_is_verify_and_recent_only(self):
		write(os.path.join(self.home, ".env.local"), f"export OPENROUTER_API_KEY={KEY}\nexport KEEP=1\n")
		before_env = self.env_file()
		self.make_set(self.data, "old")
		p = self.receive("db-only", self.stage())
		self.assertEqual(p.returncode, 0, p.stderr)
		self.assertIn("stored recent only — semantic not enabled", p.stdout)
		self.assertEqual(self.env_file(), before_env)  # untouched
		self.assertNotIn(b"old:", b"".join(self.data_tree().values()))
		runs = self.log("run-argv.log")
		for axis in ("sessions", "md"):
			self.assertIn(f"verify {axis} --db-only DB_ONLY=1 DATA={self.data}/.incoming-", runs)  # staged
			self.assertIn(f"verify {axis} --db-only DB_ONLY=1 DATA={self.data}\n", runs)  # live
		envlog = self.log("node-env.log")
		self.assertIn("ANDENKEN_DB_ONLY=1", envlog)
		self.assertNotIn("QUERY", envlog)  # no hosted variables without an approved query
		self.assertNotIn(KEY, envlog)
		self.assertNotIn("ANDENKEN_SESSION_PROFILE", envlog)
		self.assertIn("--mode recent", self.log("node-argv.log"))
		self.assertNotIn("search-md", self.log("node-argv.log"))

	def test_no_ollama_and_no_key_still_installs(self):
		p = self.receive("db-only", self.stage())
		self.assertEqual(p.returncode, 0, p.stderr)
		self.assertIsNone(self.env_file())

	def test_db_only_verify_failure_changes_nothing(self):
		self.mode("verify-fail")
		self.make_set(self.data, "old")
		before = self.data_tree()
		p = self.receive("db-only", self.stage())
		self.assertEqual(p.returncode, 19)
		self.assertIn("verify sessions --db-only failed", p.stderr)
		self.assertEqual(self.data_tree(), before)
		self.assertEqual(self.leftovers(), [])

	def test_hosted_approved_query_both_axes_and_unapproved_refused(self):
		write(os.path.join(self.home, ".env.local"), f"export OPENROUTER_API_KEY={KEY}\n")
		before_env = self.env_file()
		p = self.receive("db-only", self.stage(), hosted=PUBLIC_Q)
		self.assertEqual(p.returncode, 0, p.stderr)
		self.assertIn("hosted approved query sessions 1, md 1 rows; unapproved refused", p.stdout)
		self.assertEqual(self.env_file(), before_env)
		envlog = self.log("node-env.log")
		digest = hashlib.sha256(PUBLIC_Q.encode()).hexdigest()
		for axis in ("SESSION", "MD"):
			self.assertIn(f"ANDENKEN_{axis}_QUERY_PROFILE=openrouter-bge-m3-query-1024", envlog)
			self.assertIn(f"ANDENKEN_{axis}_QUERY_PUBLIC_SHA256={digest}", envlog)
			self.assertIn(f"ANDENKEN_{axis}_QUERY_API_KEY={KEY}", envlog)  # environment only
		self.assertNotIn(KEY, self.log("node-argv.log") + self.log("run-argv.log") + p.stdout + p.stderr)
		for block in envlog.split("\n--\n"):  # scrubbed: only HOME/PATH + what the receiver set
			for line in filter(None, block.splitlines()):
				name = line.split("=", 1)[0]
				self.assertTrue(name in ("HOME", "PATH", "PWD", "SHLVL", "_", "OLDPWD", "LC_CTYPE")
					or name.startswith("ANDENKEN_") or name.startswith("PYTHON"), name)  # PYTHON*: the fake's NixOS wrapper

	def test_hosted_unapproved_not_refused_fails(self):
		write(os.path.join(self.home, ".env.local"), f"export OPENROUTER_API_KEY={KEY}\n")
		self.mode("allow-all")
		self.make_set(self.data, "old")
		before = self.data_tree()
		p = self.receive("db-only", self.stage(), hosted=PUBLIC_Q)
		self.assertEqual(p.returncode, 19)
		self.assertIn("unapproved hosted query was not refused", p.stderr)
		self.assertEqual(self.data_tree(), before)

	def test_hosted_without_key_refuses_before_swap(self):
		self.make_set(self.data, "old")
		before = self.data_tree()
		p = self.receive("db-only", self.stage(), hosted=PUBLIC_Q)
		self.assertEqual(p.returncode, 10)
		self.assertEqual(self.data_tree(), before)
		self.assertEqual(self.leftovers(), [])
		self.assertIsNone(self.env_file())


class Guards(Base):
	def test_key_only_reaches_a_builtin_export(self):
		# A wrapper such as `env KEY=… node …` puts the key in an argv that the fake node cannot observe
		# (env execs away), so pin the source: $KEY may only be assigned, tested, or exported.
		for n, line in enumerate(read(RECEIVER).splitlines(), 1):
			if "$KEY" in line or "${KEY" in line:
				code = line.strip()
				ok = (code.startswith(("KEY=", '[ -n "$KEY" ]')) or code == 'export "ANDENKEN_${ax}_QUERY_API_KEY=$KEY"')
				self.assertTrue(ok and "env " not in code and "node " not in code, f"line {n}: {code}")

	def test_staged_checksum_mismatch_changes_nothing(self):
		self.make_set(self.data, "old")
		before = self.data_tree()
		name = self.stage()
		with open(os.path.join(self.data, name, "md-manifest.json"), "a") as f:
			f.write("tampered\n")
		p = self.receive("db-only", name)
		self.assertEqual(p.returncode, 18)
		self.assertEqual(self.data_tree(), before)
		self.assertEqual(self.leftovers(), [])

	def test_stage_mode_and_entry_names_are_checked(self):
		self.make_set(self.data, "old")
		before = self.data_tree()
		name = self.stage()
		os.chmod(os.path.join(self.data, name), 0o755)
		self.assertEqual(self.receive("db-only", name).returncode, 2)  # not 0700
		os.chmod(os.path.join(self.data, name), 0o700)
		self.assertEqual(self.receive("db-only", name, entries=["../escape"]).returncode, 2)
		self.assertEqual(self.receive("db-only", name, entries=[]).returncode, 2)
		self.assertEqual({k: v for k, v in self.data_tree().items() if not k.startswith(".incoming-")}, before)

	def test_writer_lock_held_is_busy(self):
		self.make_set(self.data, "old")
		before = self.data_tree()
		lock = os.path.join(self.data, ".sync-sessions.lock")
		write(lock, "")
		holder = subprocess.Popen(["flock", lock, "sleep", "30"])
		try:
			time.sleep(0.3)
			p = self.receive("db-only", self.stage())
		finally:
			holder.kill()
			holder.wait()
		self.assertEqual(p.returncode, 75)
		self.assertEqual(self.data_tree(), before)
		self.assertEqual(self.leftovers(), [])

	def test_andenken_process_running_is_busy(self):
		self.make_set(self.data, "old")
		before = self.data_tree()
		# same cmdline shape as `node …/tsx/dist/cli.mjs …/andenken/cli.ts search-sessions …`
		fake = subprocess.Popen(["python3", "-c", "import time; time.sleep(60)", os.path.join(self.andenken, "cli.ts"), "search-sessions"])
		try:
			time.sleep(0.3)
			p = self.receive("db-only", self.stage())
		finally:
			fake.kill()
			fake.wait()
		self.assertEqual(p.returncode, 75)
		self.assertEqual(self.data_tree(), before)

	def test_out_of_order_and_bad_arguments(self):
		self.make_set(self.data, "old")
		before = self.data_tree()
		self.assertEqual(self.receive("db-only", ".incoming-20260101T000000-cccccccc").returncode, 2)  # never staged
		self.assertEqual(self.receive("db-only", "sessions.lance").returncode, 2)  # not a stage name
		self.assertEqual(self.receive("openrouter-bge-m3-1024", self.stage()).returncode, 2)  # unknown mode
		name = self.stage(name=".incoming-20260101T000000-bbbbbbbb")
		os.makedirs(os.path.join(self.data, ".old-20260101T000000-bbbbbbbb"))  # an earlier interrupted swap
		self.assertEqual(self.receive("db-only", name).returncode, 2)
		self.assertEqual({k: v for k, v in self.data_tree().items() if not k.startswith(".incoming-")}, before)


class Sender(Base):
	def setUp(self):
		super().setUp()
		self.src = os.path.join(self.tmp, "src")
		os.makedirs(self.src)
		self.make_set(self.src, "src")

	def send(self, *args):
		return subprocess.run(["bash", SENDER, *args], env=self.env, capture_output=True, text=True)

	def test_dry_run_copies_nothing(self):
		p = self.send("--from", self.src, "--dry-run", "local")
		self.assertEqual(p.returncode, 0, p.stderr)
		self.assertIn("dry-run: nothing copied", p.stdout)
		self.assertEqual(os.listdir(self.data), [])

	def test_incomplete_set_is_refused(self):
		os.remove(os.path.join(self.src, "session-policy.json"))
		p = self.send("--from", self.src, "local")
		self.assertEqual(p.returncode, 2)
		self.assertEqual(os.listdir(self.data), [])

	def test_usage_errors(self):
		self.assertEqual(self.send("--from", self.src).returncode, 2)  # no target
		self.assertEqual(self.send("--from", self.src, "--hosted-query", "", "oracle").returncode, 2)
		p = self.send("--from", self.src, "--hosted-query", PUBLIC_Q, "local")
		self.assertEqual(p.returncode, 2)
		self.assertEqual(self.leftovers(), [])

	def test_local_end_to_end(self):
		self.ollama()
		self.make_set(self.data, "old")
		p = self.send("--from", self.src, "local")
		self.assertEqual(p.returncode, 0, p.stderr)
		self.assertEqual(tree(self.src), {k: v for k, v in self.data_tree().items() if k.split("/")[0] in SET})
		self.assertEqual(self.leftovers(), [])
		self.assertIn("ollama-bge-m3-1024", self.env_file())


if __name__ == "__main__":
	unittest.main(verbosity=2)
