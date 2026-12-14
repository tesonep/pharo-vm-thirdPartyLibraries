#!/bin/bash
 
set -x 
set -e


./scripts/buildSDL3.sh
./scripts/buildSDL2.sh
./scripts/buildZLib.sh
./scripts/buildLibPNG.sh

./scripts/buildBzip2.sh
./scripts/buildFreetype.sh
./scripts/buildFontConfig.sh

./scripts/buildPixman.sh
./scripts/buildCairo.sh
./scripts/buildHarfbuzz.sh

./scripts/buildOpenssl.sh
./scripts/buildLibssh2.sh
./scripts/buildLibgit2.sh

./scripts/buildLibarchive.sh

# Gives OS_NAME: Darwin, Linux, or Windows (Cygwin / MinGW toolchain)
source "$(dirname "${BASH_SOURCE[0]}")/common.inc"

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