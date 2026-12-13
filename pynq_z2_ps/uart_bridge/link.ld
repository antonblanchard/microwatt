/* Everything goes in the low 192 KiB of on-chip memory at address 0. */
OUTPUT_FORMAT("elf32-littlearm")
OUTPUT_ARCH(arm)
ENTRY(_start)

MEMORY
{
	ocm (rwx) : ORIGIN = 0x00000000, LENGTH = 0x30000
}

SECTIONS
{
	.text : {
		KEEP(*(.text.start))
		*(.text .text.*)
		*(.rodata .rodata.*)
	} > ocm

	.data : { *(.data .data.*) } > ocm

	.bss (NOLOAD) : {
		. = ALIGN(4);
		__bss_start = .;
		*(.bss .bss.* COMMON)
		. = ALIGN(4);
		__bss_end = .;
	} > ocm

	. = ALIGN(8);
	. = . + 0x1000;		/* 4 KiB stack */
	__stack_top = .;

	/DISCARD/ : { *(.ARM.exidx*) *(.ARM.attributes) *(.comment) }
}
