#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

SRC_DIR="freetype-$FREETYPE_VERSION"
URL="https://files.pharo.org/vm/thirdParty-src/$SRC_DIR.tar.gz"

pushd $BUILD_DIR

downloadAndUntar $URL $SRC_DIR.tar.gz $SRC_DIR

# Require HarfBuzz for improving auto-hinting of OpenType fonts.
# Load the HarfBuzz library dynamically at runtime.
# https://github.com/freetype/freetype/blob/0a0221a1347e2f1e07c395263540026e9a0aa7c7/CMakeLists.txt#L90

FREETYPE_ARGS=""
if [ $OS_NAME = "Darwin" ]
then
  # HVF fonts use libhvf, which only exists since macOS 15.4
  FREETYPE_ARGS="-DFT_DISABLE_HVF=ON"
fi

buildUsingCMake Freetype $FREETYPE_VERSION $SRC_DIR "-DBUILD_SHARED_LIBS=ON" "-DFT_DISABLE_BROTLI=TRUE" "-DFT_REQUIRE_HARFBUZZ=TRUE" "-DFT_DYNAMIC_HARFBUZZ=TRUE" $FREETYPE_ARGS

if [ $OS_NAME = "Darwin" ]
then
  install_name_tool -id @executable_path/Plugins/libfreetype.6.dylib lib/libfreetype.6.20.7.dylib
fi

popd