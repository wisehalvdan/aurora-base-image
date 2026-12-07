#!/bin/bash
# Opt-in Back + wheel pinch zoom for the MX Master 3 over Unifying.

set -ouex pipefail

dnf5 install -y python3-evdev python3-pyudev
/usr/bin/mx-master-pinch --help
udevadm verify /usr/lib/udev/rules.d/71-mx-master-pinch.rules
