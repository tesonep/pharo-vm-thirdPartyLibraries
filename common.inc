set -x 
set -e

function initEnvironment(){
	: "${INCLUDE_DIR:=$(realpath "$(dirname ${BASH_SOURCE[0]})")}"

	OS_NAME=$(uname -s)
	ARCH_NAME=$(uname -m)

	# On Windows we build under Cygwin, cross compiling with the MinGW-w64 toolchain.
	# TOOL_PREFIX can also be set by hand to cross compile from another system.
	case "$OS_NAME" in
		CYGWIN*) : "${TOOL_PREFIX:=x86_64-w64-mingw32}" ;;
	esac
	: "${TOOL_PREFIX:=}"

	if [[ "$TOOL_PREFIX" == *-w64-mingw32 ]]; then
		OS_NAME=Windows
		ARCH_NAME=${TOOL_PREFIX%%-*}
	fi

	SYSTEM_NAME=$OS_NAME-$ARCH_NAME

	# Oldest macOS supported by the libraries. Without it they would need the version
	# of the machine where they are built. CMake, Meson and clang take it from here.
	if [ "$OS_NAME" = "Darwin" ]; then
		export MACOSX_DEPLOYMENT_TARGET=${MACOSX_DEPLOYMENT_TARGET:-13.0}
	fi

	BUILD_CONFIG=Release

	BUILD_DIR=$(realpath "$(dirname ${BASH_SOURCE[0]})")/build

	source $INCLUDE_DIR/versions.inc

	mkdir -p $BUILD_DIR

	PKG_CONFIG_PATH="$BUILD_DIR/lib/pkgconfig"

	CMAKE_PLATFORM_ARGS=()
	MESON_PLATFORM_ARGS=()

	if [ -n "$TOOL_PREFIX" ]; then
		initCrossCompilation
	fi

	printInitialVariables
}

# Configures CMake and Meson to use the $TOOL_PREFIX toolchain (e.g. x86_64-w64-mingw32-gcc)
function initCrossCompilation(){
	# The libraries of the toolchain are next to its bin directory: /usr/$TOOL_PREFIX in Linux
	# distributions, /opt/llvm-mingw/$TOOL_PREFIX in llvm-mingw. Cygwin has them in sys-root/mingw.
	TOOLCHAIN_SYSROOT=$(dirname "$(dirname "$(command -v $TOOL_PREFIX-gcc)")")/$TOOL_PREFIX
	if [ -d "$TOOLCHAIN_SYSROOT/sys-root/mingw" ]; then
		TOOLCHAIN_SYSROOT=$TOOLCHAIN_SYSROOT/sys-root/mingw
	fi

	local cmakeSystemName=$OS_NAME
	local mesonSystemName=$(echo "$OS_NAME" | tr '[:upper:]' '[:lower:]')

	# Only look for libraries in what we build and in the toolchain, never in the host
	export PKG_CONFIG_LIBDIR="$PKG_CONFIG_PATH:$TOOLCHAIN_SYSROOT/lib/pkgconfig"

	CMAKE_TOOLCHAIN_FILE=$BUILD_DIR/toolchain-$TOOL_PREFIX.cmake
	cat > "$CMAKE_TOOLCHAIN_FILE" <<EOF
set(CMAKE_SYSTEM_NAME $cmakeSystemName)
set(CMAKE_SYSTEM_PROCESSOR $ARCH_NAME)

set(CMAKE_C_COMPILER $TOOL_PREFIX-gcc)
set(CMAKE_CXX_COMPILER $TOOL_PREFIX-g++)
set(CMAKE_RC_COMPILER $TOOL_PREFIX-windres)
set(CMAKE_AR $TOOL_PREFIX-ar)
set(CMAKE_RANLIB $TOOL_PREFIX-ranlib)

set(CMAKE_FIND_ROOT_PATH "$BUILD_DIR" "$TOOLCHAIN_SYSROOT")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
EOF

	MESON_CROSS_FILE=$BUILD_DIR/cross-$TOOL_PREFIX.ini
	cat > "$MESON_CROSS_FILE" <<EOF
[binaries]
c = '$TOOL_PREFIX-gcc'
cpp = '$TOOL_PREFIX-g++'
ar = '$TOOL_PREFIX-ar'
strip = '$TOOL_PREFIX-strip'
windres = '$TOOL_PREFIX-windres'
pkg-config = 'pkg-config'

[properties]
pkg_config_libdir = ['$PKG_CONFIG_PATH', '$TOOLCHAIN_SYSROOT/lib/pkgconfig']

[host_machine]
system = '$mesonSystemName'
cpu_family = '$ARCH_NAME'
cpu = '$ARCH_NAME'
endian = 'little'
EOF

	CMAKE_PLATFORM_ARGS=("-DCMAKE_TOOLCHAIN_FILE=$CMAKE_TOOLCHAIN_FILE")
	MESON_PLATFORM_ARGS=(--cross-file "$MESON_CROSS_FILE")
}

