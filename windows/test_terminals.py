import json
import tempfile
import unittest
from pathlib import Path

from terminals import HERE, restore


class TerminalTest(unittest.TestCase):
    def test_merge(self):
        with tempfile.TemporaryDirectory() as root:
            base = Path(root)
            rex = base / "Superlogical/Rex/config.ini"
            wt = base / "Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json"
            rex.parent.mkdir(parents=True)
            wt.parent.mkdir(parents=True)
            rex.write_text("theme = light\n[server]\ntheme = custom\n")
            other = {"name": "Other", "font": {"size": 12}}
            shell = {"name": "Windows PowerShell", "font": {"weight": "bold", "features": {}}}
            wt.write_text(json.dumps({"profiles": {"list": [shell, other]}, "actions": []}))
            before = {p: p.read_bytes() for p in (rex, wt)}
            restore(base)
            self.assertEqual(sum(p.is_file() for p in base.rglob("*")), 2)
            for path, original in before.items():
                self.assertEqual(path.read_bytes(), original)
            restore(base, True)
            restore(base, True)
            for path, original in before.items():
                backups = list(path.parent.glob(path.name + ".bak-*"))
                self.assertEqual(len(backups), 1)
                self.assertEqual(backups[0].read_bytes(), original)
            self.assertIn("[server]\ntheme = custom\n[]", rex.read_text())
            self.assertIn("font_family = Droid Sans Mono", rex.read_text())
            data = json.loads(wt.read_text())
            self.assertEqual(data["actions"], [])
            self.assertEqual(data["profiles"]["list"][1], other)
            self.assertEqual(data["profiles"]["list"][0]["font"], {"features": {}})
            self.assertEqual(data["profiles"]["defaults"]["font"]["face"], "Droid Sans Mono")
            theme = HERE.parent / "macos/home/.config/ghostty/themes/Xcode-Dark"
            colors = [s.split("=")[-1] for s in theme.read_text().splitlines() if s.startswith("palette =")]
            self.assertIn(", ".join(colors), (rex.parent / "palettes/xcode_personal.ini").read_text())
            self.assertEqual(list(data["schemes"][0].values())[-16:], colors)


if __name__ == "__main__":
    unittest.main()
