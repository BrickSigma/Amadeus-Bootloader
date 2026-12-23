CURRENT_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
SUBDIRS := console disk

include $(patsubst %,$(CURRENT_DIR)/%/module.mk,$(SUBDIRS))