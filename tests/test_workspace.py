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
            "scripts/performance", "scripts/recovery", "launcher", "network",
            "cloud", "dashboard", "reports", "tests",
        ]
        for rel in required:
            self.assertTrue((ROOT / rel).is_dir(), f"Missing directory: {rel}")

    def test_profile_safe_defaults(self):
        template = json.loads(
            (ROOT / "cloud/profiles/realme-ai-pont-tv11.template.json").read_text(encoding="utf-8")
        )
        verified = json.loads(
            (ROOT / "cloud/profiles/realme-ai-pont-tv11.verified.json").read_text(encoding="utf-8")
        )
        schema = json.loads((ROOT / "cloud/config.schema.json").read_text(encoding="utf-8"))
        for key in schema["required"]:
            self.assertIn(key, template)
            self.assertIn(key, verified)
        self.assertTrue(template["launcher"]["keep_stock_launcher"])
        self.assertEqual(template["debloat"]["mode"], "dry_run")
        self.assertIn("com.google.android.gms", template["debloat"]["never_touch"])
        self.assertIn("com.android.vending", template["debloat"]["never_touch"])

    def test_recovery_scripts_have_no_hardcoded_lan_ips(self):
        for ps1 in (ROOT / "scripts/recovery").glob("*.ps1"):
            text = ps1.read_text(encoding="utf-8")
            self.assertNotIn("10.237.", text, f"Hardcoded LAN IP found in {ps1.name}")
            self.assertNotIn("D:\\SMART-TV-2.0", text, f"Hardcoded local path found in {ps1.name}")

    def test_dashboard_and_server_hardening(self):
        srv = (ROOT / "dashboard/serve-dashboard.py").read_text(encoding="utf-8")
        self.assertIn("127.0.0.1", srv)
        self.assertIn("X-Content-Type-Options", srv)
        self.assertIn("list_directory", srv)
        app_js = (ROOT / "dashboard/app.js").read_text(encoding="utf-8")
        self.assertIn("No benchmark report found yet", app_js)
        self.assertIn("escapeHtml", app_js)

    def test_live_local_dashboard_http_security(self):
        import importlib.util
        import socketserver
        import threading
        import urllib.error
        import urllib.request

        spec = importlib.util.spec_from_file_location("serve_dashboard", ROOT / "dashboard/serve-dashboard.py")
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)

        with socketserver.TCPServer(("127.0.0.1", 0), mod.QuietHandler) as httpd:
            port = httpd.server_address[1]
            t = threading.Thread(target=httpd.serve_forever, daemon=True)
            t.start()
            try:
                with urllib.request.urlopen(f"http://127.0.0.1:{port}/dashboard/") as resp:
                    self.assertEqual(resp.status, 200)
                    self.assertEqual(resp.headers.get("X-Content-Type-Options"), "nosniff")
                    self.assertEqual(resp.headers.get("X-Frame-Options"), "DENY")
                    self.assertEqual(resp.headers.get("Cache-Control"), "no-store")
                with self.assertRaises(urllib.error.HTTPError) as ctx:
                    urllib.request.urlopen(f"http://127.0.0.1:{port}/reports/")
                self.assertEqual(ctx.exception.code, 403)
            finally:
                httpd.shutdown()


if __name__ == "__main__":
    unittest.main()