function printInitialVariables(){
	echo Build Directory: $BUILD_DIR
	echo System Name: $SYSTEM_NAME
	if [ -n "$TOOL_PREFIX" ]; then
		echo Tool Prefix: $TOOL_PREFIX
		echo Toolchain Sysroot: $TOOLCHAIN_SYSROOT
	fi
}

function downloadAndUntar(){
	if [ ! -d "$3" ]; then
		wget --no-check-certificate -N $1
		
		if [[ $2 == *.gz ]];then
			tar xvfz $2
		else
			# we are using .xz files
			tar xvfJ $2
		fi
	fi
}

function buildUsingCMake(){
	
	local libName=$1
	local version=$2
	local src=../$3
	local buildDir=build-$libName-$version 
	local additionalParams="${@:4}"

	mkdir -p $buildDir
	pushd $buildDir

	cmake --fresh -S $src -B . "${CMAKE_PLATFORM_ARGS[@]}" -DCMAKE_PREFIX_PATH=$BUILD_DIR -DCMAKE_INSTALL_PREFIX:PATH=$BUILD_DIR -DCMAKE_BUILD_TYPE=$BUILD_CONFIG $additionalParams
	cmake --build . -t install --config $BUILD_CONFIG

	popd
}

function buildUsingMeson(){
	
	local libName=$1
	local version=$2
	local src=../$3
	local buildDir=build-$libName-$version 
	local additionalParams="${@:4}"

	mkdir -p $buildDir
	pushd $buildDir

	meson setup --wipe . $src "${MESON_PLATFORM_ARGS[@]}" --prefix $BUILD_DIR --libdir lib --pkg-config-path $PKG_CONFIG_PATH --buildtype $(echo "$BUILD_CONFIG" | tr '[:upper:]' '[:lower:]') $additionalParams
	
	# BUILD_JOBS limits the parallel jobs, for machines with little memory
	meson compile -C . ${BUILD_JOBS:+-j $BUILD_JOBS}
	meson install -C .

	popd
}

function applyPatch(){

	local libName=$1
	local src=$2
	local patch_dir=$(realpath "$(dirname ${BASH_SOURCE[0]})/patches")

	# patch -p1 removes first segment of the paths in the diff
	# We assume that's enough to match the src directory
	pushd $src

	# Will look for e.g. SDL2-Darwin-arm64.patch, SDL2-Darwin.patch, SDL2.patch
	if [ -f "$patch_dir/$1-$SYSTEM_NAME.patch" ]; then
		patch -p1 --forward -i $patch_dir/$1-$SYSTEM_NAME.patch || true
	elif [ -f "$patch_dir/$1-$OS_NAME.patch" ]; then
		patch -p1 --forward -i $patch_dir/$1-$OS_NAME.patch || true
	elif [ -f "$patch_dir/$1.patch" ]; then
		patch -p1 --forward -i $patch_dir/$1.patch || true
	fi

	popd
}

function buildPackage(){
	local libName=$1
	local libVersion=$2
	local filesToInclude="${@:3}"

	rm -f packages/$libName-$libVersion.zip

	pushd lib
	zip -9 -y ../packages/$libName-$libVersion.zip $filesToInclude
	popd

	unzip -l packages/$libName-$libVersion.zip
}

initEnvironment
