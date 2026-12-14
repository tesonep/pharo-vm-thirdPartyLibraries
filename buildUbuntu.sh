#!/bin/bash
#
# Builds all the third party libraries for Ubuntu 18.04 (amd64) inside Docker.
#
# It builds the image in docker/ubuntu-amd64-18.04 and runs ./build.sh in a
# container. The repository is mounted at /opt/thirdParty and the build
# directory at /opt/thirdParty/build.
#
# By default the build directory is a local folder of the repository
# (build-ubuntu-amd64-18.04). Use --volume to use a Docker volume instead,
# e.g. when local folders are mounted read only in the container (Lima).
#
# Usage:
#   ./buildUbuntu.sh                    build into ./build-ubuntu-amd64-18.04
#   ./buildUbuntu.sh --volume           build into the Docker volume build-ubuntu-amd64-18.04
#   ./buildUbuntu.sh --volume NAME      build into the Docker volume NAME
#   ./buildUbuntu.sh --shell            open a bash in the container instead of building

set -e

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

PLATFORM=linux/amd64
TARGET=ubuntu-amd64-18.04
IMAGE=pharo-thirdparty:$TARGET
DOCKER_DIR=$ROOT_DIR/docker/$TARGET

BUILD_MOUNT=$ROOT_DIR/build-$TARGET
COMMAND=(./build.sh)
INTERACTIVE=()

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
		-s|--shell)
			COMMAND=(bash)
			INTERACTIVE=(-it)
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

docker build --platform $PLATFORM -t $IMAGE "$DOCKER_DIR"

docker run --rm "${INTERACTIVE[@]}" --platform $PLATFORM \
	-v "$ROOT_DIR":/opt/thirdParty \
	-v "$BUILD_MOUNT":/opt/thirdParty/build \
	$IMAGE "${COMMAND[@]}"
