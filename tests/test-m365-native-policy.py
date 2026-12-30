#!/usr/bin/env python3
"""Check that the opt-in native profiles exclude only the known Microsoft integrations."""

import json
import tomllib
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
MICROSOFT_APPS = {
	"outlook-email": "connector_4aaab2856305417b993eca9a216aaf6e",
	"outlook-calendar": "connector_e6a7394682e24467ac68c60696f275a4",
	"sharepoint": "connector_1e4f6a44acf14e3ca1d96672f8c945bc",
	"teams": "connector_246af0940da3457da0e751171dc1ce60",
}


class M365NativePolicy(unittest.TestCase):
	def test_claude_filters_the_server_not_permissions_or_all_connectors(self):
		profile = json.loads((ROOT / "claude/m365-off.settings.json").read_text())
		self.assertEqual(profile, {"deniedMcpServers": [
			{"serverName": "claude.ai Microsoft 365"},
			{"serverUrl": "https://microsoft365.mcp.claude.com/*"},
		]})

	def test_codex_disables_both_layers_without_touching_other_plugins(self):
		profile = tomllib.loads((ROOT / "codex/m365-off.config.toml").read_text())
		self.assertEqual(profile, {
			"plugins": {f"{name}@{market}": {"enabled": False}
			            for name in MICROSOFT_APPS
			            for market in ("openai-curated-remote", "openai-curated")},
			"apps": {app_id: {"enabled": False} for app_id in MICROSOFT_APPS.values()},
		})


if __name__ == "__main__":
	unittest.main()
