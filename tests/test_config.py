import os
import subprocess
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


class ProjectTests(unittest.TestCase):
    def test_required_files_exist(self):
        required = [
            "compose.yml", ".env.example", "Makefile", "README.md",
            ".devcontainer/devcontainer.json",
        ] + [f"scripts/{name}.sh" for name in (
            "setup", "check", "start", "stop", "restart", "status", "logs",
            "backup", "restore",
        )]
        for name in required:
            self.assertTrue((ROOT / name).is_file(), name)

    def test_bash_syntax(self):
        for script in (ROOT / "scripts").glob("*.sh"):
            subprocess.run(["bash", "-n", str(script)], check=True)

    def test_example_env_has_no_real_secret(self):
        text = (ROOT / ".env.example").read_text()
        self.assertIn("CAMBIE_ESTA_CLAVE", text)
        self.assertNotIn("WINDOWS_PASSWORD=admin", text)

    def test_compose_syntax(self):
        if subprocess.run(["bash", "-lc", "command -v docker"], capture_output=True).returncode:
            self.skipTest("Docker no está instalado")
        env = os.environ.copy()
        env["WINDOWS_PASSWORD"] = "Clave-Prueba-Temporal-2026"
        result = subprocess.run(
            ["docker", "compose", "--env-file", str(ROOT / ".env.example"),
             "-f", str(ROOT / "compose.yml"), "config"],
            cwd=ROOT, env=env, capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_make_help_lists_commands_in_spanish(self):
        result = subprocess.run(
            ["make", "help"], cwd=ROOT, capture_output=True, text=True, check=True,
        )
        for command in ("setup", "check", "start", "stop", "backup", "restore"):
            self.assertIn(command, result.stdout)

    def test_destructive_scripts_require_confirmation(self):
        backup = (ROOT / "scripts/backup.sh").read_text()
        restore = (ROOT / "scripts/restore.sh").read_text()
        self.assertIn("¿Continuar?", backup)
        self.assertIn("¿Continuar?", restore)
        self.assertIn("previous-windows", restore)


if __name__ == "__main__":
    unittest.main()
