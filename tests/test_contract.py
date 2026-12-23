from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]
WIDGET = ROOT / "overlay/quickshell/ii/modules/ii/bar/ZunoMedia.qml"
ICON = ROOT / "overlay/icons/hicolor/scalable/apps/Logo.png"
PATCH = ROOT / "patches/bar-content.patch"
MEDIA_PATCH = ROOT / "patches/media-hide-track-text.patch"
BAR_PATCH = PATCH


class ZunoWidgetContract(unittest.TestCase):
    def test_selects_only_zuno_mpris_bus(self):
        source = WIDGET.read_text(encoding="utf-8")
        self.assertIn('players[i].dbusName === "org.mpris.MediaPlayer2.zuno"', source)
        self.assertNotIn("MprisController.activePlayer", source)

    def test_hides_when_zuno_is_unavailable(self):
        source = WIDGET.read_text(encoding="utf-8")
        self.assertIn("visible: allowedByBar && zunoPlayer !== null", source)

    def test_hides_zuno_track_text(self):
        source = WIDGET.read_text(encoding="utf-8")
        self.assertIn("StyledText {", source)
        self.assertIn("visible: false", source)

    def test_exposes_basic_transport_controls(self):
        source = WIDGET.read_text(encoding="utf-8")
        for action in ("previous()", "togglePlaying()", "next()"):
            with self.subTest(action=action):
                self.assertIn(action, source)

    def test_shows_zuno_icon_and_keeps_widget_compact(self):
        source = WIDGET.read_text(encoding="utf-8")
        self.assertIn('source: "image://icon/zuno"', source)
        self.assertTrue(ICON.is_file(), "the zuno icon must ship with the installer")
        self.assertIn("Layout.maximumWidth: 132", source)
        self.assertIn("-            implicitWidth: root.centerSideModuleWidth", BAR_PATCH.read_text(encoding="utf-8"))

    def test_installer_deploys_and_verifies_the_zuno_icon(self):
        apply_script = (ROOT / "scripts/apply.sh").read_text(encoding="utf-8")
        verify_script = (ROOT / "scripts/verify.sh").read_text(encoding="utf-8")

        self.assertIn('ICON_SOURCE="icons/hicolor/scalable/apps/Logo.png"', (ROOT / "scripts/lib.sh").read_text(encoding="utf-8"))
        self.assertIn('ICON_REL="icons/hicolor/256x256/apps/zuno.png"', (ROOT / "scripts/lib.sh").read_text(encoding="utf-8"))
        self.assertIn('install -D -m 0644 "$icon_source" "$icon_target"', apply_script)
        self.assertIn('cmp -s "$icon_source" "$icon_target"', verify_script)

    def test_patch_keeps_generic_widget_and_adds_zuno_widget(self):
        patch = PATCH.read_text(encoding="utf-8")
        self.assertIn("+            ZunoMedia {", patch)
        self.assertNotIn("-            Media {", patch)
        self.assertIn("             Media {", patch)

    def test_media_patch_only_hides_text(self):
        patch = MEDIA_PATCH.read_text(encoding="utf-8")
        self.assertIn("-            visible: Config.options.bar.verbose", patch)
        self.assertIn("+            visible: false", patch)
        self.assertNotIn("togglePlaying", patch)


if __name__ == "__main__":
    unittest.main()
