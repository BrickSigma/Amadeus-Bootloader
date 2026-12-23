# Specify all source files here
ASM_SRCS := 
C_SRCS := 

ifeq ($(FIRMWARE),bios)
C_SRCS += bios/console.c
else
$(warning UEFI console driver not implemented yet!)
endif

# No need to edit the block below
# ===============================
console_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
console_BINARY_DIR := $(BUILD_DIR)/$(console_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(console_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(console_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

console_OBJS := $(ALL_OBJS)

console_driver_LIB := $(console_BINARY_DIR)/libconsole_driver.a

INCLUDE_FLAGS += -I$(console_DIR)

console_driver: $(console_OBJS) bios_interface
	$(AR) rcs $(console_driver_LIB) $(console_OBJS)

-include $(ALL_OBJS:.o=.d)
