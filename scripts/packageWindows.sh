#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..")

source "$INCLUDE_DIR/common.inc"

# On Windows the DLLs are installed in bin/, buildPackage takes them from lib/
function buildWindowsPackage(){
	local libName=$1
	local libVersion=$2
	local filesToInclude="${@:3}"

	rm -f packages/$libName-$libVersion.zip

	pushd bin
	zip -9 ../packages/$libName-$libVersion.zip $filesToInclude
	popd

	unzip -l packages/$libName-$libVersion.zip
}

pushd $BUILD_DIR

mkdir -p packages

buildWindowsPackage SDL2 $SDL2_VERSION "SDL2.dll"
buildWindowsPackage SDL3 $SDL3_VERSION "SDL3.dll"
buildWindowsPackage cairo $CAIRO_VERSION "libcairo-2.dll"
# fontconfig uses expat (libexpat-1.dll) or, if it is not found, a libxml2 it builds itself
buildWindowsPackage fontconfig $FONTCONFIG_VERSION "libfontconfig*.dll" "libexpat*.dll" "libxml2*.dll"
buildWindowsPackage freetype $FREETYPE_VERSION "libfreetype*.dll"
buildWindowsPackage harfbuzz $HARFBUZZ_VERSION "libharfbuzz-0.dll" "libharfbuzz-cairo-0.dll"
buildWindowsPackage libgit2 $LIBGIT2_VERSION "libgit2*.dll"
buildWindowsPackage libpng $LIBPNG_VERSION "libpng*.dll"
buildWindowsPackage pixman $PIXMAN_VERSION "libpixman*.dll"
buildWindowsPackage zlib $ZLIB_VERSION "libz*.dll"
buildWindowsPackage bzip2 $BZIP2_VERSION "bz2-1.dll"
buildWindowsPackage openssl $OPENSSL_VERSION "libssl*.dll" "libcrypto*.dll"
buildWindowsPackage libssh2 $LIBSSH2_VERSION "libssh2*.dll"
buildWindowsPackage libarchive $LIBARCHIVE_VERSION "libarchive*.dll"

# The MinGW runtime needed by the libraries above (C++ code, threads, exceptions)
GCC_VERSION=$($TOOL_PREFIX-gcc -dumpversion)
mkdir -p gcc-runtime
rm -f gcc-runtime/*.dll
for dll in libgcc_s_seh-1.dll libstdc++-6.dll libwinpthread-1.dll; do
	found=$($TOOL_PREFIX-gcc -print-file-name=$dll)
	if [ ! -f "$found" ]; then
		found=$(find "$TOOLCHAIN_SYSROOT" /usr/lib/gcc/$TOOL_PREFIX -name $dll 2>/dev/null | head -1)
	fi
	# libwinpthread is only there when the toolchain uses POSIX threads
	if [ -f "$found" ]; then
		cp "$found" gcc-runtime/
	else
		echo "Warning: $dll not found in the toolchain, not packaged"
	fi
done

rm -f packages/gcc-runtime-$GCC_VERSION.zip
pushd gcc-runtime
zip -9 ../packages/gcc-runtime-$GCC_VERSION.zip *.dll
popd
unzip -l packages/gcc-runtime-$GCC_VERSION.zip

popd
