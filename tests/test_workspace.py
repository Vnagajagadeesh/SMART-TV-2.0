"""Validation suite for SMART TV 2.0 workspace structure, schemas, and safe defaults."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class TestWorkspace(unittest.TestCase):
    def test_required_directories_exist(self):
        required = [
            "docs", "research", "diagnostics/device-detection", "diagnostics/network",
            "diagnostics/performance", "scripts/backup", "scripts/debloat",
            "scripts/performance", "launcher", "network", "cloud", "dashboard",
            "backups", "reports", "tests",
        ]
        for rel in required:
            self.assertTrue((ROOT / rel).is_dir(), f"Missing directory: {rel}")

    def test_profile_safe_defaults(self):
        profile = json.loads((ROOT / "cloud/profiles/realme-ai-pont-tv11.template.json").read_text(encoding="utf-8"))
        schema = json.loads((ROOT / "cloud/config.schema.json").read_text(encoding="utf-8"))
        for key in schema["required"]:
            self.assertIn(key, profile)
        self.assertTrue(profile["launcher"]["keep_stock_launcher"])
        self.assertEqual(profile["debloat"]["mode"], "dry_run")
        self.assertIn("com.google.android.gms", profile["debloat"]["never_touch"])
        self.assertIn("com.android.vending", profile["debloat"]["never_touch"])

    def test_reports_generated(self):
        self.assertTrue((ROOT / "reports/environment-check.json").is_file())
        self.assertTrue((ROOT / "reports/network-benchmark.json").is_file())


if __name__ == "__main__":
    unittest.main()
