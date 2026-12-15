#!/bin/bash
#
# Cross compiles all the third party libraries for Windows (ARM64) inside Docker.
#
# It builds the image in docker/windows-aarch64-crosscompile and runs ./build.sh in a
# detached container named thirdparty-build-windows-aarch64-crosscompile. The repository
# is mounted at /opt/thirdParty and the build directory at /opt/thirdParty/build.
# The container is kept after the build, so its log and exit code can be read:
#   docker logs -f thirdparty-build-windows-aarch64-crosscompile
#   docker wait thirdparty-build-windows-aarch64-crosscompile
# Running the script again replaces that container, unless it is still running.
#
# By default the build directory is a local folder of the repository
# (build-windows-aarch64-crosscompile). Use --volume to use a Docker volume instead,
# e.g. when local folders are mounted read only in the container (Lima).
#
# Usage:
#   ./buildWindowsArm64Crosscompile.sh                 build into ./build-windows-aarch64-crosscompile
#   ./buildWindowsArm64Crosscompile.sh --volume        build into the Docker volume build-windows-aarch64-crosscompile
#   ./buildWindowsArm64Crosscompile.sh --volume NAME   build into the Docker volume NAME
#   ./buildWindowsArm64Crosscompile.sh --jobs N        limit the parallel Meson jobs (harfbuzz needs a lot of memory)
#   ./buildWindowsArm64Crosscompile.sh --shell         open a bash in the container instead of building

set -e

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

TARGET=windows-aarch64-crosscompile
IMAGE=pharo-thirdparty:$TARGET
CONTAINER=thirdparty-build-$TARGET
DOCKER_DIR=$ROOT_DIR/docker/$TARGET

BUILD_MOUNT=$ROOT_DIR/build-$TARGET
BUILD_JOBS=
SHELL_MODE=false

function usage(){
	sed -n '3,/^$/s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"
}

while [ $# -gt 0 ]; do
	case "$1" in
		-v|--volume)
			if [ -n "${2:-}" ] && [[ "$2" != -* ]]; then
				BUILD_MOUNT=$2
				shift
			else
				BUILD_MOUNT=build-$TARGET
			fi
			;;
		-j|--jobs)
			if [[ ! "${2:-}" =~ ^[1-9][0-9]*$ ]]; then
				echo "$1 needs a number" >&2
				exit 1
			fi
			BUILD_JOBS=$2
			shift
			;;
		-s|--shell)
			SHELL_MODE=true
			;;
		-h|--help)
			usage
			exit 0
			;;
		*)
			echo "Unknown option: $1" >&2
			usage >&2
			exit 1
			;;
	esac
	shift
done

# A local folder must exist before mounting it; a volume is created by Docker.
if [[ "$BUILD_MOUNT" == /* ]]; then
	mkdir -p "$BUILD_MOUNT"
	echo "Build directory: $BUILD_MOUNT"
else
	echo "Build directory: Docker volume $BUILD_MOUNT"
fi

docker build -t $IMAGE "$DOCKER_DIR"

RUN_ARGS=(-e BUILD_JOBS="$BUILD_JOBS" -v "$ROOT_DIR":/opt/thirdParty -v "$BUILD_MOUNT":/opt/thirdParty/build)

if [ "$SHELL_MODE" = true ]; then
	exec docker run --rm -it "${RUN_ARGS[@]}" $IMAGE bash
fi

if [ -n "$(docker ps -q --filter "name=^/$CONTAINER\$")" ]; then
	echo "A build is still running in the container $CONTAINER" >&2
	echo "Follow it with: docker logs -f $CONTAINER, or stop it with: docker rm -f $CONTAINER" >&2
	exit 1
fi

# Replace the container of a previous (finished) build, if any
docker rm $CONTAINER >/dev/null 2>&1 || true

docker run -d --name $CONTAINER "${RUN_ARGS[@]}" $IMAGE bash ./build.sh

echo
echo "Build running in the container $CONTAINER"
echo "  Follow the log:   docker logs -f $CONTAINER"
echo "  Exit code:        docker wait $CONTAINER"
echo "  Remove it:        docker rm $CONTAINER"
