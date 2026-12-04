#ifndef RISCV_TEST_H
#define RISCV_TEST_H

#define RVTEST_RV32U
#define RVTEST_CODE_BEGIN \
    .section .text.init; \
    .globl _start; \
_start:
#define RVTEST_CODE_END

#define RVTEST_DATA_BEGIN \
    .data; \
    .align 4
#define RVTEST_DATA_END

#define TESTNUM gp

#define RVTEST_PASS \
    lui t0, 0x10001; \
    addi t0, t0, -16; \
    li t1, 1; \
    sw t1, 0(t0); \
1:  j 1b

#define RVTEST_FAIL \
    lui t0, 0x10001; \
    addi t0, t0, -12; \
    sw gp, 0(t0); \
1:  j 1b

#endif
