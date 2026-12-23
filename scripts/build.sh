#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${LOGOS_DIR:?Point LOGOS_DIR at the theos/logos checkout listed in the workflow}"
mkdir -p build
mac_sdk=$(xcrun --sdk macosx --show-sdk-path)
xcrun --sdk macosx clang -isysroot "$mac_sdk" -fobjc-arc -fblocks -Wall -Wextra \
    -framework CoreFoundation -framework Foundation Sources/Polish.m Sources/LanguagePreference.m Sources/SessionLanguage.m Sources/Timer.m Sources/SpokenReply.m Sources/Commands.m Tests/PolishTests.m -o build/PolishTests
build/PolishTests
perl "$LOGOS_DIR/bin/logos.pl" Sources/Recovery.x > build/SiriPL.m
perl "$LOGOS_DIR/bin/logos.pl" Sources/SiriInput.x > build/SiriInput.m
xcrun --sdk macosx clang -isysroot "$mac_sdk" -DSPL_INPUT_HARNESS=1 -fobjc-arc -fblocks \
    -ISources -ITests -framework Foundation build/SiriInput.m Sources/Commands.m Sources/Timer.m \
    Tests/InputHooks.m -o build/InputHooks
build/InputHooks
ios_sdk=$(xcrun --sdk iphoneos --show-sdk-path)
for arch in arm64 arm64e; do
    xcrun --sdk iphoneos clang -arch "$arch" -isysroot "$ios_sdk" -miphoneos-version-min=15.0 \
        -DSPL_RECOVERY_ONLY=1 -dynamiclib -fobjc-arc -fblocks -Os -Wall -Wextra -Wno-unused-parameter \
        -ISources -install_name @rpath/SiriPL.dylib \
        build/SiriPL.m build/SiriInput.m Sources/CommandMode.m Sources/Commands.m Sources/Timer.m Sources/Polish.m Sources/SessionLanguage.m \
        -framework CoreFoundation -framework Foundation -framework UIKit -framework Intents \
        -o "build/SiriPL-$arch.dylib"
done
xcrun lipo -create build/SiriPL-arm64.dylib build/SiriPL-arm64e.dylib -output build/SiriPL.dylib
codesign --force --sign - --timestamp=none build/SiriPL.dylib
codesign --verify --strict --all-architectures build/SiriPL.dylib
xcrun lipo build/SiriPL.dylib -verify_arch arm64 arm64e
for arch in arm64 arm64e; do
    xcrun vtool -arch "$arch" -show-build build/SiriPL.dylib
done | tee build/platforms.txt
python3 - <<'PY'
from pathlib import Path
fields = [line.lower().split() for line in Path('build/platforms.txt').read_text().splitlines()]
assert fields.count(['platform', 'ios']) == 2, fields
assert sum(len(f) == 2 and f[0] == 'minos' and f[1] in ('15.0','15.0.0') for f in fields) == 2, fields
PY
plutil -lint packaging/SiriPL.plist
python3 - <<'VERIFY'
import plistlib
with open('packaging/SiriPL.plist', 'rb') as f:
    assert plistlib.load(f)['Filter'] == {'Bundles': ['com.apple.Preferences','com.apple.springboard','com.apple.SiriViewService','com.apple.siri']}
VERIFY
