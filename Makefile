# Host build; configure and compile in a separate directory.
PDP10_PREFIX ?=
BINDIR ?= $(abspath $(PDP10_PREFIX))/bin
TMPDIR ?= $(HOME)/tmp
ifeq ($(strip $(TMPDIR)),)
TMPDIR := $(HOME)/tmp
endif
export TMPDIR

# Elevate installation only, never configuration or compilation.
SUDO ?=
ifeq ($(shell uname -s),OpenBSD)
MOVE = gmv
else
MOVE = mv
endif

# Configure consumes user compiler flags. Do not pass command-line
# overrides to generated Makefiles, which add required model flags.
MAKEOVERRIDES =

PROGRAMS = .build/kx10

CFLAGS ?= -O2 -fcommon

.DEFAULT_GOAL := all
.PHONY: all build install clean
all: build

# Start with a clean build directory, as the former build script did.
build:
	@test -n "$(PDP10_PREFIX)" || { echo "Installation prefix must not be empty." >&2; exit 1; }
	mkdir -p "$(TMPDIR)"
	rm -rf .build
	mkdir .build
	cd .build && "$(CURDIR)/configure" --prefix="$(abspath $(PDP10_PREFIX))" CFLAGS="$(CFLAGS)"
	$(MAKE) -C .build kx10

# Install only already-built artifacts. Replace each binary atomically,
# without modifying another executable that shares the old inode.
install:
	@test -n "$(PDP10_PREFIX)" && test -n "$(BINDIR)" || { echo "Installation prefix must not be empty." >&2; exit 1; }
	@set -eu; for binary in $(PROGRAMS); do \
	    test -x "$$binary" || { echo "Missing $$binary; run make build first." >&2; exit 1; }; \
	done
	@$(SUDO) sh -eu -c '\
	    bin_dir=$$1; shift; \
	    mkdir -p "$$bin_dir"; \
	    for binary do \
	        name=$${binary##*/}; \
	        tmp=$$(mktemp "$$bin_dir/.$$name.XXXXXXXX"); \
	        trap '\''rm -f -- "$$tmp"'\'' EXIT; \
	        trap '\''exit 1'\'' HUP INT TERM; \
	        install -m 755 "$$binary" "$$tmp"; \
	        $(MOVE) -fT -- "$$tmp" "$$bin_dir/$$name"; \
	        trap - EXIT HUP INT TERM; \
	    done' sh "$(DESTDIR)$(BINDIR)" $(PROGRAMS)

clean:
	rm -rf .build
