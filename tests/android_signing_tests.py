"""Signing policy regression tests. No key generation, no exports and no uploads."""
import os
from pathlib import Path
import secrets
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import android_aab as build
import android_verify as verify


class SigningTests(unittest.TestCase):
    def setUp(self):
        private = TemporaryDirectory()
        self.addCleanup(private.cleanup)
        self.folder = Path(private.name)
        # An empty, non-keystore fixture. The JDK calls in this class are mocked.
        self.fixture = self.folder / "empty.fixture"
        self.fixture.touch()
        self.pin = ":".join(["A4"] * 32)
        self.text = "Entry type: PrivateKeyEntry\nOwner: CN=Example\nSHA256: " + self.pin
        self.values = {
            build.PREFIX + "PATH": str(self.fixture),
            build.PREFIX + "USER": "fixture",
            build.PREFIX + "PASSWORD": secrets.token_urlsafe(32),
            verify.PIN_ENV: self.pin,
        }
        variables = patch.dict(os.environ, self.values, clear=True)
        variables.start()
        self.addCleanup(variables.stop)

    def test_missing_pin_or_key_stops_before_build(self):
        for name in self.values:
            with self.subTest(name=name), patch.dict(os.environ):
                del os.environ[name]
                with patch.object(build, "bundletool") as download, patch.object(build, "run") as run:
                    with self.assertRaisesRegex(RuntimeError, "RELEASE SIGNING BLOCKED"):
                        build.build("not-used", False)
                    download.assert_not_called()
                    run.assert_not_called()

    def test_preflight_checks_the_alias_and_passes_password_by_environment(self):
        with patch.object(build, "run", return_value=self.text) as run:
            self.assertEqual(build.release_credentials()[0], self.fixture)
            argv, kwargs = run.call_args
            self.assertIn("-storepass:env", argv)
            self.assertIn("fixture", argv)
            self.assertNotIn(self.values[build.PREFIX + "PASSWORD"], argv)
            self.assertEqual(set(kwargs["extra_env"]), {verify.PASS_ENV})

    def test_mismatched_untrusted_or_public_only_certificates(self):
        for text in (self.text.replace("A4", "AF"), self.text.replace("PrivateKeyEntry", "trustedCertEntry"),
                     self.text + "\nSigner #2:", self.text + "\nCN=TEST ONLY", self.text + "\nCN=Android Debug"):
            with patch.object(build, "run", return_value=text), self.assertRaises(RuntimeError):
                build.release_credentials()

    def test_disallow_key_in_project_or_unsafe_alias(self):
        for field, value in (("PATH", str(ROOT / "project.godot")), ("USER", "-option")):
            with patch.dict(os.environ, {build.PREFIX + field: value}), patch.object(build, "run") as run:
                with self.assertRaises(RuntimeError):
                    build.release_credentials()
                run.assert_not_called()

    def test_release_preflight_rejects_other_git_trees(self):
        (self.folder / ".git").touch()  # Worktrees can have a .git file in place of a directory.
        with patch.object(build, "run") as run, self.assertRaises(RuntimeError):
            build.release_credentials()
        run.assert_not_called()

    def test_malformed_fingerprint_not_silently_normalized(self):
        plain = self.pin.replace(":", "")
        with patch.dict(os.environ, {verify.PIN_ENV: plain}):
            self.assertEqual(verify.upload_pin(), plain.lower())
        for value in (self.pin + ":", self.pin.replace(":", "::"), "G" * 64):
            with patch.dict(os.environ, {verify.PIN_ENV: value}), self.assertRaises(RuntimeError):
                verify.upload_pin()

    def test_child_environment_omits_secrets(self):
        unwanted = (verify.PASS_ENV, "KIVRIM_KEY_PASS", "_JAVA_OPTIONS", "JDK_JAVA_OPTIONS", "JAVA_TOOL_OPTIONS")
        with patch.dict(os.environ, {name: secrets.token_urlsafe(32) for name in unwanted}), \
                patch.object(subprocess, "run", return_value=subprocess.CompletedProcess([], 0, b"")) as run:
            verify.run("godot")
            child_env = run.call_args.kwargs["env"]
            self.assertFalse(set(child_env).intersection({*self.values, *unwanted}))

    def test_test_only_fingerprint_cannot_be_pinned_for_upload(self):
        test = self.text.replace("Example", "KIVRIM KARGO TEST ONLY")
        self.assertEqual(verify.certificate_digest(test, True), "a4" * 32)
        with self.assertRaises(RuntimeError):
            verify.certificate_digest(test, False)
        with self.assertRaises(RuntimeError):
            verify.certificate_digest(self.text, True)
        with self.assertRaises(RuntimeError):
            verify.certificate_digest(test.replace("KIVRIM KARGO", "OTHER"), True)

    def test_wrong_file_or_mode_is_rejected_before_tools(self):
        test = Path("fixture-TEST-ONLY.aab")
        for args in (dict(bundle=test), dict(bundle=Path("fixture.aab"), test_only=True),
                     dict(bundle=test, test_only=True, debug=True), dict(apk=Path("fixture.apk"), test_only=True)):
            with patch.object(verify, "run") as run, self.assertRaises(RuntimeError):
                verify.verify(**args)
            run.assert_not_called()

    def test_export_exception_restores_both_templates(self):
        config, manifest = self.folder / "config", self.folder / "manifest"
        config.write_bytes(b"androidGradlePlugin: '8.6.1'\r\n")
        manifest.write_bytes(b'<profileable android:shell="true" android:enabled="true" tools:targetApi="29" />')
        original = config.read_bytes(), manifest.read_bytes()
        with patch.object(build, "CONFIG", config), patch.object(build, "MANIFEST", manifest):
            with self.assertRaisesRegex(RuntimeError, "forced failure"), build.release_template():
                self.assertIn(verify.AGP.encode(), config.read_bytes())
                self.assertNotIn(b"profileable", manifest.read_bytes())
                raise RuntimeError("forced failure")
        self.assertEqual(original, (config.read_bytes(), manifest.read_bytes()))

    def test_candidate_names_and_no_previous_version_overwrite(self):
        current = build.artifact_names(True)
        self.assertEqual(current[0], "KivrimKargo-0.7.0-rc2-TEST-ONLY.aab")
        self.assertEqual(build.artifact_names(False)[0], "KivrimKargo-0.7.0-rc2.aab")
        self.assertFalse(set(current).intersection(build.artifact_names(False)))
        previous = self.folder / "KivrimKargo-0.7.0-TEST-ONLY.aab"
        previous.write_bytes(b"old candidate")
        stage = self.folder / "staging"
        stage.mkdir()
        for name in current:
            (stage / name).write_bytes(b"new candidate")
        with patch.object(build, "OUT", self.folder):
            build.install_outputs(stage, current)
            self.assertEqual(previous.read_bytes(), b"old candidate")
            for name in current:
                self.assertEqual((self.folder / name).read_bytes(), b"new candidate")
            with patch.object(build, "bundletool") as download, self.assertRaisesRegex(RuntimeError, "already exists"):
                build.build("not-used", True)
            download.assert_not_called()

    def test_output_collision_after_preflight_rolls_back_new_files_only(self):
        stage = self.folder / "staging"
        stage.mkdir()
        names = build.artifact_names(True)
        for name in names:
            (stage / name).touch()
        existing = self.folder / names[1]
        with patch.object(build, "OUT", self.folder), \
                patch.object(build, "check_destinations", side_effect=lambda _: existing.write_bytes(b"keep")):
            with self.assertRaisesRegex(RuntimeError, "collision"):
                build.install_outputs(stage, names)
        self.assertEqual(existing.read_bytes(), b"keep")
        self.assertFalse((self.folder / names[0]).exists())
        self.assertFalse((self.folder / names[-1]).exists())


