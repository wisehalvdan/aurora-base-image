#!/bin/bash
# Ardia browser - https://ardia.dev/docs/linux

set -ouex pipefail

# Install from the signed upstream stable repository during the image build
# only. Ardia updates arrive through image rebuilds, like the other packages.
cat > /etc/yum.repos.d/ardia-build.repo <<'REPO'
[ardia-build]
name=Ardia (image build)
baseurl=https://ardia.dev/rpm/stable/$basearch/
enabled=0
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://ardia.dev/rpm/ardia.asc
REPO

dnf5 install -y --refresh --enable-repo=ardia-build ardia
rm /etc/yum.repos.d/ardia-build.repo

# The package ships its own enabled repo file. Disable it so the installed
# system has no live third-party repo, as with the COPRs.
sed -i 's/^enabled=1$/enabled=0/' /etc/yum.repos.d/ardia.repo
grep -qx 'enabled=0' /etc/yum.repos.d/ardia.repo

# Fail the build if the browser or its directly linked libraries break.
test "$(cat /usr/lib/ardia/VERSION)" = "$(rpm -q --qf '%{VERSION}' ardia)"
dependencies="$(LD_LIBRARY_PATH=/usr/lib/ardia ldd /usr/lib/ardia/ardia)"
if [[ "$dependencies" == *"not found"* ]]; then
    echo "Missing Ardia dependency: ${dependencies}" >&2
    exit 1
fi
/usr/lib/ardia/ardia --version
