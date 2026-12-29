"""Produce self-contained DS and DST mods using only the Python standard library."""

from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "src"
DIST = ROOT / "dist"
SHARED = SRC / "shared"


def build(edition):
    base = SRC / edition
    folder = f"dont_starve_guide_{edition}"
    output = DIST / f"dont-starve-guide-{edition}.zip"
    metadata = (base / "modinfo.lua").read_bytes() + b"\n" + (SHARED / "modinfo.lua").read_bytes()
    files = {
        "modinfo.lua": metadata,
        "modmain.lua": (base / "modmain.lua").read_bytes(),
        "modicon.xml": (SHARED / "modicon.xml").read_bytes(),
        "modicon.tex": (SHARED / "modicon.tex").read_bytes(),
    }
    for path in sorted((SHARED / "scripts").rglob("*.lua")):
        if path.is_symlink() or SHARED.resolve() not in path.resolve().parents:
            raise ValueError(f"Unexpected script path: {path}")
        files[path.relative_to(SHARED).as_posix()] = path.read_bytes()

    # ZipInfo uses a fixed timestamp. Do not package Git, tests or machine-local files.
    with ZipFile(output, "w") as archive:
        for filename, data in files.items():
            entry = ZipInfo(f"{folder}/{filename}")
            entry.create_system = 3
            entry.external_attr = 0o100644 << 16
            archive.writestr(entry, data, compress_type=ZIP_DEFLATED)
    print(output.relative_to(ROOT))


if __name__ == "__main__":
    DIST.mkdir(exist_ok=True)
    for target in ("ds", "dst"):
        build(target)
