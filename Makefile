BUILD ?= debug

export PREFIX ?= build
OUTPUT_IMG := $(PREFIX)/Amadeus.iso

ifeq ($(TARGET),)
.PHONY: all clean run run_disk run_uefi run_uefi_disk

all:
# Build each target first
	@$(MAKE) TARGET=bios BUILD=$(BUILD) bios
	@$(MAKE) TARGET=uefi32 BUILD=$(BUILD) uefi32
	@$(MAKE) TARGET=uefi64 BUILD=$(BUILD) uefi64

# Then construct the final ISO image using the build outputs
	sh ./cdrom.sh $(PREFIX) $(OUTPUT_IMG)


clean:
	-@$(RM) -rf $(PREFIX)/

run: all
	qemu-system-x86_64 -cdrom $(OUTPUT_IMG) # -d int

run_disk: all
	qemu-system-x86_64 -drive format=raw,file=$(OUTPUT_IMG)

run_uefi: all
	qemu-system-x86_64 -bios /usr/share/edk2/ovmf/OVMF_CODE.fd -cdrom $(OUTPUT_IMG)

run_uefi_disk: all
	qemu-system-x86_64 -bios /usr/share/edk2/ovmf/OVMF_CODE.fd -drive format=raw,file=$(OUTPUT_IMG)

else

include config/$(TARGET).mk

ifeq ($(BUILD),debug)
CFLAGS += -O0 -g
else
CFLAGS += -O3
endif

# Setup subdirectories
SUBDIRS := arch boot common core drivers

ifeq ($(FIRMWARE),bios)
SUBDIRS += bios
else
SUBDIRS += uefi
endif

include $(patsubst %,%/module.mk,$(SUBDIRS))

$(TARGET): entrypoint
	$(info Building $(TARGET)-$(BUILD))
	@mkdir -p $(BUILD_DIR)

endif

# No need to edit the block below
$(BUILD_DIR)/%.S.o: %.S Makefile
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) $(INCLUDE_FLAGS) -MMD -MP -c $< -o $@

$(BUILD_DIR)/%.c.o: %.c Makefile
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) $(INCLUDE_FLAGS) -MMD -MP -c $< -o $@
