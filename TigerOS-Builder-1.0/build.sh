#!/usr/bin/env bash
set -euo pipefail
ARCH=${1:-amd64}
case "$ARCH" in amd64|i386) ;; *) echo 'Use amd64 ou i386'; exit 1;; esac
if [[ $EUID != 0 ]]; then echo 'Execute com sudo'; exit 1; fi
BASE=$(cd "$(dirname "$0")" && pwd)
WORK="$BASE/build-$ARCH"
if [[ -e "$WORK" ]]; then echo "Diretório já existe: $WORK. Renomeie-o antes de reconstruir."; exit 1; fi
apt-get update
apt-get install -y live-build debootstrap xorriso squashfs-tools isolinux syslinux-common grub-efi-amd64-bin grub-pc-bin mtools dosfstools
mkdir "$WORK"; cd "$WORK"
FLAVOUR=amd64; [[ "$ARCH" == i386 ]] && FLAVOUR=686-pae
lb config --distribution bookworm --architectures "$ARCH" --linux-flavours "$FLAVOUR" --binary-images iso-hybrid --bootloaders "syslinux grub-efi" --archive-areas 'main contrib non-free non-free-firmware' --debian-installer live --debian-installer-gui false --apt-recommends false --bootappend-live 'boot=live components hostname=tigeros username=tiger locales=pt_BR.UTF-8 keyboard-layouts=br' --iso-application 'TigerOS Light' --iso-volume 'TIGEROS'
mkdir -p config/package-lists
cp "$BASE/packages.list.chroot" config/package-lists/
cp -a "$BASE/includes/." config/includes.chroot/
mkdir -p config/hooks/live
cp "$BASE"/hooks/*.hook.chroot config/hooks/live/
lb build
ISO=$(find . -maxdepth 1 -name '*.iso' -print -quit)
[[ -n "$ISO" ]]
cp "$ISO" "$BASE/TigerOS-Light-$ARCH.iso"
sha256sum "$BASE/TigerOS-Light-$ARCH.iso"
