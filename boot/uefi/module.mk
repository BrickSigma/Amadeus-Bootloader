# Specify all source files here
ASM_SRCS := 
C_SRCS := data.c efi_main.c
uefi_entry_DEPS := bootloader console_driver

# No need to edit the block below
# ===============================
uefi_entry_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
uefi_entry_BINARY_DIR := $(BUILD_DIR)/$(uefi_entry_DIR)
# Substitute the full path of the source files
ASM_SRCS := $(patsubst %,$(uefi_entry_DIR)/%,$(ASM_SRCS))
C_SRCS := $(patsubst %,$(uefi_entry_DIR)/%,$(C_SRCS))

ASM_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(ASM_SRCS))
C_OBJS := $(patsubst %,$(BUILD_DIR)/%.o,$(C_SRCS))
ALL_OBJS := $(ASM_OBJS) $(C_OBJS)
# ===============================

uefi_entry_OBJS := $(ALL_OBJS)


# MingW on 32 bit systems prepends an underscore before function names
# so we need to handle that when specifying the entry point
ifeq ($(ARCH),x86_64)
ENTRY_POINT := efi_main
EFI_BIN := BOOTx64.EFI
else
ifeq ($(ARCH),x86)
ENTRY_POINT := _efi_main
EFI_BIN := BOOTIA32.EFI
else
$(error $(ARCH) is not supported! Only x86 or x86_64 architectures are supported.)
endif
endif


# Main targets defined here:

# Main UEFI entrypoint for the bootloader
entrypoint: $(uefi_entry_OBJS) $(uefi_entry_DEPS)

	$(CC) $(uefi_entry_OBJS) $(LDFLAGS) \
		-Wl,-dll -shared -Wl,--subsystem,10 \
		-e $(ENTRY_POINT) \
		-o $(uefi_entry_BINARY_DIR)/$(EFI_BIN) \
		-Wl,--start-group \
		$(bootloader_LIB) \
		$(console_driver_LIB) \
		$(disk_driver_LIB) \
		-Wl,--end-group

-include $(ALL_OBJS:.o=.d)
