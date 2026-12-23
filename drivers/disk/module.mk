# Specify all source files here
ASM_SRCS := 
C_SRCS := 
disk_DEPS := 

ifeq ($(FIRMWARE),bios)
C_SRCS += bios/disk.c
disk_DEPS += bios_interface
else
C_SRCS += uefi/disk.c
endif

# No need to edit the block below
# ===============================
disk_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
disk_BINARY_DIR := $(BUILD_DIR)/$(disk_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(disk_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(disk_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

disk_OBJS := $(ALL_OBJS)

disk_driver_LIB := $(disk_BINARY_DIR)/libdisk_driver.a

INCLUDE_FLAGS += -I$(disk_DIR)

disk_driver: $(disk_OBJS) $(disk_DEPS)
	$(AR) rcs $(disk_driver_LIB) $(disk_OBJS)

-include $(ALL_OBJS:.o=.d)
