#!/usr/bin/env bash
set -Eeuo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
edition="${1:-}"

case "$edition" in
    golden)
        edition_title="Golden"
        edition_upper="GOLDEN"
        edition_packages="$repo_root/live/packages/golden.list"
        ;;
    diamond)
        edition_title="Diamond"
        edition_upper="DIAMOND"
        edition_packages="$repo_root/live/packages/diamond.list"
        ;;
    *)
        printf 'Usage: %s {golden|diamond}\n' "$0" >&2
        exit 2
        ;;
esac

if [[ "$EUID" -ne 0 ]]; then
    printf 'Run this build with root privileges (for example: sudo bash %s %s).\n' "$0" "$edition" >&2
    exit 1
fi

for tool in lb debootstrap mksquashfs xorriso; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf 'Missing build dependency: %s\n' "$tool" >&2
        exit 1
    fi
done

work_dir="$repo_root/build/work-$edition"
output_dir="$repo_root/build/$edition"

rm -rf -- "$work_dir" "$output_dir"
mkdir -p \
    "$work_dir/config/package-lists" \
    "$work_dir/config/includes.chroot/etc" \
    "$work_dir/config/includes.chroot/usr/share/backgrounds"
cp -a "$repo_root/live/config/." "$work_dir/config/"
cp "$edition_packages" "$work_dir/config/package-lists/carlinho-edition.list.chroot"
cp "$repo_root/wallpaper.jpg" \
    "$work_dir/config/includes.chroot/usr/share/backgrounds/carlinho-os.jpg"
printf '%s\n' "$edition_title" \
    > "$work_dir/config/includes.chroot/etc/carlinho-edition"
chmod +x "$work_dir/config/hooks/live/0100-carlinho-branding.hook.chroot"

cd "$work_dir"
lb config \
    --ignore-system-defaults \
    --mode debian \
    --distribution trixie \
    --architecture amd64 \
    --binary-image iso-hybrid \
    --mirror-bootstrap https://deb.debian.org/debian \
    --mirror-chroot https://deb.debian.org/debian \
    --mirror-chroot-security https://security.debian.org/debian-security \
    --mirror-binary https://deb.debian.org/debian \
    --mirror-binary-security https://security.debian.org/debian-security \
    --keyring-packages debian-archive-keyring \
    --linux-packages none \
    --initsystem systemd \
    --security false \
    --archive-areas "main contrib non-free non-free-firmware" \
    --bootappend-live "boot=live components username=carlinho hostname=carlinho persistence persistence-label=CARLINHO locales=pt_BR.UTF-8 keyboard-layouts=br console=tty0 console=ttyS0,115200n8 systemd.show_status=1" \
    --debian-installer none \
    --firmware-chroot true \
    --checksums sha256 \
    --iso-application "CarlinhoOS $edition_title" \
    --iso-publisher "CarlinhoOS" \
    --iso-volume "CARLINHO_$edition_upper"
lb build

image="$work_dir/live-image-amd64.hybrid.iso"
if [[ ! -s "$image" ]]; then
    printf 'The live-build process finished without producing %s\n' "$image" >&2
    exit 1
fi

mkdir -p "$output_dir"
output_image="$output_dir/CarlinhoOS-$edition-amd64.iso"
mv "$image" "$output_image"
(cd "$output_dir" && sha256sum "$(basename "$output_image")" > "$(basename "$output_image").sha256")
printf 'Created %s\n' "$output_image"
