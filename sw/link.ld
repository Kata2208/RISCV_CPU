ENTRY(_start)

SECTIONS
{
    .text 0x00000000 :
    {
        *(.text.start)
        *(.text*)
    }

    .data 0x10000000 :
    {
        *(.data*)
        *(.sdata*)
    }

    .bss :
    {
        *(.bss*)
        *(.sbss*)
        *(COMMON)
    }

    _stack_top = 0x100000F0;
}
