#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

pushd $BUILD_DIR

downloadAndUntar https://files.pharo.org/vm/thirdParty-src/zlib-$ZLIB_VERSION.tar.gz zlib-$ZLIB_VERSION.tar.gz zlib-$ZLIB_VERSION

if [ ! -d zlib-$ZLIB_VERSION ]
then
  mv zlib-"${ZLIB_VERSION%.*}" zlib-$ZLIB_VERSION
fi

buildUsingCMake ZLib $ZLIB_VERSION zlib-$ZLIB_VERSION "-DINSTALL_PKGCONFIG_DIR=$PKG_CONFIG_PATH"

if [ $OS_NAME = "Darwin" ]
then
  install_name_tool -id @executable_path/Plugins/libz.1.dylib lib/libz.1.dylib
  install_name_tool -id @executable_path/Plugins/libz.1.dylib lib/libz.1.4.dylib
fi

popd