SECTIONS {
    . = 0x0;

    .text : {
        *(.text*)
        *(.rodata*)
    }

    /DISCARD/ : {
        *(.comment*)
        *(.note*)
        *(.eh_frame*)
        *(.bss*)
        *(.data*)
    }
}

