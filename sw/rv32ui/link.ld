ENTRY(_start)

SECTIONS
{
    .text.init 0x00000000 :
    {
        *(.text.init)
    }

    .text :
    {
        *(.text*)
    }

    .data 0x10000000 :
    {
        *(.data*)
        *(.sdata*)
    }
}
