# Specify all source files here
ASM_SRCS := bios_interface.S
C_SRCS := registers.c

# No need to edit the block below
# ===============================
bios_interface_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
bios_interface_BINARY_DIR := $(BUILD_DIR)/$(bios_interface_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(bios_interface_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(bios_interface_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

bios_interface_OBJS := $(ALL_OBJS)

bios_interface_LIB := $(bios_interface_BINARY_DIR)/libbios_interface.a

INCLUDE_FLAGS += -I$(bios_interface_DIR)

# Main targets defined here:

bios_interface: $(bios_interface_OBJS)
	$(AR) rcs $(bios_interface_LIB) $^

-include $(ALL_OBJS:.o=.d)