@unittest.skipUnless(os.name == "nt", "Windows PowerShell guard")
class VaultGuardTests(unittest.TestCase):
    def setUp(self):
        vault = TemporaryDirectory()
        self.addCleanup(vault.cleanup)
        self.vault = Path(vault.name)

    def check_guard(self, folder, *flags, expected):
        env = {k: v for k, v in os.environ.items() if not k.startswith((verify.SECRET_PREFIX, "KIVRIM_"))}
        process = subprocess.run(["powershell.exe", "-NoProfile", "-NonInteractive", "-File",
                                  ROOT / "tools/create_upload_key.ps1", "-Directory", folder, *flags],
                                 env=env, capture_output=True, stdin=subprocess.DEVNULL, timeout=90)
        self.assertIn(expected, process.stdout + process.stderr)
        return process.returncode

    def test_default_preflight_creates_nothing(self):
        self.assertEqual(self.check_guard(self.vault, expected=b"CHECK ONLY"), 0)
        self.assertEqual(list(self.vault.iterdir()), [])

    def test_whatif_creates_nothing(self):
        self.assertEqual(self.check_guard(self.vault, "-Create", "-WhatIf", expected=b"encrypted backups"), 0)
        self.assertEqual(list(self.vault.iterdir()), [])

    def test_permissions_probe_confirms_and_removes_owner_only_empty_file(self):
        self.assertEqual(self.check_guard(self.vault, "-CheckPermissions", expected=b"ACL verified"), 0)
        self.assertEqual(list(self.vault.iterdir()), [])

    def test_prohibit_repository_and_other_git_trees(self):
        (self.vault / ".git").mkdir()
        child = self.vault / "subdirectory"
        child.mkdir()
        for directory in (ROOT, child):
            self.assertNotEqual(self.check_guard(directory, expected=b"Refusing a project"), 0)

    def test_refuse_existing_target(self):
        target = self.vault / (verify.PACKAGE + "-upload")
        target.mkdir()
        existing = target / "untouched"
        existing.write_bytes(b"original")
        self.assertNotEqual(self.check_guard(self.vault, expected=b"already exists"), 0)
        self.assertEqual(existing.read_bytes(), b"original")


if __name__ == "__main__":
    unittest.main()
