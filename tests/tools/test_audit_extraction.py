import os
import tempfile
import unittest

from tools.audit_extraction import audit_tree


class ExtractionAuditTests(unittest.TestCase):
    def test_accepts_reference_text_and_images(self):
        with tempfile.TemporaryDirectory() as folder:
            with open(os.path.join(folder, "frame.as"), "wb") as handle:
                handle.write(b"stop();")
            with open(os.path.join(folder, "image.png"), "wb") as handle:
                handle.write(b"\x89PNG\r\n\x1a\n")
            report = audit_tree(folder)
        self.assertTrue(report["passed"])
        self.assertEqual(report["blocked_files"], [])

    def test_blocks_executables_and_reports_urls(self):
        with tempfile.TemporaryDirectory() as folder:
            with open(os.path.join(folder, "payload.exe"), "wb") as handle:
                handle.write(b"MZ")
            with open(os.path.join(folder, "frame.as"), "wb") as handle:
                handle.write(b"getURL('https://unknown.invalid/x')")
            report = audit_tree(folder)
        self.assertFalse(report["passed"])
        self.assertEqual(report["blocked_files"], ["payload.exe"])
        self.assertEqual(report["external_references"], ["https://unknown.invalid/x"])

    def test_reports_relative_legacy_service_paths(self):
        with tempfile.TemporaryDirectory() as folder:
            with open(os.path.join(folder, "frame.as"), "wb") as handle:
                handle.write(b"loadVariables('./save/request_key.htm')")
            report = audit_tree(folder)
        self.assertTrue(report["passed"])
        self.assertEqual(report["external_references"], ["./save/request_key.htm"])


if __name__ == "__main__":
    unittest.main()
