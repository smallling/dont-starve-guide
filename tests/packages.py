"""Validate the actual installable ZIPs. Each edition runs in a fresh Lua VM."""

import subprocess
import tempfile
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"


def check(edition):
    folder = f"dont_starve_guide_{edition}"
    required = {
        "modmain.lua",
        "modinfo.lua",
        "scripts/smallling_guide/player.lua",
        "scripts/smallling_guide/guide.lua",
        "scripts/smallling_guide/hud.lua",
        "scripts/smallling_guide/inventory.lua",
        "scripts/smallling_guide/opening.lua",
        "scripts/smallling_guide/checklist.lua",
        "scripts/smallling_guide/panel.lua",
        "scripts/smallling_guide/planner.lua",
        "scripts/smallling_guide/nearby.lua",
        "scripts/smallling_guide/craft.lua",
        "scripts/smallling_guide/survival.lua",
        "scripts/smallling_guide/kitchen.lua",
        "scripts/smallling_guide/field.lua",
    }
    with tempfile.TemporaryDirectory(dir=DIST) as staging:
        with ZipFile(DIST / f"dont-starve-guide-{edition}.zip") as archive:
            expected = sorted(f"{folder}/{name}" for name in required)
            if sorted(archive.namelist()) != expected or archive.testzip() is not None:
                raise ValueError(f"Bad {edition} archive or unexpected files")
            for name in expected:
                archive.read(name).decode("utf-8")
            archive.extractall(staging)
        subprocess.run(
            ["lua5.1", str(ROOT / "tests/smoke.lua"), edition],
            cwd=Path(staging) / folder,
            check=True,
        )
        subprocess.run(
            ["lua5.1", str(ROOT / "tests/panel.lua"), edition, str(ROOT / "tests/widgets.lua")],
            cwd=Path(staging) / folder,
            check=True,
        )


if __name__ == "__main__":
    for target in ("ds", "dst"):
        check(target)
