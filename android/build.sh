#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
SDK_DIR="${ANDROID_HOME:-/opt/android-sdk}"
BUILD_TOOLS="$SDK_DIR/build-tools/35.0.0"
ANDROID_JAR="$SDK_DIR/platforms/android-35/android.jar"
OUT_DIR="$PROJECT_DIR/build"
GEN_DIR="$OUT_DIR/gen"
OBJ_DIR="$OUT_DIR/obj"
DEX_DIR="$OUT_DIR/dex"
APK_UNALIGNED="$OUT_DIR/MonochromeChess-unaligned.apk"
APK_ALIGNED="$OUT_DIR/MonochromeChess-aligned.apk"
APK_SIGNED="$OUT_DIR/MonochromeChess.apk"
KEYSTORE="$OUT_DIR/release.keystore"

rm -rf "$GEN_DIR" "$OBJ_DIR" "$DEX_DIR" "$APK_UNALIGNED" "$APK_ALIGNED" "$APK_SIGNED"
mkdir -p "$GEN_DIR" "$OBJ_DIR" "$DEX_DIR"

echo "1) Compiling Android resources with aapt2..."
"$BUILD_TOOLS/aapt2" compile --dir "$PROJECT_DIR/res" -o "$OUT_DIR/res.zip"

echo "2) Linking resources, manifest, and offline assets..."
"$BUILD_TOOLS/aapt2" link \
  -o "$APK_UNALIGNED" \
  -I "$ANDROID_JAR" \
  --manifest "$PROJECT_DIR/AndroidManifest.xml" \
  --java "$GEN_DIR" \
  -A "$PROJECT_DIR/assets" \
  --auto-add-overlay \
  "$OUT_DIR/res.zip"

echo "3) Compiling Java sources..."
javac --release 11 -cp "$ANDROID_JAR" -d "$OBJ_DIR" \
  "$GEN_DIR/com/monochrome/chess/R.java" \
  "$PROJECT_DIR/src/com/monochrome/chess/MainActivity.java"

echo "4) Converting bytecode to DEX with d8..."
"$BUILD_TOOLS/d8" --lib "$ANDROID_JAR" --min-api 26 --output "$DEX_DIR" \
  $(find "$OBJ_DIR" -name '*.class')

echo "5) Adding classes.dex to APK..."
(cd "$DEX_DIR" && zip -q -u "$APK_UNALIGNED" classes.dex)

echo "6) Aligning APK with zipalign..."
"$BUILD_TOOLS/zipalign" -f -p 4 "$APK_UNALIGNED" "$APK_ALIGNED"

echo "7) Creating signing keystore (if needed) and signing APK..."
if [ ! -f "$KEYSTORE" ]; then
  keytool -genkeypair -v \
    -keystore "$KEYSTORE" \
    -alias monochrome \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -storepass monochrome123 \
    -keypass monochrome123 \
    -dname "CN=Monochrome Chess, O=Local, C=IN" >/dev/null 2>&1
fi

"$BUILD_TOOLS/apksigner" sign \
  --ks "$KEYSTORE" \
  --ks-key-alias monochrome \
  --ks-pass pass:monochrome123 \
  --key-pass pass:monochrome123 \
  --out "$APK_SIGNED" \
  "$APK_ALIGNED"

echo "8) Verifying signed APK..."
"$BUILD_TOOLS/apksigner" verify --verbose "$APK_SIGNED"
ls -lh "$APK_SIGNED"
echo "SUCCESS: $APK_SIGNED"
