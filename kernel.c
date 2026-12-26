typedef unsigned char uint8_t; // create uint8_t alias for unsigned char
typedef unsigned int uint32_t;
typedef uint32_t size_t;

extern char __bss[], __bss_end[], __stack_top[]; // Import mem addresses defined in a linker script as char[]

void *memset(void *buf, char c, size_t n) { // mem block to fill, value and no of bytes to overwrite
    uint8_t *p = (uint8_t *) buf;
    while (n--)
        *p++ = c;
    return buf;
}

void kernel_main(void) {
    memset(__bss, 0, (size_t) __bss_end - (size_t) __bss); // fill bss mem block with zeros. this ensures all unitialised global and static variables are zero

    for (;;); // Infinite loop to never return from kernel_main
}

__attribute__((section(".text.boot"))) // Place boot() at the very start of the kernel binary (0x80200000)
/* 
    Do not generate compiler prologue/epilogue which are hidden asm instructions at the
    start and end of every C function to push/pop registers onto the stack(no stack exists yet)
*/
__attribute__((naked)) 
void boot (void) {
    __asm__ __volatile__(
        "mv sp, %[stack_top]\n" // Set the stack pointer eg  mv sp 0x80220000 puts the address in sp register
        "j kernel_main\n"       // Jump to the kernel main function
        :
        : [stack_top] "r" (__stack_top) // Pass the stack top address as %[stack_top]
    );
}
