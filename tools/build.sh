#!/bin/sh
# Builds the three files the page boots from, out of the stock Tiny Core Linux 11.0 CD and overlay/.
#
#   vendor/vmlinuz    the kernel, unchanged
#   vendor/initrd.gz  the stock root file system (core.gz) with overlay/ appended as a second cpio archive;
#                     the kernel unpacks both, so files in overlay/ add to or replace the stock ones
#   vendor/cde.iso    a data CD with only the cde/ folder (the X desktop extensions), without the boot loader
#
# Needs only what macOS ships (bsdtar, gzip, curl). Run from anywhere: sh tools/build.sh
set -eu
cd "$(dirname "$0")/.."
ISO=.cache/TinyCore-11.0.iso
mkdir -p .cache vendor
[ -f "$ISO" ] || curl -fL -o "$ISO" https://i.copy.sh/TinyCore-11.0.iso

WORK=$(mktemp -d)
trap 'chmod -R u+w "$WORK"; rm -rf "$WORK"' EXIT
bsdtar -xf "$ISO" -C "$WORK"
chmod -R u+rwX "$WORK"

cp "$WORK/boot/vmlinuz" vendor/vmlinuz

# Only new directories and the files themselves go in the archive. Directories that the stock system already has
# (etc, etc/skel, opt) are left out on purpose, so their owner and mode stay as Tiny Core set them.
( cd overlay && bsdtar --format newc --uid 0 --gid 0 -n -cf - \
    opt/ramux opt/ramux/logo.png etc/motd etc/skel/.setbackground etc/skel/.profile ) | gzip -9n > "$WORK/overlay.gz"
cat "$WORK/boot/core.gz" "$WORK/overlay.gz" > vendor/initrd.gz

( cd "$WORK" && bsdtar --format iso9660 --uid 0 --gid 0 -cf - cde ) > vendor/cde.iso

ls -l vendor/vmlinuz vendor/initrd.gz vendor/cde.iso
