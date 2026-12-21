# Specify all source files here
ASM_SRCS := 
C_SRCS := 

ifeq ($(FIRMWARE),bios)
C_SRCS += bios/vga.c
else
$(warning UEFI VGA driver not implemented yet!)
endif

# No need to edit the block below
# ===============================
vga_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
vga_BINARY_DIR := $(BUILD_DIR)/$(vga_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(vga_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(vga_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

vga_OBJS := $(ALL_OBJS)

vga_driver_LIB := $(vga_BINARY_DIR)/libvga_driver.a

INCLUDE_FLAGS += -I$(vga_DIR)

vga_driver: $(vga_OBJS) bios_interface
	$(AR) rcs $(vga_driver_LIB) $(vga_OBJS)

-include $(ALL_OBJS:.o=.d)
