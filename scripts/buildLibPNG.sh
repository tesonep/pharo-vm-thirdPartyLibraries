#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

pushd $BUILD_DIR

downloadAndUntar https://files.pharo.org/vm/thirdParty-src/libpng-$LIBPNG_VERSION.tar.gz libpng-$LIBPNG_VERSION.tar.gz libpng-$LIBPNG_VERSION
buildUsingCMake LibPNG $LIBPNG_VERSION libpng-$LIBPNG_VERSION "-DPNG_FRAMEWORK=OFF"

if [ $OS_NAME = "Darwin" ]
then
  install_name_tool -id @executable_path/Plugins/libpng16.16.dylib lib/libpng16.16.59.0.dylib
fi

popd