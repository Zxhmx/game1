import os
import subprocess
import unittest


class ExportWrapperTests(unittest.TestCase):
    def test_disables_ffdec_update_checks_for_export(self):
        repository = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
        script = os.path.join(repository, "tools", "export_with_ffdec.ps1")
        with open(script, "r", encoding="utf-8") as handle:
            content = handle.read()
        self.assertIn("-config check.updates.enabled=false -cli -export", content)

    def test_missing_ffdec_jar_fails_before_java_runs(self):
        repository = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
        script = os.path.join(repository, "tools", "export_with_ffdec.ps1")
        result = subprocess.run(
            [
                "powershell",
                "-NoProfile",
                "-ExecutionPolicy",
                "Bypass",
                "-File",
                script,
                "-FfdecJar",
                "missing.jar",
                "-SwfPath",
                "missing.swf",
            ],
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            universal_newlines=True,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("missing.jar", result.stdout)
        self.assertNotIn("Unable to access jarfile", result.stdout)


if __name__ == "__main__":
    unittest.main()
