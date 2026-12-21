# Specify all source files here
ASM_SRCS := second_stage.S
C_SRCS :=

# No need to edit the block below
# ===============================
stage2_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
stage2_BINARY_DIR := $(BUILD_DIR)/$(stage2_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(stage2_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(stage2_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

stage2_OBJS := $(ALL_OBJS)


# Main targets defined here:

# Main BIOS entrypoint of the second stage bootloader
entrypoint: second_stage cd_mbr
	@echo "Second stage built and waiting to make the final ISO image"


second_stage: $(stage2_OBJS) \
				$(stage2_DIR)/second_stage.ld \
				bios_interface \
				bios_utils \
				interrupts \
				bootloader \
				asm \
				vga_driver \
				disk_driver

	$(CC) $(stage2_OBJS) $(LDFLAGS) -T$(stage2_DIR)/second_stage.ld -o $(stage2_BINARY_DIR)/SecondStageBootloader.elf \
			-Wl,--start-group \
			$(bios_interface_LIB) \
			$(bios_utils_LIB) \
			$(interrupts_LIB) \
			$(bootloader_LIB) \
			$(vga_driver_LIB) \
			$(disk_driver_LIB) \
			-Wl,--end-group

	$(OBJCOPY) -O binary $(stage2_BINARY_DIR)/SecondStageBootloader.elf $(stage2_BINARY_DIR)/second_stage.bin

-include $(ALL_OBJS:.o=.d)
