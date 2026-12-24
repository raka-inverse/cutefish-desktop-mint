#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
sha256sum -c logs/validated
sha256sum -c SHA256SUMS
diff <(awk '{print $2}' SHA256SUMS) <(printf '%s\n' packages/*.deb)
apt-get --simulate --no-remove install ./packages/*.deb
sudo apt-get --no-remove install ./packages/*.deb
