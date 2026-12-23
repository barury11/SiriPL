#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
release=$(cat VERSION)
[[ "$release" =~ ^[0-9]+\.[0-9]+\.[0-9]+-alpha\.[0-9]+$ ]]
debver=${release/-/\~}
binary=build/SiriPL.dylib
test -s "$binary"
mkdir -p dist
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
for scheme in rootless rootful; do
    arch=iphoneos-arm64
    prefix=var/jb/
    if [[ "$scheme" == rootful ]]; then arch=iphoneos-arm; prefix=; fi
    root="$stage/$scheme"
    libdir="${prefix}Library/MobileSubstrate/DynamicLibraries"
    install -d -m 0755 "$root/DEBIAN" "$root/$libdir"
    install -m 0755 "$binary" "$root/$libdir/SiriPL.dylib"
    install -m 0644 packaging/SiriPL.plist "$root/$libdir/SiriPL.plist"
    cat > "$root/DEBIAN/control" <<CONTROL
Package: pl.siripl.language
Name: SiriPL
Version: $debver
Architecture: $arch
Maintainer: SiriPL <barury11@users.noreply.github.com>
Section: Tweaks
Depends: firmware (>= 15.0), firmware (<< 16.0), mobilesubstrate
Homepage: https://github.com/barury11/SiriPL
Description: Polska opcja języka Siri i integracja systemowego głosu Zosia w iOS 15.
CONTROL
    out="dist/SiriPL-$release-$scheme.deb"
    dpkg-deb --root-owner-group -Zgzip --build "$root" "$out"
    test "$(dpkg-deb -f "$out" Architecture)" = "$arch"
    test "$(dpkg-deb -f "$out" Version)" = "$debver"
    unpacked="$stage/check-$scheme"
    dpkg-deb -x "$out" "$unpacked"
    cmp "$binary" "$unpacked/$libdir/SiriPL.dylib"
    cmp packaging/SiriPL.plist "$unpacked/$libdir/SiriPL.plist"
    test "$(find "$unpacked" -type f | wc -l)" -eq 2
done
(cd dist && sha256sum "SiriPL-$release-rootless.deb" "SiriPL-$release-rootful.deb" > SHA256SUMS)
