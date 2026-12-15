Scripts to build the third party libraries used by the Pharo-VM


## Building for Linux (Docker)

Each script builds its image from `docker/` and runs the whole build in a detached
container; see their `--help`.

| Script | Target |
|---|---|
| `./buildUbuntu.sh` | Ubuntu 18.04, amd64 |
| `./buildUbuntuAarch64.sh` | Ubuntu 24.04, aarch64 |
| `./buildDebianArmv7l.sh` | Debian 13, armv7l |
| `./buildDebianRiscv64.sh` | Debian 13, riscv64 |

The compilers run inside a container of the target architecture, so on a machine of
another architecture Docker needs QEMU emulation, and the build is much slower.


## Building on Windows (Cygwin)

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

The same scripts cross compile for Windows from Linux with
`TOOL_PREFIX=x86_64-w64-mingw32 ./build.sh` (needs the `mingw-w64` package).
`./buildWindowsCrosscompile.sh` does it in a Docker container; see its `--help`.
