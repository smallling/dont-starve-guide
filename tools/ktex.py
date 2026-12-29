"""Wrap an already encoded 128x128 DXT5 DDS payload in a Klei texture container."""

import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "src" / "shared" / "modicon.tex"


def wrap(dds):
    if len(dds) < 128 or dds[:4] != b"DDS " or dds[84:88] != b"DXT5":
        raise ValueError("Expected a DXT5 DDS texture")
    width, height = struct.unpack_from("<II", dds, 12)
    levels = struct.unpack_from("<I", dds, 28)[0]
    if (width, height, levels) != (128, 128, 8):
        raise ValueError("Expected 128x128 plus seven mipmaps")
    # Standard KTEX fields: default platform, DXT5, 2D, mip count, flags and padding.
    header = struct.pack("<4sI", b"KTEX", (2 << 4) | (1 << 9) | (levels << 13) | 0xFFFC0000)
    sizes = []
    total = 0
    for level in range(levels):
        side = width >> level
        blocks = (side + 3) // 4
        pitch = 16 * blocks
        sizes.append(struct.pack("<HHHI", side, side, pitch, pitch * blocks))
        total += pitch * blocks
    if len(dds) != total + 128:
        raise ValueError("Invalid DDS payload length")
    return header + b"".join(sizes) + dds[128:]


if __name__ == "__main__":
    DEST.write_bytes(wrap(sys.stdin.buffer.read()))
