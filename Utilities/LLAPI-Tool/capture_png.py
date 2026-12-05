#!/usr/bin/env python3
"""Losslessly encode the testbench P6 raster as PNG using only the stdlib."""
from pathlib import Path
import struct
import sys
import zlib


def convert(source: Path, destination: Path) -> None:
    with source.open("rb") as stream:
        if stream.readline().strip() != b"P6":
            raise ValueError("Expected the testbench's binary P6 raster")
        width, height = map(int, stream.readline().split())
        if stream.readline().strip() != b"255":
            raise ValueError("Expected eight-bit channels")
        pixels = stream.read()
    if len(pixels) != width * height * 3:
        raise ValueError("Incomplete raster capture")

    def chunk(kind: bytes, data: bytes) -> bytes:
        return (struct.pack(">I", len(data)) + kind + data
                + struct.pack(">I", zlib.crc32(kind + data)))

    rows = b"".join(b"\0" + pixels[y*width*3:(y+1)*width*3] for y in range(height))
    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
    png += chunk(b"tEXt", b"Description\0Simulated LLAPI Test fixture; not a hardware capture")
    png += chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b"")
    destination.write_bytes(png)


if __name__ == "__main__":
    convert(Path(sys.argv[1]), Path(sys.argv[2]))
