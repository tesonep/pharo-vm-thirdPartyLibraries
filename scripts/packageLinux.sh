#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

# Packages the shared libraries from lib/, keeping the .so symlinks (zip -y)

"$INCLUDE_DIR/scripts/checkLinuxDeps.sh" "$BUILD_DIR/lib"

pushd $BUILD_DIR

mkdir -p packages

buildPackage SDL2 $SDL2_VERSION "libSDL2*.so*"
buildPackage SDL3 $SDL3_VERSION "libSDL3.so*"
buildPackage cairo $CAIRO_VERSION "libcairo.so*"
buildPackage fontconfig $FONTCONFIG_VERSION "libfontconfig.so*"
buildPackage freetype $FREETYPE_VERSION "libfreetype.so*"
buildPackage harfbuzz $HARFBUZZ_VERSION "libharfbuzz.so*" "libharfbuzz-cairo.so*"
buildPackage libgit2 $LIBGIT2_VERSION "libgit2.so*"
buildPackage libpng $LIBPNG_VERSION "libpng*.so*"
buildPackage pixman $PIXMAN_VERSION "libpixman*.so*"
buildPackage zlib $ZLIB_VERSION "libz.so*"
buildPackage bzip2 $BZIP2_VERSION "libbz2.so*"
buildPackage openssl $OPENSSL_VERSION "libssl.so*" "libcrypto.so*"
buildPackage libssh2 $LIBSSH2_VERSION "libssh2.so*"
buildPackage libarchive $LIBARCHIVE_VERSION "libarchive.so*"

popd

"$INCLUDE_DIR/scripts/packageFull.sh"
