#!/bin/bash
# Native MikroTik WinBox for Linux.

set -ouex pipefail

[[ "$(uname -m)" == x86_64 ]]

version=4.5
asset_sha256=5192817089eb91ac5d03edc68661b2603ef81f8098627ab4fd9425b6cc7546a2
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

dnf5 install -y \
    bsdtar \
    dbus-libs \
    fontconfig \
    libX11-xcb \
    libglvnd-egl \
    libglvnd-glx \
    libxkbcommon-x11 \
    xcb-util-cursor \
    xcb-util-image \
    xcb-util-keysyms \
    xcb-util-renderutil \
    xcb-util-wm

curl --fail --silent --show-error --location --retry 3 \
    --output "$work_dir/WinBox_Linux.zip" \
    "https://download.mikrotik.com/routeros/winbox/${version}/WinBox_Linux.zip"
printf '%s  %s\n' "$asset_sha256" "$work_dir/WinBox_Linux.zip" | sha256sum --check -
bsdtar -xf "$work_dir/WinBox_Linux.zip" -C "$work_dir" WinBox assets/img/winbox.png

install -Dm755 "$work_dir/WinBox" /usr/lib/winbox/WinBox
install -Dm644 "$work_dir/assets/img/winbox.png" /usr/lib/winbox/assets/img/winbox.png
ln -s ../lib/winbox/WinBox /usr/bin/winbox

dependencies="$(ldd /usr/bin/winbox)"
if [[ "$dependencies" == *"not found"* ]]; then
    echo "Missing WinBox dependency: ${dependencies}" >&2
    exit 1
fi
