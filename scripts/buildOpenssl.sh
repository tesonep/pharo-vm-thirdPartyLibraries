#!/bin/bash

INCLUDE_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})/..") 

source "$INCLUDE_DIR/common.inc"

function buildOpenssl(){
	
	local libName=$1
	local version=$2
	local buildDir=$libName-$version 

	mkdir -p $buildDir
	pushd $buildDir

	if [ $OS_NAME = "Windows" ]
	then
		# MinGW build: produces libcrypto-3-x64.dll and libssl-3-x64.dll in bin/ (without -x64 on ARM64)
		local target=mingw64
		if [ $ARCH_NAME = "aarch64" ]
		then
			# Added by patches/openssl-Windows-aarch64.patch, OpenSSL has it since 3.6
			target=mingwarm64
		fi
		./Configure $target --cross-compile-prefix=$TOOL_PREFIX- --prefix=$BUILD_DIR --libdir=lib
		make
		# install_sw skips the documentation, which is slow to install and not shipped
		make install_sw
	else
		local target=
		if [[ $OS_NAME = "Linux" && ( $ARCH_NAME = "armv7l" || $ARCH_NAME = "armv8l" ) ]]
		then
			# When OpenSSL detects the target it adds -march=armv7-a, which GCC rejects
			# with hard float (no FPU). This way it uses the default of the compiler.
			target=linux-armv4
		fi
		# --libdir=lib: on Linux x86_64 OpenSSL would install in lib64 instead
		./Configure $target --prefix=$BUILD_DIR --libdir=lib
		make
		make install
	fi

	popd
}

pushd $BUILD_DIR

downloadAndUntar https://files.pharo.org/vm/thirdParty-src/openssl-$OPENSSL_VERSION.tar.gz openssl-$OPENSSL_VERSION.tar.gz openssl-$OPENSSL_VERSION

applyPatch openssl openssl-$OPENSSL_VERSION

buildOpenssl openssl $OPENSSL_VERSION

if [ $OS_NAME = "Darwin" ]
then
  install_name_tool -id @executable_path/Plugins/libssl.3.dylib lib/libssl.3.dylib
  install_name_tool -change $BUILD_DIR/lib/libcrypto.3.dylib @executable_path/Plugins/libcrypto.3.dylib lib/libssl.3.dylib
  install_name_tool -id @executable_path/Plugins/libcrypto.3.dylib lib/libcrypto.3.dylib
fi

popd