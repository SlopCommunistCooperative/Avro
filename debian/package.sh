#!/usr/bin/env bash
# Run from the repository root with the native Avro and TDLib build outputs.
set -euo pipefail
umask 022

version=$(dpkg-parsechangelog -S Version)
arch=$(dpkg --print-architecture)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
pkg=$tmp/avro
app=dev.turbinebmw.Avro
doc=$pkg/usr/share/doc/avro

install -D -m755 target/release/avro "$pkg/usr/bin/avro"
install -D -m644 tdlib/libtdjson.so "$pkg/usr/lib/avro/libtdjson.so"
install -D -m644 "data/$app.desktop" "$pkg/usr/share/applications/$app.desktop"
for size in 16 32 48 64 128 256 512; do
    install -D -m644 "data/icons/avro-$size.png" \
        "$pkg/usr/share/icons/hicolor/${size}x${size}/apps/$app.png"
done
install -D -m644 "data/icons/$app.svg" "$pkg/usr/share/icons/hicolor/scalable/apps/$app.svg"
install -d "$doc" "$pkg/DEBIAN" dist
cat debian/copyright tdlib/revision tdlib/LICENSE_1_0.txt > "$doc/copyright"
gzip -9nc debian/changelog > "$doc/changelog.Debian.gz"

# TDLib is loaded with dlopen, so scan both ELFs for runtime dependencies.
dpkg-shlibdeps -T"$tmp/substvars" "$pkg/usr/bin/avro" "$pkg/usr/lib/avro/libtdjson.so"
dpkg-gencontrol -P"$pkg" -T"$tmp/substvars" -f"$tmp/files"
dpkg-deb --root-owner-group --build "$pkg" "dist/avro_${version}_${arch}.deb"
