"""Read-only check of one local mod folder against a trusted project ZIP."""

import argparse
import stat
import sys
from pathlib import Path, PurePosixPath
from zipfile import BadZipFile, ZipFile

DIST = Path(__file__).resolve().parents[1] / "dist"


def verify(mods, edition, archive):
    folder = "dont_starve_guide_" + edition
    root = mods / folder
    if not mods.is_dir():
        raise ValueError("找不到 mods 目录 / Missing mods directory")
    if root.is_symlink():
        raise ValueError("请直接检查实际目录 / Mod folder is a symbolic link")
    if not (root / "modinfo.lua").is_file():
        if (root / folder / "modinfo.lua").is_file():
            raise ValueError("多套了一层目录 / Nested mod folder: " + str(root / folder))
        other = "dst" if edition == "ds" else "ds"
        if (mods / ("dont_starve_guide_" + other) / "modinfo.lua").is_file():
            raise ValueError("游戏版本不匹配 / Wrong edition: " + other)
        raise ValueError("找不到入口 / Missing " + str(root / "modinfo.lua"))

    errors, names = [], set()
    with ZipFile(archive) as z:
        for entry in z.infolist():
            parts = entry.filename.split("/")
            if (len(parts) < 2 or parts[0] != folder or any(
                    p in ("", ".", "..") or "\\" in p or ":" in p for p in parts)
                    or stat.S_ISLNK(entry.external_attr >> 16)):
                raise ValueError("请使用对应版本的原始 ZIP / Unexpected archive path or edition")
            relative = PurePosixPath(*parts[1:])
            if relative in names:
                raise ValueError("ZIP 有重复文件 / Duplicate entry")
            names.add(relative)
            target = root.joinpath(*parts[1:])
            if any(root.joinpath(*parts[1:i]).is_symlink() for i in range(2, len(parts) + 1)):
                errors.append("跳过符号链接 / Link: " + str(relative))
            elif not target.is_file():
                errors.append("缺少文件 / Missing: " + str(relative))
            elif target.stat().st_size != entry.file_size or target.read_bytes() != z.read(entry):
                errors.append("内容不同 / Changed: " + str(relative))
    required = {"modinfo.lua", "modmain.lua", "modicon.tex", "modicon.xml", "scripts/smallling_guide/guide.lua"}
    if not required.issubset({str(name) for name in names}):
        raise ValueError("参考 ZIP 不完整 / Incomplete reference ZIP")
    for path in sorted(root.rglob("*.lua")):
        name = PurePosixPath(path.relative_to(root).as_posix())
        if name not in names:
            errors.append("额外脚本 / Extra script: " + str(name))
    if errors:
        raise ValueError("\n".join(errors))
    return len(names)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("edition", choices=["ds", "dst"])
    parser.add_argument("mods", type=Path, help="Path to the game's mods directory")
    parser.add_argument("--archive", type=Path, help="Trusted ZIP. Defaults to dist/ in the project.")
    options = parser.parse_args()
    source = options.archive or DIST / ("dont-starve-guide-" + options.edition + ".zip")
    try:
        count = verify(options.mods, options.edition, source)
    except (OSError, BadZipFile, ValueError, RuntimeError) as exc:
        print(str(exc), file=sys.stderr)
        return 1
    print(f"{options.edition.upper()} · {count} 个文件一致 / Files match the archive")
    return 0


if __name__ == "__main__":
    sys.exit(main())
