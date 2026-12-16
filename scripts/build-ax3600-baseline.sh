#!/usr/bin/env bash
set -Eeuo pipefail

readonly UPSTREAM_URL="https://github.com/chenxin527/uboot-qsdk12.5-build.git"
readonly UPSTREAM_COMMIT="9ce315735ac88fd0a7c7697bc527a8616ed0a972"
readonly WORK_ROOT="${RUNNER_TEMP:-/tmp}/ax3600-uboot-baseline"
readonly LOG_PATH="${GITHUB_WORKSPACE:-$PWD}/ax3600-baseline-build.log"

rm -rf "$WORK_ROOT"
git clone --depth 1 --branch main "$UPSTREAM_URL" "$WORK_ROOT"
actual_commit="$(git -C "$WORK_ROOT" rev-parse HEAD)"
if [[ "$actual_commit" != "$UPSTREAM_COMMIT" ]]; then
    echo "Pinned upstream mismatch: expected $UPSTREAM_COMMIT, got $actual_commit" >&2
    exit 1
fi

cd "$WORK_ROOT"
sudo ./build.sh install_deps
./build.sh check_deps

set +e
./build.sh build xiaomi_ax3600 2>&1 | tee "$LOG_PATH"
build_status=${PIPESTATUS[0]}
set -e
if [[ "$build_status" -ne 0 ]]; then
    exit "$build_status"
fi

if ! find bin -type f -name '*.bin' -print -quit | grep -q .; then
    echo "Build reported success but no AX3600 .bin artifact was produced." >&2
    exit 1
fi

echo "AX3600 baseline build completed."
echo "The generated firmware image is intentionally not copied or published."
echo "This is an upstream baseline compile test, not an AX3600 recovery release."

# Keep only logs in the workflow artifact. Never publish a binary from this
# baseline-only job as a flashable image.
find bin -type f -name '*.bin' -delete
find bin -type f -name '*.zip' -delete
