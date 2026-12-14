 #!/bin/bash
 
set -x 
set -e


./scripts/buildSDL3.sh
./scripts/buildSDL2.sh
./scripts/buildZLib.sh
./scripts/buildLibPNG.sh

./scripts/buildBZip2.sh
./scripts/buildFreetype.sh
./scripts/buildFontConfig.sh

./scripts/buildPixman.sh
./scripts/buildCairo.sh
./scripts/buildHarfbuzz.sh

./scripts/buildOpenssl.sh
./scripts/buildLibssh2.sh
./scripts/buildLibgit2.sh

./scripts/buildLibarchive.sh

if [ $OS_NAME = "Darwin" ]
then
  ./scripts/packageOSX.sh
fi