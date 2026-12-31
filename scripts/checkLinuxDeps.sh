#!/bin/bash
#
# Verifies that packaged Linux shared libraries only depend on other bundled
# libraries, core glibc/GCC runtime libraries, or explicitly allowed system
# libraries (libexpat for fontconfig, liblzma for libarchive).
# Catches accidental host-library linkage such as libpcre.so.3 in libgit2.

set -euo pipefail

INCLUDE_DIR=$(realpath "$(dirname "${BASH_SOURCE[0]}")/..")

if [ $# -ge 1 ]; then
	LIB_DIR="$1"
else
	source "$INCLUDE_DIR/common.inc"
	LIB_DIR="$BUILD_DIR/lib"
fi

if [ ! -d "$LIB_DIR" ]; then
	echo "ERROR: library directory not found: $LIB_DIR" >&2
	exit 1
fi

is_allowed_system_lib() {
	case "$1" in
		# Core glibc / GCC runtime and dynamic linkers across Linux architectures
		libc.so.6|libm.so.6|libdl.so.2|libpthread.so.0|librt.so.1|\
		libgcc_s.so.1|libstdc++.so.6|libatomic.so.1|\
		ld-linux-x86-64.so.2|ld-linux-aarch64.so.1|ld-linux-armhf.so.3|ld-linux-riscv64-lp64d.so.1)
			return 0 ;;
		# Intentionally used from the host system on Linux (see build.sh and Dockerfiles)
		libexpat.so.1|liblzma.so.5)
			return 0 ;;
		*)
			return 1 ;;
	esac
}

failures=0

for path in "$LIB_DIR"/*.so*; do
	[ -e "$path" ] || continue
	[ -L "$path" ] && continue
	[ -f "$path" ] || continue

	# Skip non-ELF files if any
	if ! readelf -h "$path" >/dev/null 2>&1; then
		continue
	fi

	libname=$(basename "$path")
	while IFS= read -r needed; do
		[ -z "$needed" ] && continue
		if [ -e "$LIB_DIR/$needed" ] || is_allowed_system_lib "$needed"; then
			continue
		fi
		echo "ERROR: $libname has unexpected external DT_NEEDED dependency: $needed" >&2
		failures=$((failures + 1))
	done < <(readelf -d "$path" | sed -n 's/.*(NEEDED)[[:space:]]*Shared library: \[\([^]]*\)\].*/\1/p')
done

if [ "$failures" -gt 0 ]; then
	echo "Dependency check failed with $failures unexpected external library reference(s)." >&2
	exit 1
fi

echo "Linux shared library dependency check passed for $LIB_DIR."
