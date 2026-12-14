# Build environment for the Pharo-VM third party libraries on Ubuntu 18.04 (amd64).
#
# Build the image (from the repository root):
#   docker build --platform linux/amd64 -t pharo-thirdparty:ubuntu-amd64-18.04 docker/ubuntu-amd64-18.04
#
# Run the build, mounting the repository and the build output directory:
#   docker run --rm --platform linux/amd64 \
#     -v "$PWD":/opt/thirdParty \
#     -v "$PWD/build-ubuntu-amd64-18.04":/opt/thirdParty/build \
#     pharo-thirdparty:ubuntu-amd64-18.04

FROM --platform=linux/amd64 ubuntu:18.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# System packages:
#  - toolchain and tools used by common.inc / the build scripts
#  - headers needed by SDL2/SDL3 to enable their Linux video/audio/input backends,
#    following the "Ubuntu 18.04, all available features enabled" list in
#    https://wiki.libsdl.org/SDL3/README-linux#build-dependencies
#    (cmake and ninja come from PyPI below; gnome-desktop-testing is left out
#    because the SDL tests are not built)
#  - expat and gperf for fontconfig, lzma for libarchive
#  - python3.8: Ubuntu 18.04 ships Python 3.6, too old for current meson
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        wget \
        git \
        patch \
        perl \
        pkg-config \
        xz-utils \
        bzip2 \
        zip \
        unzip \
        file \
        gperf \
        libexpat1-dev \
        liblzma-dev \
        python3.8 \
        python3.8-venv \
        libx11-dev \
        libxext-dev \
        libxrandr-dev \
        libxcursor-dev \
        libxfixes-dev \
        libxi-dev \
        libxinerama-dev \
        libxss-dev \
        libxtst-dev \
        libxxf86vm-dev \
        libxkbcommon-dev \
        libwayland-dev \
        wayland-protocols \
        libegl1-mesa-dev \
        libgl1-mesa-dev \
        libgles2-mesa-dev \
        libdrm-dev \
        libgbm-dev \
        libasound2-dev \
        libpulse-dev \
        libaudio-dev \
        libjack-dev \
        libsndio-dev \
        libfribidi-dev \
        libthai-dev \
        libibus-1.0-dev \
        libusb-1.0-0-dev \
        libdbus-1-dev \
        libudev-dev \
    && rm -rf /var/lib/apt/lists/*

# Recent cmake (the scripts use `cmake --fresh`, which needs cmake >= 3.24),
# meson and ninja, installed from PyPI in a virtualenv.
RUN python3.8 -m venv /opt/buildtools \
    && /opt/buildtools/bin/pip install --no-cache-dir --upgrade "pip<25" \
    && /opt/buildtools/bin/pip install --no-cache-dir cmake meson ninja

ENV PATH=/opt/buildtools/bin:$PATH

# /opt/thirdParty: the repository (scripts, versions.inc, patches)
# /opt/thirdParty/build: where sources are downloaded and libraries are built (BUILD_DIR)
VOLUME ["/opt/thirdParty", "/opt/thirdParty/build"]

WORKDIR /opt/thirdParty

CMD ["bash", "./build.sh"]
