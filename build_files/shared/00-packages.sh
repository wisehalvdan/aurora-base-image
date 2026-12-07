#!/bin/bash
# Plain packages from Fedora / RPMFusion repos, shared by every image.

set -ouex pipefail

dnf5 install -y \
    gh \
    glab \
    tmux \
    ripgrep \
    fd-find \
    tio

systemctl enable podman.socket
systemctl --global enable aurora-brew-bundle.service
