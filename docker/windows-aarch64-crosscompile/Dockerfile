# Environment to cross compile the Pharo-VM third party libraries for Windows (ARM64)
# from Linux, using llvm-mingw (Clang and LLD with the MinGW-w64 headers and libraries):
# GCC does not support C++ exceptions for Windows ARM64, and Ubuntu has no package for it.
#
# Use ./buildWindowsArm64Crosscompile.sh from the repository root to build the image and run it.
#
# The image is not tied to a platform: the compiler runs natively on amd64 and arm64
# hosts, and always generates ARM64 Windows binaries.

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        wget \
        git \
        patch \
        perl \
        pkg-config \
        xz-utils \
        zip \
        unzip \
        file \
        gperf \
        cmake \
        ninja-build \
        python3 \
        python3-venv \
    && rm -rf /var/lib/apt/lists/*

# fontconfig needs meson >= 1.11, newer than the one in Ubuntu 24.04
RUN python3 -m venv /opt/buildtools \
    && /opt/buildtools/bin/pip install --no-cache-dir meson==1.12.1

# https://github.com/mstorsjo/llvm-mingw
COPY --from=mstorsjo/llvm-mingw:20261202 /opt/llvm-mingw /opt/llvm-mingw

# TOOL_PREFIX makes common.inc build for Windows with this toolchain
ENV PATH=/opt/buildtools/bin:/opt/llvm-mingw/bin:$PATH \
    TOOL_PREFIX=aarch64-w64-mingw32

# /opt/thirdParty: the repository (scripts, versions.inc, patches)
# /opt/thirdParty/build: where sources are downloaded and libraries are built (BUILD_DIR)
VOLUME ["/opt/thirdParty", "/opt/thirdParty/build"]

WORKDIR /opt/thirdParty

CMD ["bash", "./build.sh"]
