# Specify all source files here
ASM_SRCS := a20.S gdt.S nmi.S pm_function_caller.S print.S
C_SRCS := 

# No need to edit the block below
# ===============================
bios_utils_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
bios_utils_BINARY_DIR := $(BUILD_DIR)/$(bios_utils_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(bios_utils_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(bios_utils_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

bios_utils_OBJS := $(ALL_OBJS)

bios_utils_LIB := $(bios_utils_BINARY_DIR)/libbios_utils.a

INCLUDE_FLAGS += -I$(bios_utils_DIR)

# Main targets defined here:

bios_utils: $(bios_utils_OBJS)
	$(AR) rcs $(bios_utils_LIB) $^

-include $(ALL_OBJS:.o=.d)
