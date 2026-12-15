#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

SRC_DIR=fontconfig-$FONTCONFIG_VERSION

pushd $BUILD_DIR

downloadAndUntar https://files.pharo.org/vm/thirdParty-src/$SRC_DIR.tar.xz $SRC_DIR.tar.xz $SRC_DIR.tar.xz $SRC_DIR

applyPatch fontconfig $SRC_DIR

FONTCONFIG_ARGS=""
if [ $OS_NAME = "Windows" ]
then
  # Use the expat built by buildExpat.sh, never the libxml2 fallback
  FONTCONFIG_ARGS="-Dxml-backend=expat"
fi

buildUsingMeson Fontconfig $FONTCONFIG_VERSION $SRC_DIR -Dcache-build=disabled -Diconv=disabled -Dnls=disabled $FONTCONFIG_ARGS

if [ $OS_NAME = "Darwin" ]
then
  install_name_tool -id "@executable_path/Plugins/libfontconfig.1.dylib" lib/libfontconfig.1.dylib
fi

popd