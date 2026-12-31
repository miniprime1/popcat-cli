#!/bin/sh
set -eu
umask 022

mode=${1:-release}
version=${2:?provide a version, e.g. 1.0.0}
case "$mode" in
    deb|zip|release) ;;
    *) echo "Expected deb, zip or release" >&2; exit 2 ;;
esac
case "$version" in
    [!0-9]*|*[!0-9A-Za-z.+~-]*) echo "Invalid version" >&2; exit 2 ;;
esac

mkdir -p dist
out=$PWD/dist
stage=$(mktemp -d "$out/.packaging.XXXXXX")
trap 'rm -rf "$stage"' EXIT
trap 'exit 1' INT TERM HUP
bundle=$stage/popcat-cli-$version

build_deb() {
    arch=$1
    binary=$2
    root=$stage/deb-$arch
    install -d "$root/DEBIAN" "$root/usr/bin" "$root/usr/share/doc/popcat-cli"
    install -m 755 "$binary" "$root/usr/bin/popcat"
    install -m 644 license.txt "$root/usr/share/doc/popcat-cli/copyright"
    cat > "$root/DEBIAN/control" <<EOF
Package: popcat-cli
Version: $version
Section: games
Priority: optional
Architecture: $arch
Maintainer: Kyumin Nam <64111105+miniprime1@users.noreply.github.com>
Depends: libc6 (>= 2.17), ncurses-bin
Homepage: https://github.com/miniprime1/popcat-cli
Description: animated ASCII cat for the terminal
 Run popcat to play the animation and press Ctrl+C to stop.
EOF
    package=$stage/popcat-cli_${version}_$arch.deb
    dpkg-deb --root-owner-group -Zxz --build "$root" "$package"
    test "$(dpkg-deb -f "$package" Architecture)" = "$arch"
}

# Share the exact same Linux executables between the ZIP and the packages.
for cpu in x86_64 arm64; do
    case "$cpu" in
        x86_64) target=x86_64; deb_arch=amd64 ;;
        arm64)  target=aarch64; deb_arch=arm64 ;;
    esac
    mkdir -p "$bundle/linux/$cpu"
    zig cc -target "$target-linux-gnu.2.17" -Os -s -fPIE -pie main.c -o "$bundle/linux/$cpu/popcat"
    if [ "$mode" != zip ]; then
        build_deb "$deb_arch" "$bundle/linux/$cpu/popcat"
    fi
done

if [ "$mode" != deb ]; then
    mkdir -p "$bundle/macos"
    clang -Os -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 main.c -o "$bundle/macos/popcat"
    lipo "$bundle/macos/popcat" -verify_arch arm64
    lipo "$bundle/macos/popcat" -verify_arch x86_64
    codesign -f -s - --timestamp=none "$bundle/macos/popcat"
    codesign --verify --strict --all-architectures "$bundle/macos/popcat"

    for cpu in x86 x86_64 arm64; do
        target=$cpu
        if [ "$cpu" = arm64 ]; then target=aarch64; fi
        mkdir -p "$bundle/windows/$cpu"
        zig cc -target "$target-windows-gnu" -Os -s main.c -o "$bundle/windows/$cpu/popcat.exe"
    done
    cp readme.md license.txt "$bundle/"
    (cd "$stage" && zip -XqT "popcat-cli-$version-executables.zip" \
        "popcat-cli-$version"/linux/*/popcat "popcat-cli-$version"/macos/popcat \
        "popcat-cli-$version"/windows/*/popcat.exe "popcat-cli-$version"/*.md "popcat-cli-$version"/*.txt)
fi

for asset in "$stage"/*.deb "$stage"/*.zip; do
    if [ -f "$asset" ]; then
        mv "$asset" "$out/"
        echo "Built dist/${asset##*/}"
    fi
done
