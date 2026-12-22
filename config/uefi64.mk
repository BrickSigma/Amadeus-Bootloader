# UEFI 64-bit config makefile
#
# This is used to setup the compiler and toolchain for building
# the 64-bit UEFI application of the bootloader

FIRMWARE := uefi

CROSS_COMPILER := x86_64-w64-mingw32-
# Location of the GNU EFI folder
GNU_EFI_DIR ?= $(HOME)/opt/cross/gnu-efi

CC := $(CROSS_COMPILER)gcc
AR := $(CROSS_COMPILER)ar
LD := $(CROSS_COMPILER)ld
OBJCOPY := $(CROSS_COMPILER)objcopy

ARCH := x86_64

INCLUDE_FLAGS := -I$(GNU_EFI_DIR)/inc -I$(GNU_EFI_DIR)/inc/protocol -I$(GNU_EFI_DIR)/inc/x86_64

CFLAGS := -std=gnu99 -ffreestanding -nostdlib \
			-Wall -Wextra -mgeneral-regs-only \
			-fno-stack-protector -fno-stack-check -fshort-wchar \
			-maccumulate-outgoing-args -mno-red-zone \
			-D__64BIT

LDFLAGS := -nostdlib

PREFIX ?= build
BUILD_DIR := $(PREFIX)/uefi64