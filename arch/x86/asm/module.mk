# Specify all source files here
ASM_SRCS := 
C_SRCS := 
HEADERS := asm.h

# No need to edit the block below
# ===============================
asm_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
asm_BINARY_DIR := $(BUILD_DIR)/$(asm_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(asm_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(asm_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

bootloader_OBJS := $(ALL_OBJS)

INCLUDE_FLAGS += -I$(asm_DIR)

# Main targets defined here:

asm: $(asm_DIR)/$(HEADERS)

-include $(ALL_OBJS:.o=.d)
