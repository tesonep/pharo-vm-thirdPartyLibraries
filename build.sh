#!/bin/bash
 
set -x 
set -e


# Gives OS_NAME: Darwin, Linux, or Windows (Cygwin / MinGW toolchain)
source "$(dirname "${BASH_SOURCE[0]}")/common.inc"

./scripts/buildSDL3.sh
./scripts/buildSDL2.sh
./scripts/buildZLib.sh
./scripts/buildLibPNG.sh

./scripts/buildBzip2.sh
./scripts/buildFreetype.sh

# fontconfig needs expat: on Linux and macOS we use the one in the system
if [ "$OS_NAME" = "Windows" ]
then
  ./scripts/buildExpat.sh
fi
./scripts/buildFontConfig.sh

./scripts/buildPixman.sh
./scripts/buildCairo.sh
./scripts/buildHarfbuzz.sh

./scripts/buildOpenssl.sh
./scripts/buildLibssh2.sh
./scripts/buildLibgit2.sh

./scripts/buildLibarchive.sh

if [ "$OS_NAME" = "Darwin" ]
then
  ./scripts/packageOSX.sh
elif [ "$OS_NAME" = "Windows" ]
then
  ./scripts/packageWindows.sh
elif [ "$OS_NAME" = "Linux" ]
then
  ./scripts/packageLinux.sh
fi