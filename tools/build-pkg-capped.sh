#!/bin/sh
# Runs `make package` inside a tightly capped systemd user unit
# (`ambrosia-pkg-build.service`) so compilation and linking never starve or
# freeze the host: -j2 compile, 1 link at a time (in PKGBUILD), 5 GiB RAM cap,
# zero swap thrash, and OOMPolicy=kill so the unit dies cleanly on memory spike.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
systemctl --user reset-failed ambrosia-pkg-build.service 2>/dev/null || true
exec systemd-run --user \
    --unit=ambrosia-pkg-build \
    --working-directory="$root" \
    -p MemoryMax=5G \
    -p MemorySwapMax=0 \
    -p OOMPolicy=kill \
    -p Nice=15 \
    -p IOSchedulingClass=idle \
    -E CMAKE_BUILD_PARALLEL_LEVEL=2 \
    -E MAKEFLAGS=-j2 \
    make package
