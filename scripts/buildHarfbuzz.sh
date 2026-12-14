#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

SRC_DIR="harfbuzz-$HARFBUZZ_VERSION"
URL="https://files.pharo.org/vm/thirdParty-src/$SRC_DIR.tar.xz"

pushd $BUILD_DIR

downloadAndUntar $URL $SRC_DIR.tar.xz $SRC_DIR
buildUsingMeson harfbuzz $HARFBUZZ_VERSION $SRC_DIR -Dglib=disabled -Dicu=disabled --default-library shared -Dintrospection=disabled -Dgobject=disabled

if [ $OS_NAME = "Darwin" ]
then
  install_name_tool -id "@executable_path/Plugins/libharfbuzz.0.dylib" lib/libharfbuzz.0.dylib 
  install_name_tool -id "@executable_path/Plugins/libharfbuzz-subset.0.dylib" lib/libharfbuzz-subset.0.dylib 
  install_name_tool -id "@executable_path/Plugins/libharfbuzz-cairo.0.dylib" lib/libharfbuzz-cairo.0.dylib 

  FULL_PATH_DYLIB=$(realpath lib/libharfbuzz.0.dylib)

  install_name_tool -change $FULL_PATH_DYLIB "@executable_path/Plugins/libharfbuzz.0.dylib" lib/libharfbuzz-subset.0.dylib
  install_name_tool -change $FULL_PATH_DYLIB "@executable_path/Plugins/libharfbuzz.0.dylib" lib/libharfbuzz-cairo.0.dylib
fi

popd