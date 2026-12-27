#!/usr/bin/env bash

set -euo pipefail

repository_root="$(cd "$(dirname "$0")/.." && pwd -P)"

usenet_tag=usenet-ios-7aa1cabcf859a259
usenet_checksum=3dcd567695baa19464cdd2ea91311ccd037224da736431ef996b7d820f348651
usenet_root="${repository_root}/build/ios-dependencies/nuvio-usenet"
usenet_framework="${usenet_root}/NuvioUsenet.xcframework"

usenet_ready() {
    [[ -f "${usenet_root}/.usenet-version" \
        && "$(cat "${usenet_root}/.usenet-version")" == "${usenet_tag}" \
        && -f "${usenet_framework}/Info.plist" \
        && -f "${usenet_framework}/ios-arm64/libnuvio_usenet.a" \
        && -f "${usenet_framework}/ios-arm64/Headers/nuvio_usenet.h" \
        && -f "${usenet_framework}/ios-arm64_x86_64-simulator/libnuvio_usenet.a" \
        && -f "${usenet_framework}/ios-arm64_x86_64-simulator/Headers/nuvio_usenet.h" ]]
}

if usenet_ready; then
    exit 0
fi

temporary_directory="$(mktemp -d "${TMPDIR:-/tmp}/nuvio-ios-dependencies.XXXXXX")"
trap 'rm -rf "${temporary_directory}"' EXIT

if ! usenet_ready; then
    archive="${temporary_directory}/NuvioUsenet.xcframework.zip"
    curl --fail --location --retry 5 --retry-all-errors --silent --show-error \
        --output "${archive}" \
        "https://github.com/NuvioMedia/nuvio-usenet-engine/releases/download/${usenet_tag}/NuvioUsenet.xcframework.zip"

    actual_checksum="$(shasum -a 256 "${archive}" | awk '{print $1}')"
    if [[ "${actual_checksum}" != "${usenet_checksum}" ]]; then
        echo "Nuvio Usenet Apple package checksum mismatch." >&2
        exit 1
    fi

    extraction_root="${temporary_directory}/usenet-extracted"
    mkdir -p "${extraction_root}"
    unzip -q "${archive}" -d "${extraction_root}"
    source_framework="$(find "${extraction_root}" -type d -name NuvioUsenet.xcframework -print -quit)"
    if [[ -z "${source_framework}" \
        || ! -f "${source_framework}/ios-arm64/libnuvio_usenet.a" \
        || ! -f "${source_framework}/ios-arm64/Headers/nuvio_usenet.h" \
        || ! -f "${source_framework}/ios-arm64_x86_64-simulator/libnuvio_usenet.a" \
        || ! -f "${source_framework}/ios-arm64_x86_64-simulator/Headers/nuvio_usenet.h" ]]; then
        echo "Nuvio Usenet Apple package does not contain the required iOS slices." >&2
        exit 1
    fi

    mkdir -p "${usenet_root}"
    rm -rf "${usenet_framework}"
    ditto "${source_framework}" "${usenet_framework}"
    printf '%s\n' "${usenet_tag}" > "${usenet_root}/.usenet-version"
    echo "Prepared Nuvio Usenet ${usenet_tag} at ${usenet_framework}"
fi
