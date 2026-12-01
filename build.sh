#!/bin/sh
# Build the host component and install into the selected PDP-10 prefix.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
case "$PDP10_PREFIX" in /*) ;; *) PDP10_PREFIX="$PWD/$PDP10_PREFIX" ;; esac
export PDP10_PREFIX
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
mkdir -p "$TMPDIR"
. "$root/install-priv-v1.sh"
: "${JOBS:=2}"
case "$JOBS" in ''|*[!0-9]*|0) echo "invalid JOBS" >&2; exit 2;; esac

# Legacy source requires GNU89; preserve the configure-selected flags.
work=$(mktemp -d "$TMPDIR/kx10-host-build-v1.XXXXXXXX")
printf 'Build directory: %s\n' "$work"
cd "$work"
"$root/configure" --prefix="$PDP10_PREFIX" CFLAGS="${CFLAGS:--O2 -fcommon}"
make -j"$JOBS"
p10_install_bin kx10 kx10
