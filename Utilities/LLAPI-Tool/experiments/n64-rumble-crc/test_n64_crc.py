#!/usr/bin/env python3
"""Offline vectors from polynomial long division, independent of the SV LFSR."""
import pathlib
import random
import subprocess
import tempfile

def remainder(value, width, polynomial):
    degree = polynomial.bit_length() - 1
    for bit in range(width - 1, degree - 1, -1):
        if value & (1 << bit):
            value ^= polynomial << (bit - degree)
    return value

def data_crc(block):
    assert len(block) == 32
    return remainder(int.from_bytes(block, "big") << 8, 264, 0x185)

def main():
    here = pathlib.Path(__file__).resolve().parent
    rng = random.Random(0xC01B)
    assert remainder(0x8000, 16, 0x35) == 1
    assert remainder(0xC000, 16, 0x35) == 0x1B
    assert data_crc(bytes(32)) == 0
    assert data_crc(bytes(31) + b"\x01") == 0x85
    with tempfile.TemporaryDirectory() as work:
        d = pathlib.Path(work)
        addresses = []
        for n in range(2048):
            addr = n << 5
            addresses += [f"{addr:04x}{addr | remainder(addr,16,0x35):04x}",
                          f"{addr | rng.randrange(1,32):04x}0000"]
        blocks = [bytes([b])*32 for b in range(256)]
        blocks += [(1 << bit).to_bytes(32, "big") for bit in range(256)]
        blocks += [bytes(rng.randrange(256) for _ in range(32)) for _ in range(1024)]
        (d/"addresses.hex").write_text("\n".join(addresses)+"\n")
        (d/"blocks.hex").write_text("\n".join(b.hex()+f"{data_crc(b):02x}" for b in blocks)+"\n")
        subprocess.run(["iverilog","-g2012","-s","n64_crc_tb","-o",str(d/"test"),
                        str(here/"n64_crc.sv"),str(here/"n64_crc_tb.sv")],check=True)
        subprocess.run(["vvp","-N",str(d/"test")],cwd=d,check=True)
if __name__ == "__main__":
    main()
