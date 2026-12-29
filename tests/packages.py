"""Validate the actual installable ZIPs. Each edition runs in a fresh Lua VM."""

import struct
import subprocess
import sys
import tempfile
from pathlib import Path
from xml.etree import ElementTree
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
SRC = ROOT / "src"


def payload(edition, name):
    """Independently verify the source of each byte in a release artifact."""
    if name == "modinfo.lua":
        return (SRC / edition / name).read_bytes() + b"\n" + (SRC / "shared" / name).read_bytes()
    if name == "modmain.lua":
        return (SRC / edition / name).read_bytes()
    return (SRC / "shared" / name).read_bytes()


def check_install(folder, edition, staging):
    mods = staging / "测试游戏 1" / "mods"
    mods.mkdir(parents=True)
    target = mods / folder
    (staging / folder).rename(target)
    count = 0

    def run(want, game=edition, source=None):
        nonlocal count
        cmd = [sys.executable, str(ROOT / "tools/check_install.py"), game, str(mods)]
        if source is not None:
            cmd.extend(["--archive", str(source)])
        before = {p: p.read_bytes() for p in target.rglob("*") if p.is_file()}
        result = subprocess.run(cmd, capture_output=True, encoding="utf-8")
        assert result.returncode == (0 if not want else 1), result.stderr
        assert want in result.stderr and (want or "Files match" in result.stdout), result.stderr
        assert before == {p: p.read_bytes() for p in target.rglob("*") if p.is_file()}
        count += 1

    other = "ds" if edition == "dst" else "dst"
    run("")
    run("Wrong edition", other)
    run("Unexpected archive", source=DIST / f"dont-starve-guide-{other}.zip")
    icon = target / "modicon.tex"
    data = icon.read_bytes()
    icon.write_bytes(bytes([data[0] ^ 1]) + data[1:])
    run("Changed: modicon.tex")
    icon.write_bytes(data)
    old = target / "scripts" / "old.lua"
    old.write_text("-- obsolete", encoding="utf-8")
    run("Extra script: scripts/old.lua")
    old.rename(staging / "old.lua")
    script = target / "scripts" / "smallling_guide" / "guide.lua"
    script.rename(staging / "missing.lua")
    run("Missing: scripts/smallling_guide/guide.lua")
    (staging / "missing.lua").rename(script)
    name = target / "modinfo.lua"
    nested = target / folder / "modinfo.lua"
    nested.parent.mkdir()
    name.rename(nested)
    run("Nested mod folder")
    nested.rename(name)
    run("")
    print(f"{edition.upper()} install: {count} read-only folder checks passed", flush=True)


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
        "scripts/smallling_guide/blueprints.lua",
        "scripts/smallling_guide/production.lua",
        "scripts/smallling_guide/journey.lua",
        "scripts/smallling_guide/catalog.lua",
        "scripts/smallling_guide/reference.lua",
        "scripts/smallling_guide/goal.lua",
        "scripts/smallling_guide/navigator.lua",
        "scripts/smallling_guide/searchbox.lua",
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
                entry = archive.getinfo(name)
                assert entry.date_time == (1980, 1, 1, 0, 0, 0) and entry.external_attr >> 16 == 0o100644
                assert archive.read(name) == payload(edition, name.split("/", 1)[1]), name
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
        check_install(folder, edition, Path(staging))


if __name__ == "__main__":
    for target in ("ds", "dst"):
        check(target)
