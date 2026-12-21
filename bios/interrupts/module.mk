# Specify all source files here
ASM_SRCS := isr.S
C_SRCS := pic.c interrupts.c

# No need to edit the block below
# ===============================
interrupts_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
interrupts_BINARY_DIR := $(BUILD_DIR)/$(interrupts_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(interrupts_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(interrupts_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

interrupts_OBJS := $(ALL_OBJS)

interrupts_LIB := $(interrupts_BINARY_DIR)/libinterrupts.a

INCLUDE_FLAGS += -I$(interrupts_DIR)


# Main targets defined here:

interrupts: $(interrupts_OBJS)
	$(AR) rcs $(interrupts_LIB) $^

-include $(ALL_OBJS:.o=.d)
