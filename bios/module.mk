SUBDIRS := bios_interface bios_utils interrupts
CURRENT_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))

include $(patsubst %,$(CURRENT_DIR)/%/module.mk,$(SUBDIRS))