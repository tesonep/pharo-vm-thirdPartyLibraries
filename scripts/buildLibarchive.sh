#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

SRC_DIR="libarchive-$LIBARCHIVE_VERSION"

pushd $BUILD_DIR

downloadAndUntar https://files.pharo.org/vm/thirdParty-src/$SRC_DIR.tar.gz $SRC_DIR.tar.gz $SRC_DIR

buildUsingCMake libarchive $LIBARCHIVE_VERSION $SRC_DIR \
  -DENABLE_TAR=OFF \
  -DENABLE_CPIO=OFF \
  -DENABLE_CAT=OFF \
  -DENABLE_UNZIP=OFF \
  -DENABLE_TEST=OFF \
  -DENABLE_LIBXML2=OFF \
  -DENABLE_LZ4=OFF \
  -DENABLE_LIBB2=OFF \
  -DENABLE_ZSTD=OFF 

if [ $OS_NAME = "Darwin" ]
then
  install_name_tool -id @executable_path/Plugins/libarchive.13.dylib lib/libarchive.13.8.11.dylib
fi

popd
