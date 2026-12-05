PYTHON ?= python3
CC ?= cc

.PHONY: all clean test

# OE recipes install files directly; their default configure runs `make clean`.
all:

clean:

test:
	$(PYTHON) tests/edid-presets-test.py
	$(PYTHON) -m unittest tests/pack-pro-emmc-test.py
	sh tests/capture-chip-init-test.sh
	sh tests/boot-progress-test.sh
	@work=$$(mktemp -d); trap 'rm -rf "$$work"' EXIT; \
	$(CC) $(CPPFLAGS) $(CFLAGS) -std=c11 -Wall -Wextra -Werror \
	    tests/boot-splash-test.c $(LDFLAGS) -o "$$work/test" && "$$work/test"
