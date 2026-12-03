# MicroBlaze Firmware Build Makefile
CC      ?= mb-gcc
CFLAGS  ?= -O2 -Wall -Wextra -I.
TARGET  ?= build/microblaze_ai.elf
SRC     ?= microblaze_ai.c/microblaze_ai.c.c

.PHONY: all clean

all: $(TARGET)

$(TARGET): $(SRC) axi_regs.h
	mkdir -p build
	$(CC) $(CFLAGS) -x c $(SRC) -o $(TARGET)

clean:
	rm -rf build/
