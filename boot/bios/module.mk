SUBDIRS := boot stage2
CURRENT_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))

include $(patsubst %,$(CURRENT_DIR)/%/module.mk,$(SUBDIRS))