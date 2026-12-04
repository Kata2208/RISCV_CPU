#!/bin/sh
set -e

tests="add addi and andi auipc beq bge bgeu blt bltu bne jal jalr
lb lbu lh lhu lui lw or ori sb sh simple sll slli slt slti sltiu sltu
sra srai srl srli sub sw xor xori"

mkdir -p build/rv32ui tb/hex/rv32ui

verilator --binary --top-module tb_riscv_tests -Irtl rtl/*.sv tb/tb_riscv_tests.sv

build_test() {
    riscv64-unknown-elf-gcc -march=rv32i -mabi=ilp32 -nostdlib -ffreestanding \
        -Wl,--no-relax -I sw/rv32ui -I "$HOME/riscv-tests/isa/macros/scalar" \
        -T sw/rv32ui/link.ld "$HOME/riscv-tests/isa/rv32ui/$1.S" \
        -o "build/rv32ui/$1.elf" || return 1
    riscv64-unknown-elf-objcopy -O binary -j .text.init -j .text \
        "build/rv32ui/$1.elf" "build/rv32ui/$1.bin" || return 1
    riscv64-unknown-elf-objcopy -O binary -j .data \
        "build/rv32ui/$1.elf" "build/rv32ui/$1.data.bin" || return 1

    if [ "$(wc -c < "build/rv32ui/$1.bin")" -gt 8192 ] ||
       [ "$(wc -c < "build/rv32ui/$1.data.bin")" -gt 256 ]; then
        echo "Test $1 past niet in het geheugen"
        return 1
    fi

    python3 sw/bin2hex.py "build/rv32ui/$1.bin" "tb/hex/rv32ui/$1.imem.hex" || return 1
    if [ -s "build/rv32ui/$1.data.bin" ]; then
        python3 sw/bin2hex.py "build/rv32ui/$1.data.bin" "tb/hex/rv32ui/$1.dmem.hex" || return 1
    else
        printf '00000000\n' > "tb/hex/rv32ui/$1.dmem.hex" || return 1
    fi
}

for test in $tests; do
    echo "Build $test"
    if build_test "$test" > "build/rv32ui/$test.build.log" 2>&1; then
        echo READY > "build/rv32ui/$test.status"
    else
        cat "build/rv32ui/$test.build.log"
        echo FAIL > "build/rv32ui/$test.status"
    fi
done

for test in $tests; do
    if [ "$(cat "build/rv32ui/$test.status")" = READY ]; then
        if ./obj_dir/Vtb_riscv_tests "+NAME=$test" \
            "+IMEM=tb/hex/rv32ui/$test.imem.hex" \
            "+DMEM=tb/hex/rv32ui/$test.dmem.hex" > "build/rv32ui/$test.log" 2>&1; then
            cat "build/rv32ui/$test.log"
            if grep -Fxq "[PASS] $test" "build/rv32ui/$test.log"; then
                echo PASS > "build/rv32ui/$test.status"
            else
                echo FAIL > "build/rv32ui/$test.status"
            fi
        else
            cat "build/rv32ui/$test.log"
            echo FAIL > "build/rv32ui/$test.status"
        fi
    fi
done

passed=0
total=0
printf '\n%-8s %s\n' "TEST" "RESULT"
for test in $tests; do
    result=$(cat "build/rv32ui/$test.status")
    printf '%-8s %s\n' "$test" "$result"
    total=$((total + 1))
    if [ "$result" = PASS ]; then passed=$((passed + 1)); fi
done
printf 'Geslaagd: %d / %d\n' "$passed" "$total"
[ "$passed" -eq "$total" ]
