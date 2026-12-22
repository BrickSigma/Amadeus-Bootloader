# BIOS config makefile
#
# This is used to setup the compiler and toolchain for building the BIOS
# version of the bootloader.

FIRMWARE := bios

CROSS_COMPILER := i686-elf-

CC := $(CROSS_COMPILER)gcc
AR := $(CROSS_COMPILER)ar
LD := $(CROSS_COMPILER)ld
OBJCOPY := $(CROSS_COMPILER)objcopy

ARCH := x86

INCLUDE_FLAGS := 
CFLAGS := -std=gnu99 -ffreestanding -nostdlib -Wall -Wextra -mgeneral-regs-only -D__32BIT
LDFLAGS := -nostdlib

PREFIX ?= build
BUILD_DIR := $(PREFIX)/bios