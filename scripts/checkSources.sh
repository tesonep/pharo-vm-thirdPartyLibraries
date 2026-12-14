#!/usr/bin/env bash
#
# Checks that the source tarballs for every project defined in versions.inc
# exist on files.pharo.org. Only a HEAD request is made: nothing is downloaded.
#
# The URL of each project is taken from its build script (scripts/build*.sh),
# so the check stays in sync with what the build actually downloads.
#
# Exit code: 0 if every source exists, 1 otherwise.

set -u

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SCRIPTS_DIR="$ROOT_DIR/scripts"

source "$ROOT_DIR/versions.inc"

if [ -t 1 ]; then
	GREEN=$'\033[32m'; RED=$'\033[31m'; YELLOW=$'\033[33m'; RESET=$'\033[0m'
else
	GREEN=""; RED=""; YELLOW=""; RESET=""
fi

# Prints the files.pharo.org URL used by a build script, with the variables expanded.
function urlForScript(){
	local script=$1
	local SRC_DIR=""

	# Some scripts define SRC_DIR and use it in the URL.
	local srcDirLine
	srcDirLine=$(grep -E '^[[:space:]]*SRC_DIR=' "$script" | head -1)
	if [ -n "$srcDirLine" ]; then
		eval "$srcDirLine"
	fi

	local rawUrl
	rawUrl=$(grep -oE 'https://files\.pharo\.org/[^ "]+' "$script" | head -1)
	if [ -n "$rawUrl" ]; then
		eval "echo \"$rawUrl\""
	fi
}

failed=0
missing=()

# One line per VARIABLE_VERSION defined in versions.inc
for versionVar in $(grep -oE '^[A-Z0-9_]+_VERSION' "$ROOT_DIR/versions.inc"); do
	version=${!versionVar}

	# The build script that uses this version variable
	script=$(grep -lE "\\\$\{?$versionVar\b" "$SCRIPTS_DIR"/build*.sh | head -1)

	if [ -z "$script" ]; then
		printf "%-20s %-10s ${YELLOW}SKIP${RESET}  no build script uses %s\n" "$versionVar" "$version" "$versionVar"
		continue
	fi

	url=$(urlForScript "$script")

	if [ -z "$url" ]; then
		printf "%-20s %-10s ${YELLOW}SKIP${RESET}  %s does not download from files.pharo.org\n" "$versionVar" "$version" "$(basename "$script")"
		continue
	fi

	# HEAD request only (-I), following redirects; we only want the status code.
	status=$(curl -sIL -o /dev/null -w '%{http_code}' --max-time 30 "$url")

	if [ "$status" = "200" ]; then
		printf "%-20s %-10s ${GREEN}OK${RESET}    %s\n" "$versionVar" "$version" "$url"
	else
		printf "%-20s %-10s ${RED}FAIL${RESET}  %s (HTTP %s)\n" "$versionVar" "$version" "$url" "$status"
		failed=1
		missing+=("$url")
	fi
done

echo
if [ $failed -eq 0 ]; then
	echo "${GREEN}All sources are available on files.pharo.org${RESET}"
else
	echo "${RED}Missing sources:${RESET}"
	printf '  %s\n' "${missing[@]}"
fi

exit $failed
