CURRENT_DIR := $(patsubst %/,%,$(dir $(lastword $(MAKEFILE_LIST))))

SUBDIRS :=

ifeq ($(ARCH),x86)
SUBDIRS += x86
else
ifeq ($(ARCH),x86_64)
SUBDIRS += x86 x86_64
else
$(error $(ARCH) is not supported! Only x86 or x86_64 architectures are supported.)
endif
endif

include $(patsubst %,$(CURRENT_DIR)/%/module.mk,$(SUBDIRS))