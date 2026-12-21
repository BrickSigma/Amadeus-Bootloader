# UEFI 64-bit config makefile
#
# This is used to setup the compiler and toolchain for building
# the 64-bit UEFI application of the bootloader

FIRMWARE := uefi

CROSS_COMPILER := x86_64-w64-mingw32-
CC := $(CROSS_COMPILER)gcc
AR := $(CROSS_COMPILER)ar
LD := $(CROSS_COMPILER)ld
OBJCOPY := $(CROSS_COMPILER)objcopy

ARCH := x86

INCLUDE_FLAGS := 
CFLAGS := -std=gnu99 -ffreestanding -nostdlib \
			-Wall -Wextra -mgeneral-regs-only \
			-fno-stack-protector -fno-stack-check -fshort-wchar \
			-maccumulate-outgoing-args -mno-red-zone

LDFLAGS := -nostdlib

PREFIX ?= build
BUILD_DIR := $(PREFIX)/uefi64