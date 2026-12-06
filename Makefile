PYTHON ?= python3
CC ?= cc
ONEKVM_BOOT_SPLASH_DIR ?= ../onekvm-system-lifecycle/boot-splash

.PHONY: all clean test

# OE recipes install files directly; their default configure runs `make clean`.
all:

clean:

test:
	$(PYTHON) tests/edid-presets-test.py
	$(PYTHON) -m unittest tests/pack-pro-emmc-test.py
	sh tests/pro-chip-info-test.sh
	sh tests/boot-progress-test.sh
	@work=$$(mktemp -d); trap 'rm -rf "$$work"' EXIT; \
	$(CC) $(CPPFLAGS) $(CFLAGS) -std=c11 -Wall -Wextra -Werror \
	    -iquote "$(ONEKVM_BOOT_SPLASH_DIR)" tests/boot-splash-test.c $(LDFLAGS) -o "$$work/test" && "$$work/test"
