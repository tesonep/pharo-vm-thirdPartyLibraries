#!/bin/bash
#
# Adds a suffix to the names of the zip files in a directory, keeping the extension.
# Files that already have the suffix are left as they are.
#
# Usage:
#   ./scripts/addZipSuffix.sh DIRECTORY SUFFIX
#
# Example: cairo-1.18.6.zip is renamed to cairo-1.18.6-20261215.zip with
#   ./scripts/addZipSuffix.sh build/packages 20261215
#
# Existing files are never overwritten: they are reported and the exit code is 1.

set -e

if [ $# -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then
	echo "Usage: $0 DIRECTORY SUFFIX" >&2
	exit 1
fi

DIRECTORY=${1%/}
SUFFIX=$2

if [ ! -d "$DIRECTORY" ]; then
	echo "Not a directory: $DIRECTORY" >&2
	exit 1
fi

if [[ "$SUFFIX" == */* ]]; then
	echo "The suffix cannot contain '/': $SUFFIX" >&2
	exit 1
fi

failed=0

shopt -s nullglob
for file in "$DIRECTORY"/*.zip; do
	name=$(basename "$file" .zip)

	if [[ "$name" == *-"$SUFFIX" ]]; then
		echo "$name.zip already has the suffix"
		continue
	fi

	newName=$name-$SUFFIX.zip
	if [ -e "$DIRECTORY/$newName" ]; then
		echo "$name.zip not renamed: $newName already exists" >&2
		failed=1
		continue
	fi

	mv -- "$file" "$DIRECTORY/$newName"
	echo "$name.zip -> $newName"
done

exit $failed
