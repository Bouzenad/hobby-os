/* Declare constants for multiboot header */
.set ALIGN,    1<<0
.set MEMINFO,  1<<1
.set FLAGS,    ALIGN | MEMINFO
.set MAGIC,    0x1BADB002
.set CHECKSUM, -(MAGIC + FLAGS)

/* Header read by multiboot */
.section multiboot
.align 4
.long MAGIC
.long FLAGS
.long CHECKSUM

/* Allocating some space for the stack. Compiler assumes it's 16-byte aligned */
.section .bss
.align 16
stack_bottom:
.skip 16384 # 16 KiB
stack_top:

/* Kernel entry point */
.section .text
.global _start
.type _start, @function
_start:
	/*
		In 32-bit protected mode
		no interrupts, no paging.
		Full control of the CPU.
		No restrictions, safeguards, no debugging.
		Wild west!
	*/
	mov $stack_top, %esp # initialize stack pointer
	
	call kernel_main

	/*
		Put in infinite loop via:
		- Disable interrupts
		- wait for next interrupt with halt instruction
		- Jump to hlt if it ever wakes up due to a non-maskable interrupt or some shit
	*/
	cli # clear interrupt enable in eflags
	hlt
	1:
	jmp 1b

.size _start, . - _start
	
