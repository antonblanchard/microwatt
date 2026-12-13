/*
 * UART bridge for the PYNQ-Z2.
 *
 * Microwatt's UART0 is connected to UART1 of the Zynq processing system (PS).
 * UART0 of the PS goes to the USB serial port on the board. This copies
 * characters between the two, in both directions.
 *
 * ps7_init must have set the UART reference clock to 100 MHz.
 */
#include <stdint.h>

#define UART0_BASE	0xE0000000u
#define UART1_BASE	0xE0001000u

#define UART_CR		0x00
#define UART_MR		0x04
#define UART_BAUDGEN	0x18
#define UART_RXTOUT	0x1C
#define UART_SR		0x2C
#define UART_FIFO	0x30
#define UART_BAUDDIV	0x34

#define CR_RXRST	0x01
#define CR_TXRST	0x02
#define CR_RXEN		0x04
#define CR_TXEN		0x10

#define SR_RXEMPTY	0x02
#define SR_TXFULL	0x10

static inline uint32_t rd(uint32_t base, uint32_t off)
{
	return *(volatile uint32_t *)(base + off);
}

static inline void wr(uint32_t base, uint32_t off, uint32_t val)
{
	*(volatile uint32_t *)(base + off) = val;
}

static void uart_init(uint32_t base)
{
	wr(base, UART_CR, CR_RXRST | CR_TXRST);
	while (rd(base, UART_CR) & (CR_RXRST | CR_TXRST))
		;
	wr(base, UART_MR, 0x20);		/* 8N1, normal mode, uart_ref_clk */
	wr(base, UART_BAUDGEN, 124);		/* 100 MHz / (124 * (6 + 1)) = 115207 */
	wr(base, UART_BAUDDIV, 6);
	wr(base, UART_RXTOUT, 0);
	wr(base, UART_CR, CR_RXEN | CR_TXEN);
}

static inline int rx_ready(uint32_t base)
{
	return !(rd(base, UART_SR) & SR_RXEMPTY);
}

static inline int tx_ready(uint32_t base)
{
	return !(rd(base, UART_SR) & SR_TXFULL);
}

static void puts0(const char *s)
{
	while (*s) {
		while (!tx_ready(UART0_BASE))
			;
		wr(UART0_BASE, UART_FIFO, (uint8_t)*s++);
	}
}

int main(void)
{
	uart_init(UART0_BASE);
	uart_init(UART1_BASE);

	puts0("[bridge up]\r\n");

	for (;;) {
		/*
		 * The line from Microwatt is low until the bitstream is loaded.
		 * The UART sees that as a break and receives NULs. The console
		 * never sends NUL, so drop them.
		 */
		if (rx_ready(UART1_BASE) && tx_ready(UART0_BASE)) {
			uint32_t c = rd(UART1_BASE, UART_FIFO) & 0xff;
			if (c)
				wr(UART0_BASE, UART_FIFO, c);
		}
		if (rx_ready(UART0_BASE) && tx_ready(UART1_BASE))
			wr(UART1_BASE, UART_FIFO, rd(UART0_BASE, UART_FIFO) & 0xff);
	}
}
