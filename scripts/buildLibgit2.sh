#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

pushd $BUILD_DIR

downloadAndUntar https://files.pharo.org/vm/thirdParty-src/libgit2-$LIBGIT2_VERSION.tar.gz libgit2-$LIBGIT2_VERSION.tar.gz libgit2-$LIBGIT2_VERSION

if [ $OS_NAME = "Windows" ]
then
  # The examples include <Windows.h>, which MinGW only has as <windows.h>; they are not shipped
  EXAMPLES_ARGS="-DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF"
else
  EXAMPLES_ARGS="-DBUILD_EXAMPLES=ON"
fi

buildUsingCMake libgit2 $LIBGIT2_VERSION libgit2-$LIBGIT2_VERSION -DCMAKE_SHARED_LIBRARY_NAME_WITH_VERSION=ON $EXAMPLES_ARGS -DUSE_SSH=ON

if [ $OS_NAME = "Darwin" ]
then
  install_name_tool -id @executable_path/Plugins/libgit2-1.9.1.9.dylib lib/libgit2-1.9.1.9.7.dylib
fi

popd