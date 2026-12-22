CURRENT_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))
SUBDIRS := asm

include $(CURRENT_DIR)/$(SUBDIRS)/module.mk