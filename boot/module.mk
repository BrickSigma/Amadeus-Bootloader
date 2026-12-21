CURRENT_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))

ifeq ($(FIRMWARE),bios)
SUBDIRS := bios
else
SUBDIRS := uefi
endif

include $(CURRENT_DIR)/$(SUBDIRS)/module.mk