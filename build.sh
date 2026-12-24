#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
test "$(id -u)" != 0
exec 9>build/lock
flock -n 9
export LC_ALL=C.UTF-8
mkdir -p packages/{dev,debug} build/done
trap 'rc=$?; echo "- $(date -Is) build exit $rc, tahap terakhir $(tail -1 logs/progress). Periksa logs/validated dan logs/simulation." >>STATUS.md' EXIT
if ! test -f logs/box-versions; then bash scripts/bootstrap >logs/bootstrap 2>&1; fi
(cd sources; sha256sum -c *.sha256) > logs/source-check
bash scripts/prepare
scripts/box bash scripts/pdfium >logs/pdfium-check 2>&1
export SOURCE_DATE_EPOCH=1798070400
dpkg-deb --root-owner-group -Zxz -z6 --build packaging/meta packages/
unset SOURCE_DATE_EPOCH
for i in icons wallpapers cutefish-toolkit cutefish-framework cutefish-core cutefish-compositor filemanager settings xdg-desktop-portal-cutefish qt-plugins cutefish-ghostty-vt terminal; do
 if test -f build/done/$i; then continue; fi
 echo "$(date -Is) $i" | tee -a logs/progress
 if test -f logs/$i.build; then mv logs/$i.build logs/$i.$(date +%s).build; fi
 if [ "$i" = cutefish-ghostty-vt ]; then
  scripts/box bash scripts/ghost >logs/$i.build 2>&1
 else
  scripts/box bash scripts/one "$i" >logs/$i.build 2>&1
  case $i in cutefish-toolkit|cutefish-framework) scripts/box dpkg -i packages/"$i"_*.deb >>logs/$i.build 2>&1;; esac
 fi
 touch build/done/$i
 echo "- $(date -Is) $i selesai." >> STATUS.md
 sha256sum packages/*.deb > SHA256SUMS
done
bash scripts/validate
