# Specify all source files here
ASM_SRCS := 
C_SRCS := bootloader.c

ifeq ($(FIRMWARE),bios)
C_SRCS += bios/system.c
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

bootloader: $(bootloader_OBJS) \
			interrupts \
			bios_interface \
			disk_driver \
			console_driver
	$(AR) rcs $(bootloader_LIB) $(bootloader_OBJS)

-include $(ALL_OBJS:.o=.d)
