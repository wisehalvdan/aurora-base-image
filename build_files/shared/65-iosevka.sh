#!/bin/bash
# Install the upstream desktop collection, including Iosevka Term and Fixed.

set -ouex pipefail

version=34.9.2
asset_name="SuperTTC-Iosevka-${version}.zip"
asset_sha256=045b208de2328b5d9c89b390bb1587a264b7697bc2288e486aca87d6ac92077a
license_sha256=4ba53c7c1cb39279aae5f8d7d22054c485c71169920e5a36ed098b115e2e3c5d
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

curl --fail --silent --show-error --location --retry 3 \
    --output "$work_dir/$asset_name" \
    "https://github.com/be5invis/Iosevka/releases/download/v${version}/${asset_name}"
curl --fail --silent --show-error --location --retry 3 \
    --output "$work_dir/LICENSE.md" \
    "https://raw.githubusercontent.com/be5invis/Iosevka/v${version}/LICENSE.md"
printf '%s  %s\n' "$asset_sha256" "$work_dir/$asset_name" \
    "$license_sha256" "$work_dir/LICENSE.md" | sha256sum --check -

font_dir=/usr/share/fonts/iosevka
# bsdtar is installed by 60-rustdesk.sh.
bsdtar -xOf "$work_dir/$asset_name" Iosevka.ttc | install -Dm644 /dev/stdin "$font_dir/Iosevka.ttc"
install -Dm644 "$work_dir/LICENSE.md" /usr/share/licenses/iosevka/LICENSE.md
fc-cache "$font_dir"
