#!/bin/bash
# Builds the GMLocation demo for the iOS SIMULATOR and runs its real-phone round there, with nobody at the screen:
#     bash tools/mac/gl_ios_sim.sh [work folder]
# Never touches a real device. It creates (or reuses) its own simulator "gmlocation_sim", installs the demo without
# location permission and starts it with GMLOC_PHONETEST=1, so the app asks. After GRANT_AFTER seconds (default 15) the
# script grants location from the Mac (simctl privacy), as a person tapping Allow would, and the round must get that
# answer and go on (fix, updates, geofence). The simulator's position is the Mac's own default (Apple Park); the log
# holds no coordinates anyway.
# Steps: GMLocation.xcframework -> Igor "ios Package" -> xcodebuild for the simulator without signing -> install, run.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmlocation_ios_sim}"
GRANT_AFTER="${GRANT_AFTER:-15}"
SIM_NAME="gmlocation_sim"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$WORK/proj" "$OUT"

echo "== xcframework"
EXT="$ROOT/source/GMLocation_gml/extensions/GMLocation/source"
(cd "$EXT" && rm -rf out/build/ios* && PS=$(cmake --list-presets | grep -oE "ios-xcframework(-native)?-release" | head -1) \
    && cmake --preset $PS > "$OUT/cmake.log" 2>&1 \
    && cmake --build out/build/$PS --config Release --target package_ios_xcframework >> "$OUT/cmake.log" 2>&1) \
    || { echo "XCFRAMEWORK BUILD FAILED"; grep -E "error" "$OUT/cmake.log" | head -20; exit 1; }

echo "== igor ($(basename "$RT"))"
cp -R "$ROOT/source/GMLocation_gml/." "$WORK/proj/"
rm -rf "$WORK/proj/extensions/GMLocation/source/out"
(cd "$WORK" && "$IGOR" -j=8 "--project=$WORK/proj/GMLocation.yyp" --config=Default "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$WORK/bin/game.ios" "--tf=$WORK/bin/GMLocation.ipa" -r=VM -- ios Package \
    > "$OUT/igor.log" 2>&1)
XP="$WORK/bin/GMLocation"
[ -d "$XP/GMLocation.xcodeproj" ] || { echo "IGOR MADE NO XCODE PROJECT"; grep -iE "error" "$OUT/igor.log" | head -20; exit 1; }
unzip -q -o "$WORK/proj/extensions/GMLocation/iOSSourceFromMac/GMLocation.zip" -d "$XP/Fw"

echo "== xcodebuild (simulator, no signing)"
(cd "$XP" && xcodebuild -project GMLocation.xcodeproj -scheme GMLocation -configuration Release -sdk iphonesimulator \
    -destination "generic/platform=iOS Simulator" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO \
    IPHONEOS_DEPLOYMENT_TARGET=15.0 build > "$OUT/xcodebuild.log" 2>&1)
APP="$WORK/dd/Build/Products/Release-iphonesimulator/GMLocation.app"
grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild.log" || { echo "XCODEBUILD FAILED"; grep -E "error:|Undefined symbols" "$OUT/xcodebuild.log" | sort -u | head -30; exit 1; }
BUNDLE=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Info.plist")
case "$BUNDLE" in com.kaguva.gm*) ;; *) echo "refused: app id $BUNDLE"; exit 1;; esac
echo "build ok"

echo "== simulator"
UDID=$(xcrun simctl list devices | grep " $SIM_NAME (" | head -1 | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
if [ -z "$UDID" ]; then
    # the general runtime, not one made for a single model (".../SimRuntime.iOS-27-2-iPhone19-4")
    RUNTIME=$(xcrun simctl list runtimes | grep -E "^iOS " | grep -v unavailable | grep -vE "SimRuntime\.iOS-[0-9-]+-[A-Za-z]" | tail -1 | sed -E 's/.* - (com\.apple\.[^ ]+).*/\1/')
    TYPE=$(xcrun simctl list devicetypes | grep -E "^iPhone 17 \(" | head -1 | sed -E 's/.*\((com\.apple\.[^)]+)\).*/\1/')
    [ -n "$TYPE" ] || TYPE=$(xcrun simctl list devicetypes | grep -E "^iPhone 1[5-9] \(" | tail -1 | sed -E 's/.*\((com\.apple\.[^)]+)\).*/\1/')
    UDID=$(xcrun simctl create "$SIM_NAME" "$TYPE" "$RUNTIME")
    echo "created $SIM_NAME $UDID"
fi
xcrun simctl boot "$UDID" 2>/dev/null
xcrun simctl bootstatus "$UDID" -b > /dev/null 2>&1
xcrun simctl uninstall "$UDID" "$BUNDLE" 2>/dev/null
xcrun simctl install "$UDID" "$APP" || { echo "INSTALL FAILED"; exit 1; }
xcrun simctl privacy "$UDID" reset location "$BUNDLE" 2>/dev/null
# a newly made simulator can refuse the first launches while it finishes booting: try again
for TRY in 1 2 3 4 5 6; do
    SIMCTL_CHILD_GMLOC_PHONETEST=1 xcrun simctl launch --console-pty "$UDID" "$BUNDLE" > "$OUT/console.log" 2>&1 &
    LPID=$!
    sleep 6
    grep -q "failed to launch" "$OUT/console.log" || break
    echo "launch refused (try $TRY), again"; sleep 10
done

DATA=""; LOG=""; SECS=0; GRANTED=0
while [ $SECS -lt 240 ]; do
    sleep 2; SECS=$((SECS + 2))
    if [ $GRANTED = 0 ] && [ $SECS -ge "$GRANT_AFTER" ]; then
        xcrun simctl privacy "$UDID" grant location "$BUNDLE" && echo "granted location at ${SECS}s"; GRANTED=1
    fi
    [ -z "$DATA" ] && DATA=$(xcrun simctl get_app_container "$UDID" "$BUNDLE" data 2>/dev/null)
    LOG=$( [ -n "$DATA" ] && find "$DATA" -name "gmlocation_autotest_log.txt" 2>/dev/null | head -1)
    if [ -n "$LOG" ] && grep -q "done RESULT" "$LOG"; then break; fi
done
xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null
kill $LPID 2>/dev/null
echo "== console (GMLocation lines)"; grep "GMLocation:" "$OUT/console.log" | cut -c1-200
if [ -n "$LOG" ]; then cp "$LOG" "$OUT/"; grep -v "^again:" "$LOG"; else echo "NO gmlocation_autotest_log.txt after ${SECS}s"; fi
xcrun simctl uninstall "$UDID" "$BUNDLE" 2>/dev/null
xcrun simctl shutdown "$UDID" 2>/dev/null
echo "output: $OUT"
