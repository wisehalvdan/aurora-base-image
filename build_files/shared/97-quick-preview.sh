#!/bin/bash
# Quick file preview in Dolphin with Space, using GNOME Sushi. The Flatpak
# itself comes from the preinstall list; this wires up the shortcut seed.

set -ouex pipefail

sh -n /usr/bin/dolphin-quick-preview
xmllint --noout /usr/share/aurora-base-image/dolphinui.rc
systemctl --global enable aurora-dolphin-quick-preview.service
