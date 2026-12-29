"""Validate the actual installable ZIPs. Each edition runs in a fresh Lua VM."""

import struct
import subprocess
import tempfile
from pathlib import Path
from xml.etree import ElementTree
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"


def check_icon(xml, tex):
    atlas = ElementTree.fromstring(xml)
    assert atlas.tag == "Atlas" and atlas.find("Texture").get("filename") == "modicon.tex"
    region = atlas.find("Elements/Element")
    assert region.get("name") == "modicon.tex"
    assert [float(region.get(x)) for x in ("u1", "v1", "u2", "v2")] == [0, 0, 1, 1]
    magic, info = struct.unpack_from("<4sI", tex)
    assert magic == b"KTEX" and (info >> 4) & 31 == 2 and (info >> 9) & 15 == 1
    levels = (info >> 13) & 31
    assert levels == 8 and info & 15 in (0, 12)
    offset = 8 + levels * 10
    for i, side in enumerate((128, 64, 32, 16, 8, 4, 2, 1)):
        width, height, pitch, size = struct.unpack_from("<HHHI", tex, 8 + i * 10)
        assert width == height == side and pitch == max(16, side * 4)
        assert size == max(16, side * side)
        assert len(tex[offset:offset+size]) == size and any(tex[offset:offset+size])
        offset += size
    assert offset == len(tex)


def check(edition):
    folder = f"dont_starve_guide_{edition}"
    required = {
        "modmain.lua",
        "modinfo.lua",
        "modicon.xml",
        "modicon.tex",
        "scripts/smallling_guide/player.lua",
        "scripts/smallling_guide/guide.lua",
        "scripts/smallling_guide/hud.lua",
        "scripts/smallling_guide/inventory.lua",
        "scripts/smallling_guide/opening.lua",
        "scripts/smallling_guide/checklist.lua",
        "scripts/smallling_guide/compat.lua",
        "scripts/smallling_guide/panel.lua",
        "scripts/smallling_guide/planner.lua",
        "scripts/smallling_guide/nearby.lua",
        "scripts/smallling_guide/craft.lua",
        "scripts/smallling_guide/survival.lua",
        "scripts/smallling_guide/kitchen.lua",
        "scripts/smallling_guide/cookbook.lua",
        "scripts/smallling_guide/field.lua",
        "scripts/smallling_guide/encounters.lua",
    }
    with tempfile.TemporaryDirectory(dir=DIST) as staging:
        with ZipFile(DIST / f"dont-starve-guide-{edition}.zip") as archive:
            expected = sorted(f"{folder}/{name}" for name in required)
            if sorted(archive.namelist()) != expected or archive.testzip() is not None:
                raise ValueError(f"Bad {edition} archive or unexpected files")
            check_icon(archive.read(f"{folder}/modicon.xml"), archive.read(f"{folder}/modicon.tex"))
            for name in expected:
                if not name.endswith(".tex"):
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
