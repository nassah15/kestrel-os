
/* linker sript stitches back program into 1 runnable program */

ENTRY(boot) /* first instruction CPU should execute when kernel program starts ie boot.o */

SECTIONS {
    . = 0x80200000; /* Start placing the kernel at 0x80200000 and move pointer forward(skips the first 2MB of RAM reserved for OpenSBI) */

    .text :{ /* Machine code section */
        KEEP(*(.text.boot));  /* Put boot machine code first */
        *(.text .text.*); /* Put all other compiled functions right after it */
    }

    .rodata : ALIGN(4) {
        *(.rodata .rodata.*); /* Collect all read-only data (strings, constants) from all file into this section, eg "Hello\n" aligned to 4 bytes */
    }

    .data : ALIGN(4) {
        *(.data .data.*); /* Collect all initialised read-write global/static variables, eg int counter = 10 */
    }

    .bss : ALIGN(4) {
        __bss = .; /* This section contains read/write data with an initial value of zero eg int count = 0 */
        *(.bss .bss.* .sbss .sbss.*); /* Collect the data here from all files */
        __bss_end = .; /* Bookmark the end address of .bss  for new cursor position */
    }

    . = ALIGN(4); /* Nudges the memory cursor forward to a clean 4-byte boundary after .bss ends. */
    . += 128 * 1024; /* push cursor forward by 128KB which becomes kernel's stack memory */ 
    __stack_top = .; /* save cursor here */
}

