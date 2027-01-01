#!/bin/bash
# Builds DScribe.app (universal arm64+x86_64, ad-hoc signed) next to this script.
set -euo pipefail
cd "$(dirname "$0")"
VERSION="${VERSION:-1.0.0}"
APP=DScribe.app
rm -rf "$APP"; mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
# TinyASR (offline mode), pinned. Needs Rust: https://rustup.rs
TINYASR_COMMIT=82df8aaa266baacd80f54f80459028dd24e55b31
if [ "$(git -C .tinyasr rev-parse HEAD 2>/dev/null)" != "$TINYASR_COMMIT" ]; then
  rm -rf .tinyasr; git init -q .tinyasr
  git -C .tinyasr fetch -q --depth 1 https://github.com/dkaraush/tinyasr "$TINYASR_COMMIT"
  git -C .tinyasr checkout -q FETCH_HEAD
fi
rustup target add aarch64-apple-darwin x86_64-apple-darwin
for arch in arm64 x86_64; do
  rust=${arch/arm64/aarch64}-apple-darwin
  (cd .tinyasr && MACOSX_DEPLOYMENT_TARGET=13.0 cargo build -q --release --features c-api --target "$rust")
  swiftc -O -target ${arch}-apple-macos13.0 -import-objc-header Sources/Bridge.h -Xcc -I.tinyasr/include \
    -o ".build-$arch" Sources/main.swift ".tinyasr/target/$rust/release/libtinyasr.a" 2>&1 | grep -E "error|ld:|Undefined" || true
done
lipo -create .build-arm64 .build-x86_64 -output "$APP/Contents/MacOS/DScribe"
rm -f .build-arm64 .build-x86_64
cp assets/DScribe.icns "$APP/Contents/Resources/"
cat > "$APP/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>DScribe</string>
<key>CFBundleDisplayName</key><string>DScribe</string>
<key>CFBundleIdentifier</key><string>fun.buildverse.dscribe</string>
<key>CFBundleExecutable</key><string>DScribe</string>
<key>CFBundleIconFile</key><string>DScribe</string>
<key>CFBundleVersion</key><string>${VERSION}</string>
<key>CFBundleShortVersionString</key><string>${VERSION}</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>NSMicrophoneUsageDescription</key><string>DScribe records your voice while you hold the dictation key.</string>
</dict></plist>
PL
# SIGN_IDENTITY: a stable (e.g. self-signed) code-signing identity. With ad-hoc signing ("-") macOS ties
# Accessibility/Microphone grants to the exact binary hash, so every update would silently lose them.
# A Developer ID identity also gets the hardened runtime and a secure timestamp, which notarization requires;
# the hardened runtime blocks the microphone unless the entitlement is present.
HARDENED=()
case "${SIGN_IDENTITY:-}" in "Developer ID"*) HARDENED=(--options runtime --timestamp --entitlements assets/DScribe.entitlements);; esac
codesign --force --sign "${SIGN_IDENTITY:--}" ${KEYCHAIN:+--keychain "$KEYCHAIN"} ${HARDENED[@]+"${HARDENED[@]}"} "$APP"
echo "Built $PWD/$APP ($(lipo -archs "$APP/Contents/MacOS/DScribe"))"
