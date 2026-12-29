#!/bin/bash
# Only for the Dell Latitude 5450 (aurora-dx).

set -ouex pipefail

# Irlume provides the Plasma settings module. Enrollment and PAM changes
# belong on the installed machine, after testing its RGB and IR cameras.
dnf5 -y copr enable archledger/irlume
dnf5 -y install irlume irlume-kcm irlume-selinux
dnf5 -y copr disable archledger/irlume
# The RPM writes an upgrade marker into the build container's /var.
rm -f /var/lib/irlume/.reconcile-timer-armed
systemctl enable irlumed.socket irlumed.service
irlume version

# The 0a5c:5865 reader needs the CV3+ plugin and the TOD build of libfprint.
# Pin the driver/firmware pair so a daily rebuild cannot change the firmware.
cv3plus_version=6.4.372_6.4.062.0
dnf5 -y copr enable grahamwhiteuk/libfprint-tod
dnf5 -y swap libfprint libfprint-tod
dnf5 -y install usbutils libfprint-tod-selinux "libfprint-2-tod1-broadcom-cv3plus-${cv3plus_version}"
dnf5 -y copr disable grahamwhiteuk/libfprint-tod

# Probing can flash the reader. Keep the plugin outside automatic discovery
# until explicitly enabled, and keep its matching firmware out of mutable /var.
driver_dir="/usr/lib64/libfprint-2/cv3plus-${cv3plus_version}"
install -d "${driver_dir}" /usr/share/aurora-base-image
mv /usr/lib64/libfprint-2/tod-1/libfprint-2-tod-1-broadcom-cv3plus.so "${driver_dir}/"
mv /var/lib/fprint/.broadcomCv3plusFW /usr/share/aurora-base-image/cv3plus-firmware
install -Dm644 /dev/stdin /usr/share/aurora-base-image/cv3plus.conf <<EOF
[Service]
Environment=FP_TOD_DRIVERS_DIR=${driver_dir}
TimeoutStartSec=5min
EOF
install -Dm755 /ctx/variants/enable-dell-fingerprint /usr/bin/enable-dell-fingerprint

bash -n /usr/bin/enable-dell-fingerprint
test -s /usr/share/aurora-base-image/cv3plus-firmware/bcm_cv_current_version.txt
rpm -q fprintd fprintd-pam
semodule -l | grep -x irlume
semodule -l | grep -x libfprint-tod
