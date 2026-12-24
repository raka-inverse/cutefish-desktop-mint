#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
list=()
for f in packages/*.deb; do
 p=$(dpkg-deb -f "$f" Package)
 if [[ $(dpkg-query -W -f='${Version}' "$p" 2>/dev/null || true) == "$(dpkg-deb -f "$f" Version)" ]]; then list+=("$p"); fi
done
(( ${#list[@]} )) || exit 0
sim=$(LC_ALL=C apt-get --simulate remove "${list[@]}")
echo "$sim"
while read -r name; do [[ " ${list[*]} " == *" $name "* ]] || exit 1; done < <(awk '/^Remv /{print $2}' <<< "$sim")
sudo apt-get remove "${list[@]}"
