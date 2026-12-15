#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

pushd $BUILD_DIR

downloadAndUntar https://files.pharo.org/vm/thirdParty-src/libgit2-$LIBGIT2_VERSION.tar.gz libgit2-$LIBGIT2_VERSION.tar.gz libgit2-$LIBGIT2_VERSION

if [ $OS_NAME = "Windows" ]
then
  # The examples include <Windows.h>, which MinGW only has as <windows.h>; they are not shipped
  # HTTPS with WinHTTP and SHA256 with the Windows CNG API, instead of OpenSSL.
  # SHA1 keeps CollisionDetection (built in), as git does, to detect SHA1 collision attacks.
  LIBGIT2_ARGS="-DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF -DUSE_HTTPS=WinHTTP -DUSE_SHA256=Win32 -DUSE_SHA1=CollisionDetection"
  # It looks for a dlltool without prefix, which llvm-mingw does not have
  LIBGIT2_ARGS="$LIBGIT2_ARGS -DDLLTOOL=$(command -v $TOOL_PREFIX-dlltool)"
else
  LIBGIT2_ARGS="-DBUILD_EXAMPLES=ON"
fi

buildUsingCMake libgit2 $LIBGIT2_VERSION libgit2-$LIBGIT2_VERSION -DCMAKE_SHARED_LIBRARY_NAME_WITH_VERSION=ON $LIBGIT2_ARGS -DUSE_SSH=ON

if [ $OS_NAME = "Darwin" ]
then
  install_name_tool -id @executable_path/Plugins/libgit2-1.9.1.9.dylib lib/libgit2-1.9.1.9.7.dylib
fi

popd