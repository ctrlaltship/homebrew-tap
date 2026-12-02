import re
import unittest

from scripts.update_formulae import FORMULAE, refresh_formula


class ReleaseUpdates(unittest.TestCase):
    def setUp(self):
        self.content = (FORMULAE / "graveyard.rb").read_text()
        # Use fixed versions so the tests still exercise an upgrade after releases.
        self.content = re.sub(
            r'https://github\.com/ctrlaltship/graveyard/(?:releases|archive)/[^"]+',
            lambda match: re.sub(r"\d+\.\d+\.\d+", "1.0.0", match[0]),
            self.content,
        )
        self.url = "https://github.com/ctrlaltship/graveyard/releases/download/v1.1.0/graveyard-1.1.0-aarch64-apple-darwin.tar.gz"
        self.release = {
            "tag_name": "v1.1.0", "draft": False, "prerelease": False,
            "assets": [{"browser_download_url": self.url, "digest": "sha256:" + "a" * 64}],
        }

    def test_updates_binary_and_source_together(self):
        def source_checksum(url):
            self.assertEqual(url, "https://github.com/ctrlaltship/graveyard/archive/refs/tags/v1.1.0.tar.gz")
            return "b" * 64

        updated = refresh_formula(self.content, "graveyard", self.release, source_checksum)
        self.assertIn(self.url, updated)
        self.assertIn('sha256 "' + "a" * 64 + '"', updated)
        self.assertIn('sha256 "' + "b" * 64 + '"', updated)
        self.assertNotIn("1.0.0", updated)
        self.assertEqual(refresh_formula(updated, "graveyard", self.release), updated)
        self.release["assets"][0]["digest"] = "sha256:" + "c" * 64
        with self.assertRaisesRegex(ValueError, "checksum changed"):
            refresh_formula(updated, "graveyard", self.release)

    def test_rejects_missing_assets_and_ineligible_releases(self):
        for override in [
            {"assets": []}, {"tag_name": "v0.9.0"}, {"tag_name": "v1.1.0-beta.1"},
            {"draft": True}, {"prerelease": True},
        ]:
            with self.subTest(override=override), self.assertRaises(ValueError):
                refresh_formula(self.content, "graveyard", self.release | override)
