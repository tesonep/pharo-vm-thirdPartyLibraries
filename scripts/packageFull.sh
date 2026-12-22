#!/bin/bash
#
# Packages everything installed by the build in a single zip, packages/thirdparty-full.zip:
# the libraries, headers, tools, configuration and documentation.
# It is called by the package script of each platform, but it can also be run alone.

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..")

source "$INCLUDE_DIR/common.inc"

pushd $BUILD_DIR

mkdir -p packages

FULL_PACKAGE=packages/thirdparty-full.zip

# Not all of them exist in all the platforms: on Windows OpenSSL does not install ssl nor var
FULL_DIRS=""
for dir in bin etc include lib man share ssl var; do
	if [ -d $dir ]; then
		FULL_DIRS="$FULL_DIRS $dir"
	fi
done

# Keeps the symbolic links, except on Windows, where they are not usable: there it has copies
ZIP_ARGS="-9 -q -r"
if [ "$OS_NAME" != "Windows" ]; then
	ZIP_ARGS="$ZIP_ARGS -y"
fi

rm -f $FULL_PACKAGE
zip $ZIP_ARGS $FULL_PACKAGE $FULL_DIRS

# Only the total, there are thousands of files
unzip -l $FULL_PACKAGE | tail -1

popd
