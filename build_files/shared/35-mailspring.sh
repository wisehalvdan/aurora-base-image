#!/bin/bash
# Native Mailspring for host MCP clients and local file attachments.

set -ouex pipefail

[[ "$(uname -m)" == x86_64 ]]

version=2.0.3
asset_name="mailspring-${version}-0.1.x86_64.rpm"
asset_sha256=0b9ab14d40adcd32216bcdcb9705f122db6da1b4ddf94f40b6c43899c5812ec3
work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT

curl --fail --silent --show-error --location --retry 3 \
    --output "$work_dir/$asset_name" \
    "https://github.com/Foundry376/Mailspring/releases/download/${version}/${asset_name}"
printf '%s  %s\n' "$asset_sha256" "$work_dir/$asset_name" | sha256sum --check -
dnf5 install -y "$work_dir/$asset_name"

# Check both MCP transports with the bundled Electron runtime, without a profile.
resources=/usr/share/mailspring/resources
test -x "$resources/app.asar.unpacked/mailsync"
ELECTRON_RUN_AS_NODE=1 /usr/bin/mailspring --check \
    "$resources/app.asar/internal_packages/mcp-server/lib/mcp-http-server.js"
ELECTRON_RUN_AS_NODE=1 /usr/bin/mailspring --check \
    "$resources/app.asar.unpacked/internal_packages/mcp-server/lib/mcp-stdio-bridge.js"
