# Build environment for the Pharo-VM third party libraries on Debian 13 (armv7l).
#
# Use ./buildDebianArmv7l.sh from the repository root to build the image and run it.

FROM --platform=linux/arm/v7 debian:13

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# System packages:
#  - toolchain and tools used by common.inc / the build scripts
#  - headers needed by SDL2/SDL3 to enable their Linux video/audio/input backends,
#    following the Ubuntu list (with the 22.04+ additions) in
#    https://wiki.libsdl.org/SDL3/README-linux#build-dependencies
#    (gnome-desktop-testing is left out because the SDL tests are not built)
#  - expat and gperf for fontconfig, lzma for libarchive
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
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
        cmake \
        ninja-build \
        python3 \
        python3-venv \
        libexpat1-dev \
        liblzma-dev \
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
        libdecor-0-dev \
        libegl1-mesa-dev \
        libgl1-mesa-dev \
        libgles2-mesa-dev \
        libdrm-dev \
        libgbm-dev \
        libasound2-dev \
        libpulse-dev \
        libpipewire-0.3-dev \
        libaudio-dev \
        libjack-dev \
        libsndio-dev \
        libfribidi-dev \
        libthai-dev \
        libibus-1.0-dev \
        libusb-1.0-0-dev \
        libdbus-1-dev \
        libudev-dev \
        liburing-dev \
    && rm -rf /var/lib/apt/lists/*

# fontconfig needs meson >= 1.11, newer than the one in the distribution
RUN python3 -m venv /opt/buildtools \
    && /opt/buildtools/bin/pip install --no-cache-dir meson==1.12.1

ENV PATH=/opt/buildtools/bin:$PATH

# /opt/thirdParty: the repository (scripts, versions.inc, patches)
# /opt/thirdParty/build: where sources are downloaded and libraries are built (BUILD_DIR)
VOLUME ["/opt/thirdParty", "/opt/thirdParty/build"]

WORKDIR /opt/thirdParty

# On a 64 bit ARM machine the container sees the kernel of the host, and uname says
# aarch64: OpenSSL would be configured for 64 bits. linux32 makes it report 32 bits.
# (Under QEMU uname already says armv7l, and linux32 fails.)
ENTRYPOINT ["bash", "-c", "if [ \"$(uname -m)\" = aarch64 ]; then exec linux32 \"$@\"; fi; exec \"$@\"", "--"]

CMD ["bash", "./build.sh"]
