/*
 * Cortex-A9 startup code for the UART bridge. Runs from address 0, which is
 * on-chip memory after ps7_init. Any core other than core 0 is parked.
 */
	.syntax unified
	.arm
	.section .text.start, "ax"
	.global _start
_start:
	/* Supervisor mode, IRQ/FIQ masked */
	cpsid	if, #0x13

	/* Park secondary cores */
	mrc	p15, 0, r0, c0, c0, 5		/* MPIDR */
	ands	r0, r0, #3
1:	wfene
	bne	1b

	ldr	sp, =__stack_top

	/* Clear .bss */
	ldr	r0, =__bss_start
	ldr	r1, =__bss_end
	mov	r2, #0
2:	cmp	r0, r1
	strlo	r2, [r0], #4
	blo	2b

	bl	main
3:	wfi
	b	3b
