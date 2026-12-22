# Pharo-VM third party libraries

Scripts to build the third party libraries used by the Pharo-VM: SDL2, SDL3, zlib,
libpng, bzip2, freetype, fontconfig, pixman, cairo, harfbuzz, OpenSSL, libssh2, libgit2
and libarchive. On Windows also expat, needed by fontconfig.

The versions are defined in `versions.inc`. The sources are downloaded from
`files.pharo.org`, except bzip2, which is cloned from GitHub.


## Building

`./build.sh` builds all the libraries for the system where it runs (macOS, Linux or
Windows with Cygwin). Everything is done in the `build` directory, and the resulting
zip files, one for each library, are left in `build/packages`.

There is also `thirdparty-full.zip`, with everything installed by the build: the `bin`,
`etc`, `include`, `lib`, `man`, `share`, `ssl` and `var` directories (OpenSSL does not
install the last two on Windows). `./scripts/packageFull.sh` generates only this file.

The build tools and the development headers have to be installed before. For Linux, the
Dockerfiles in `docker/` have the complete list of packages.

Set `BUILD_JOBS` to limit the parallel Meson jobs on machines with little memory:
`BUILD_JOBS=2 ./build.sh`.


## Building with Docker

Each script builds its image from `docker/` and runs `./build.sh` in a detached container.

| Script | Target | Name |
|---|---|---|
| `./buildUbuntu.sh` | Ubuntu 18.04, amd64 | `ubuntu-amd64-18.04` |
| `./buildUbuntuAarch64.sh` | Ubuntu 24.04, aarch64 | `ubuntu-aarch64-24.04` |
| `./buildDebianArmv7l.sh` | Debian 13, armv7l | `debian-armv7l-13` |
| `./buildDebianRiscv64.sh` | Debian 13, riscv64 | `debian-riscv64-13` |
| `./buildWindowsCrosscompile.sh` | Windows, x86_64 | `windows-x86_64-crosscompile` |
| `./buildWindowsArm64Crosscompile.sh` | Windows, ARM64 | `windows-aarch64-crosscompile` |

The Linux libraries are compiled inside a container of the target architecture. On a
machine of another architecture Docker needs QEMU emulation, and the build is much slower.
The Windows ones are cross compiled, without emulation: for x86_64 with GCC, and for ARM64
with [llvm-mingw](https://github.com/mstorsjo/llvm-mingw), because GCC does not support C++
exceptions there.

The build directory is `build-<name>` in the repository. The container is called
`thirdparty-build-<name>` and is kept when the build ends, to read its log and exit code:

```bash
docker logs -f thirdparty-build-debian-armv7l-13
docker wait thirdparty-build-debian-armv7l-13
```

Options:

- `--volume [NAME]`: use a Docker volume as build directory instead of a local folder. It is
  needed when the local folders are mounted read only in the containers, as Lima does by default.
- `--jobs N`: limit the parallel Meson jobs. harfbuzz can run out of memory without it, for
  example in a virtual machine with 4 GB. `buildUbuntu.sh` does not have this option.
- `--shell`: open a bash in the container instead of building.
- `--help`: show the complete usage.

To copy the zip files out of a Docker volume, use the container of the build:

```bash
docker cp thirdparty-build-debian-armv7l-13:/opt/thirdParty/build/packages ./packages-debian-armv7l-13
```


## Building on Windows (Cygwin)

The build from Cygwin has not been tested yet. The same scripts have been tested cross
compiling from Linux, with `./buildWindowsCrosscompile.sh`.

On Windows the libraries are built from a Cygwin shell, cross compiling with the
MinGW-w64 toolchain (`x86_64-w64-mingw32-gcc`). `common.inc` detects Cygwin and
generates a CMake toolchain file and a Meson cross file in the build directory.
The tool prefix can be changed with the `TOOL_PREFIX` environment variable.

Cygwin packages needed:

- `mingw64-x86_64-gcc-core`, `mingw64-x86_64-gcc-g++`
- `cmake` (3.24 or newer), `ninja`, `make`, `pkg-config`, `perl`, `gperf`
- `wget`, `git`, `patch`, `xz`, `zip`, `unzip`
- `python3` and `python3-pip`: fontconfig needs Meson 1.11 or newer, if Cygwin's `meson` is older install it with `pip install meson`

Then run `./build.sh`. The DLLs are installed in `build/bin` and packaged by
`scripts/packageWindows.sh` in `build/packages`, together with the MinGW runtime
(`gcc-runtime-<version>.zip`).

To cross compile from Linux without Docker, install the `mingw-w64` package and run
`TOOL_PREFIX=x86_64-w64-mingw32 ./build.sh`. For ARM64, install llvm-mingw, add its `bin`
directory to the `PATH` and use `TOOL_PREFIX=aarch64-w64-mingw32`. In that case the runtime
is packaged as `llvm-runtime-<version>.zip`.


## Other scripts

- `./scripts/checkSources.sh`: checks that the sources of the versions in `versions.inc`
  exist in `files.pharo.org`, without downloading them. Useful after changing a version.
- `./scripts/addZipSuffix.sh DIRECTORY SUFFIX`: adds a suffix to the names of the zip files
  in a directory. For example, `./scripts/addZipSuffix.sh build/packages 20261215` renames
  `cairo-1.18.6.zip` to `cairo-1.18.6-20261215.zip`.
