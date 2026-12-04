import sys
from pathlib import Path

if len(sys.argv) != 3:
    sys.exit("Usage: python3 sw/bin2hex.py input.bin output.hex")

data = Path(sys.argv[1]).read_bytes()
with Path(sys.argv[2]).open("w", encoding="ascii", newline="\n") as output:
    for i in range(0, len(data), 4):
        word = int.from_bytes(data[i:i + 4], byteorder="little")
        output.write(f"{word:08x}\n")
