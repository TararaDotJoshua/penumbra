#!/usr/bin/env bash
# Build the minimal Umbra Probing app into an unsigned arm64e IPA.
# Usage: ./build.sh
# Overrides: SDK=iphoneos ARCHS=arm64e IPHONEOS_DEPLOYMENT_TARGET=16.0 CONFIG=Release
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

SDK="${SDK:-iphoneos}"
ARCHS="${ARCHS:-arm64e}"
MIN="${IPHONEOS_DEPLOYMENT_TARGET:-16.0}"
CONFIG="${CONFIG:-Release}"
APP_NAME="UmbraProbing"
BUILD="$ROOT/build"
OBJ="$BUILD/obj"
APP="$BUILD/$APP_NAME.app"
IPA="$BUILD/$APP_NAME.ipa"
SDK_PATH="$(xcrun --sdk "$SDK" --show-sdk-path)"

if [ "$CONFIG" = "Debug" ]; then OPT="-O0 -g"; else OPT="-O2"; fi

INC=(
  -I"Cyanide"
  -I"Cyanide/kexploit"
  -I"Cyanide/terminus/sources/krw"
  -I"Cyanide/terminus/sources/kaslr"
  -I"Cyanide/terminus/third_party/libgrabkernel2/include"
  -I"Cyanide/terminus/third_party/partial/include"
)

CFLAGS=(-arch "$ARCHS" -miphoneos-version-min="$MIN" -fobjc-arc $OPT -isysroot "$SDK_PATH" "${INC[@]}" -Wno-everything)
LDFLAGS=(-arch "$ARCHS" -miphoneos-version-min="$MIN" -isysroot "$SDK_PATH"
         -framework Foundation -framework UIKit -lcompression -lz)

rm -rf "$OBJ" "$APP" "$BUILD/ipa-stage"
mkdir -p "$OBJ" "$APP"

echo "==> compiling for $ARCHS (iOS >= $MIN, $CONFIG)"
OBJECTS=()
while IFS= read -r -d '' file; do
    rel="${file#Cyanide/}"
    obj="$OBJ/${rel//\//_}.o"
    echo "    $rel"
    xcrun --sdk "$SDK" clang "${CFLAGS[@]}" -c "$file" -o "$obj"
    OBJECTS+=("$obj")
done < <(find Cyanide -type f \( -name '*.m' -o -name '*.c' \) -print0 | sort -z)

echo "==> linking"
xcrun --sdk "$SDK" clang "${LDFLAGS[@]}" "${OBJECTS[@]}" -o "$APP/$APP_NAME"

echo "==> bundling"
cp "Cyanide/Info.plist" "$APP/Info.plist"
cp Cyanide/terminus/resources/*.hwx "$APP/"
cp Cyanide/terminus/device_profiles/iphone17,3-24a446.json "$APP/"
cp Cyanide/terminus/LICENSE.txt "$APP/Terminus-LICENSE.txt"

STAGE="$BUILD/ipa-stage"
mkdir -p "$STAGE/Payload"
cp -R "$APP" "$STAGE/Payload/"
rm -f "$IPA"
( cd "$STAGE" && zip -qry "$IPA" Payload )
rm -rf "$STAGE"
echo "==> wrote $IPA"
ls -lh "$IPA"
