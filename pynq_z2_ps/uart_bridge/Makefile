# UART bridge for the PYNQ-Z2. Bare metal, runs from on-chip memory on
# Cortex-A9 core 0. Needs an arm-none-eabi toolchain; set CROSS if it is
# not in the path.

CROSS ?= arm-none-eabi-
CC = $(CROSS)gcc

CFLAGS = -mcpu=cortex-a9 -marm -mfloat-abi=soft -Os -g -Wall -Wextra \
	 -ffreestanding -fno-builtin
LDFLAGS = -nostdlib -nostartfiles -T link.ld -Wl,--gc-sections \
	  -Wl,--build-id=none -Wl,-Map,bridge.map

all: bridge.elf

bridge.elf: start.o bridge.o link.ld
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ start.o bridge.o -lgcc

%.o: %.S
	$(CC) $(CFLAGS) -c -o $@ $<

%.o: %.c
	$(CC) $(CFLAGS) -c -o $@ $<

clean:
	rm -f *.o bridge.elf bridge.map

.PHONY: all clean
