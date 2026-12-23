# Specify all source files here
ASM_SRCS := 
C_SRCS := bootloader.c

bootloader_DEPS := console_driver disk_driver

ifeq ($(FIRMWARE),bios)
C_SRCS += bios/system.c
bootloader_DEPS += interrupts bios_interface
else
C_SRCS += uefi/system.c
endif

# No need to edit the block below
# ===============================
bootloader_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
bootloader_BINARY_DIR := $(BUILD_DIR)/$(bootloader_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(bootloader_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(bootloader_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

bootloader_OBJS := $(ALL_OBJS)

INCLUDE_FLAGS += -I$(bootloader_DIR)

bootloader_LIB := $(bootloader_BINARY_DIR)/libbootloader.a

# Main targets defined here:

bootloader: $(bootloader_OBJS) $(bootloader_DEPS)
	$(AR) rcs $(bootloader_LIB) $(bootloader_OBJS)

-include $(ALL_OBJS:.o=.d)
