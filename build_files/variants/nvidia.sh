#!/bin/bash
# Only for the RTX 3090 desktop image (aurora-dx-nvidia-open).
# NVIDIA drivers, CUDA container toolkit etc. already come from the base image.

set -ouex pipefail

install -Dm644 /dev/stdin /usr/lib/NetworkManager/conf.d/90-wake-on-lan.conf <<'EOF'
[connection.wake-on-lan]
match-device=type:ethernet
# 64 (0x40) enables wake on magic packets only.
ethernet.wake-on-lan=64
EOF
