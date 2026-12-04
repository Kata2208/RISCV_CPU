#!/bin/sh
set -e

riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 -O1 -nostdlib -ffreestanding \
    -T sw/link.ld sw/crt0.S sw/sum.c -o sw/sum.elf
riscv64-unknown-elf-objcopy -O binary -j .text sw/sum.elf sw/sum.bin
python3 sw/bin2hex.py sw/sum.bin tb/hex/sum.hex
riscv64-unknown-elf-objdump -d sw/sum.elf > sw/sum.dump
