#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

SRC_DIR="expat-$LIBEXPAT_VERSION"

pushd $BUILD_DIR

downloadAndUntar https://files.pharo.org/vm/thirdParty-src/$SRC_DIR.tar.gz $SRC_DIR.tar.gz $SRC_DIR

buildUsingCMake expat $LIBEXPAT_VERSION $SRC_DIR \
  -DEXPAT_SHARED_LIBS=ON \
  -DEXPAT_BUILD_TOOLS=OFF \
  -DEXPAT_BUILD_EXAMPLES=OFF \
  -DEXPAT_BUILD_TESTS=OFF \
  -DEXPAT_BUILD_DOCS=OFF \
  -DEXPAT_BUILD_PKGCONFIG=ON

popd
