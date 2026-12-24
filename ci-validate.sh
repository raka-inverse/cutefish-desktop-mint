#!/usr/bin/env bash
set -euo pipefail

cd /workspace

export LC_ALL=C

mkdir -p logs

echo "=== Cutefish Package Validation ==="

echo "=== Checking generated packages ==="

if ! compgen -G "packages/*.deb" > /dev/null; then
    echo "ERROR: No DEB packages found"
    exit 1
fi

echo "=== Verifying SHA256 checksums ==="

sha256sum -c SHA256SUMS

echo "=== Auditing package metadata ==="

python3 scripts/audit.py 2>&1 | tee logs/audit

echo "=== Checking ELF compatibility ==="

bash scripts/elf 2>&1 | tee logs/elf

if grep -Eq 'not found|undefined symbol' logs/elf; then
    echo "ERROR: Missing library or undefined symbol"
    exit 1
fi

if grep -Eq 'REVIEW-ISA|ISA needed:.*x86-64-v[34]' logs/elf; then
    echo "::warning::CPU compatibility requires runtime testing"
    grep -E 'REVIEW-ISA|ISA needed:' logs/elf > logs/cpu-review.log
fi

echo "=== Simulating APT installation ==="

apt-get --simulate --no-remove \
    install ./packages/*.deb \
    2>&1 | tee logs/simulation

if grep -Eq \
    'DOWNGRADED|^Remv |^Inst (cutefish-dm|cutefish-release|cutefish-computer-use|cutefish-plymouth-theme) ' \
    logs/simulation; then

    echo "ERROR: Unexpected package transaction detected"
    exit 1
fi

echo "=== Generating package manifest ==="

for package in packages/*.deb; do
    dpkg-deb -f "$package" Package Version Architecture
done | tee logs/manifest

echo "=== Final checksum validation ==="

sha256sum -c SHA256SUMS

sha256sum SHA256SUMS > logs/validated

echo "========================================"
echo "Cutefish package validation completed"
echo "Target: Linux Mint 27 / Ubuntu 26.04"
echo "Architecture: AMD64"
echo "========================================"

ls -lh packages/*.deb
