CURRENT_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
SUBDIRS := disk vga

include $(patsubst %,$(CURRENT_DIR)/%/module.mk,$(SUBDIRS))