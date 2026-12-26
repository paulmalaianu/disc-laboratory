#!/bin/zsh
# Builds the LAME library used by Disc Laboratory (encoder only)
# from lame-4.0.tar.gz, for macOS 14 or later, Apple silicon and Intel.
# Needs Xcode's command line tools. Usage: zsh build.sh
# To use your own changes, put your archive in place of lame-4.0.tar.gz
# and run: SKIP_CHECK=1 zsh build.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SHA=3df5124d5ad3a98312ffd7ba6a9b36230e4f8a3e66d3ce0f425e336c32d216eb
[[ -n "${SKIP_CHECK:-}" ]] || echo "$SHA  $HERE/lame-4.0.tar.gz" | shasum -a 256 -c -
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"
for A in arm64 x86_64; do
  mkdir $A && tar -xzf "$HERE/lame-4.0.tar.gz" -C $A
  H=$([ $A = arm64 ] && echo aarch64-apple-darwin || echo x86_64-apple-darwin)
  ( cd $A/lame-4.0 && PKG_CONFIG=/usr/bin/true CC="xcrun clang -arch $A -mmacosx-version-min=14.0" CFLAGS="-O2" \
      ./configure --host=$H --disable-shared --enable-static --disable-decoder --disable-frontend --disable-dependency-tracking >/dev/null && make -j4 >/dev/null )
  xcrun clang -dynamiclib -arch $A -mmacosx-version-min=14.0 -o lib-$A.dylib \
      $(sed 's/^/-Wl,-u,/' "$HERE/exports.txt") $A/lame-4.0/libmp3lame/.libs/libmp3lame.a \
      -Wl,-dead_strip -exported_symbols_list "$HERE/exports.txt" -install_name @rpath/libmp3lame.0.dylib
done
lipo -create lib-arm64.dylib lib-x86_64.dylib -output "$HERE/libmp3lame.0.dylib"
echo "Done: $HERE/libmp3lame.0.dylib"
