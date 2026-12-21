# Specify all source files here
ASM_SRCS := boot.S
C_SRCS :=

# No need to edit the block below
# ===============================
boot_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
boot_BINARY_DIR := $(BUILD_DIR)/$(boot_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(boot_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(boot_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

boot_OBJS := $(ALL_OBJS)


# Main targets defined here:

# CD MBR bootsector target
cd_mbr: $(boot_OBJS) $(boot_DIR)/boot.ld
	$(CC) $(boot_OBJS) $(LDFLAGS) -T$(boot_DIR)/boot.ld -o $(boot_BINARY_DIR)/CD_Bootloader.elf
	$(OBJCOPY) -O binary $(boot_BINARY_DIR)/CD_Bootloader.elf $(boot_BINARY_DIR)/boot.bin

-include $(ALL_OBJS:.o=.d)