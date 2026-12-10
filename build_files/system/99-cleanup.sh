#!/bin/bash

set -euo pipefail

echo "Cleaning up kernel build dependencies..."
dnf5 remove -y \
	kernel-devel \
	kernel-devel-matched

dnf5 autoremove -y

# Include the final kernel, Plymouth plugins and fonts in the initramfs.
plymouth-set-default-theme -R srvb

echo "Cleaning package manager caches and temp files..."
dnf5 clean all

rm -rf /var/cache/dnf \
	/var/tmp/* \
	/tmp/*

# Only remove known build leftovers; /run also holds active bind mounts
# (e.g. resolv.conf, .containerenv) that must not be touched here.
# Podman's /run/libpod caches the build host's boot ID and breaks nested bootc installs.
rm -rf /run/containers /run/libpod /run/lock /run/user
