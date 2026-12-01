#!/bin/sh
# Build the host component and install into the selected PDP-10 prefix.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
export PDP10_PREFIX
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
mkdir -p "$TMPDIR" "$PDP10_PREFIX/bin"
: "${JOBS:=2}"
case "$JOBS" in ''|*[!0-9]*|0) echo "invalid JOBS" >&2; exit 2;; esac
install_bin()
{
    dest="$PDP10_PREFIX/bin/$2"
    tmp=$(mktemp "$PDP10_PREFIX/bin/.$2-v1.XXXXXXXX")
    if install -m 755 "$1" "$tmp" && mv -f "$tmp" "$dest"; then
        return 0
    fi
    rm -f "$tmp"
    return 1
}
# Legacy source requires GNU89; preserve the configure-selected flags.
work=$(mktemp -d "$TMPDIR/kx10-host-build-v1.XXXXXXXX")
printf 'Build directory: %s\n' "$work"
cd "$work"
"$root/configure" --prefix="$PDP10_PREFIX" CFLAGS="${CFLAGS:--O2 -fcommon}"
make -j"$JOBS"
install_bin kx10 kx10
