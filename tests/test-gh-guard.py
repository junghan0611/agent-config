#!/usr/bin/env python3
"""The gh account guard against a fake gh and a synthetic HOME. No network."""

import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

GUARD = Path(__file__).resolve().parents[1] / "skills/ghcli/scripts/gh"
ME, CO = "junghan0611", "moconembeddedai-collab"
FAKE = '''#!/usr/bin/env python3
import json, os, sys
a = sys.argv[1:]
tok = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN") or ""
if a[:2] == ["auth", "token"]:
	who = a[a.index("-u") + 1]
	if who in os.environ["FAKE_ACCOUNTS"].split(","):
		print("tok:" + who); sys.exit(0)
	sys.exit(1)
if a[:2] == ["api", "user"] and "--jq" in a:
	print(os.environ.get("FAKE_LOGIN") or tok.removeprefix("tok:")); sys.exit(0)
print(json.dumps({"as": tok.removeprefix("tok:") or "default", "args": a}))
'''


class GuardTest(unittest.TestCase):
	def setUp(self):
		tmp = tempfile.TemporaryDirectory(prefix="gh-guard-")
		self.addCleanup(tmp.cleanup)
		self.home = Path(tmp.name).resolve()
		for d in ("bin", "guard"):
			(self.home / d).mkdir()
		fake = self.home / "bin/gh"
		fake.write_text(FAKE)
		fake.chmod(0o755)
		(self.home / "guard/gh").symlink_to(GUARD)
		self.mine = self.repo("repos/gh/mine", "git@github.com:junghan0611/mine.git")
		self.work = self.repo("repos/work/mocon/app", "git@github.com:MoConLab-platform/app.git")
		self.poc = self.repo("repos/work/mocon/poc", "git@github.com:moconembeddedai-collab/poc.git")
		self.third = self.repo("repos/3rd/x", "https://github.com/someone/x.git")
		self.empty = self.home / "else"
		self.empty.mkdir()

	def repo(self, rel, url):
		d = self.home / rel
		d.mkdir(parents=True)
		subprocess.run(["git", "init", "-q", str(d)], check=True)
		subprocess.run(["git", "-C", str(d), "remote", "add", "origin", url], check=True)
		return d

	def gh(self, cwd, *args, **env):
		base = {k: v for k, v in os.environ.items() if not k.startswith(("GH_", "GITHUB_")) and k != "CI"}
		base |= {"HOME": str(self.home), "PATH": f"{self.home}/guard:{self.home}/bin:{os.environ['PATH']}",
			"FAKE_ACCOUNTS": f"{ME},{CO}"} | env
		return subprocess.run([str(self.home / "guard/gh"), *args], cwd=cwd, env=base, capture_output=True, text=True)

	def runs_as(self, who, cwd, *args, **env):
		r = self.gh(cwd, *args, **env)
		self.assertEqual(r.returncode, 0, r.stderr)
		out = json.loads(r.stdout)
		self.assertEqual((out["as"], out["args"]), (who, list(args)))

	def stops(self, cwd, *args, **env):
		r = self.gh(cwd, *args, **env)
		self.assertEqual((r.returncode, r.stdout), (3, ""), r.stderr)
		self.assertIn("stopped before writing", r.stderr)
		self.assertNotIn("tok:", r.stderr)

	def test_account_follows_owner(self):
		self.runs_as(ME, self.mine, "issue", "create", "--title", "t", "--body", "b")
		self.runs_as(ME, self.mine, "issue", "create", "-R", "junghan0611/entwurf", "--title", "t")
		self.runs_as(CO, self.work, "pr", "create", "--fill")
		self.runs_as(CO, self.poc, "issue", "comment", "1", "--body", "b")
		self.runs_as(ME, self.empty, "release", "create", "v1", "--repo=junghan0611/x")
		self.runs_as(CO, self.empty, "issue", "-R", "MoConLab-platform/app", "create")

	def test_company_account_never_from_personal_folder(self):
		self.stops(self.mine, "issue", "create", "-R", "MoConLab-platform/app")
		self.stops(self.mine, "pr", "comment", "https://github.com/moconembeddedai-collab/poc/pull/1", "-b", "x")
		self.stops(self.work, "issue", "create", "-R", "junghan0611/mine")
		self.stops(self.mine, "issue", "create", GH_REPO="MoConLab-platform/app")

	def test_unknown_or_conflicting_target_stops(self):
		self.stops(self.third, "issue", "create")
		self.stops(self.empty, "issue", "create")
		self.stops(self.mine, "issue", "create", "-R", "teamgoqual/x")
		self.stops(self.mine, "issue", "create", "-R", "ghe.example.com/junghan0611/x")
		self.stops(self.mine, "issue", "comment", "https://github.com/someone/x/issues/1", "-R", "junghan0611/mine")
		self.stops(self.mine, "issue", "transfer", "1", "someone/x")
		self.stops(self.mine, "repo", "create", "bare-name", "--private")
		self.stops(self.mine, "gist", "create", "f")
		subprocess.run(["git", "-C", str(self.mine), "remote", "add", "upstream", "git@github.com:someone/mine.git"], check=True)
		self.stops(self.mine, "pr", "create")

	def test_url_after_a_switch_is_still_the_target(self):
		for flag in ("-d", "-s", "-a", "-c", "-m"):
			self.stops(self.mine, "pr", "merge", flag, "https://github.com/someone/x/pull/1")
		self.runs_as(ME, self.mine, "issue", "comment", "1", "--body", "https://github.com/someone/x/issues/1")

	def test_api(self):
		self.runs_as(ME, self.mine, "api", "repos/junghan0611/x/issues", "-f", "title=t")
		self.runs_as(ME, self.mine, "api", "-XPATCH", "/repos/{owner}/{repo}/issues/1")
		self.runs_as(CO, self.empty, "api", "--method=DELETE", "repos/MoConLab-platform/app/labels/x")
		self.stops(self.mine, "api", "-X", "POST", "https://api.github.com/repos/someone/x/issues")
		self.stops(self.mine, "api", "user/repos", "-f", "name=x")
		self.stops(self.mine, "api", "graphql", "-f", "query=mutation { x }")
		self.stops(self.mine, "api", "graphql", "-F", "query=@q.graphql")
		self.stops(self.mine, "api", "graphql", "--input", "q.json")
		self.runs_as("default", self.mine, "api", "graphql", "-f", "query=query { viewer { login } }")

	def test_reads_never_stop(self):
		self.runs_as(CO, self.mine, "issue", "list", "-R", "MoConLab-platform/app")
		self.runs_as("default", self.third, "pr", "view", "1")
		self.runs_as("default", self.empty, "auth", "status")
		self.runs_as("default", self.mine, "issue", "list", FAKE_ACCOUNTS="other")

	def test_environment_token(self):
		self.runs_as(ME, self.mine, "issue", "create", GH_TOKEN="tok:" + CO)
		self.runs_as(ME, self.mine, "issue", "create", GITHUB_TOKEN="tok:" + CO)
		self.stops(self.third, "issue", "create", GH_TOKEN="tok:" + CO)
		self.runs_as("sorge-bot", self.third, "issue", "comment", "1", GH_TOKEN="tok:sorge-bot")
		self.runs_as("ghs_app", self.third, "issue", "comment", "1", GH_TOKEN="ghs_app")
		self.runs_as(CO, self.third, "issue", "create", GH_TOKEN="tok:" + CO, CI="true")

	def test_missing_or_wrong_login_stops(self):
		self.stops(self.mine, "issue", "create", FAKE_ACCOUNTS=CO)
		self.stops(self.mine, "issue", "create", FAKE_LOGIN=CO)

	def test_explicit_account(self):
		self.runs_as(ME, self.third, "issue", "create", GH_AS=ME)
		self.runs_as(CO, self.mine, "api", "user/repos", "-f", "name=x", GH_AS=CO)
		self.stops(self.third, "issue", "create", GH_AS="nobody")


if __name__ == "__main__":
	unittest.main()
