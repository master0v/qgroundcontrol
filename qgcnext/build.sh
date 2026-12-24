#!/bin/zsh
# Build QGCNext and put it in /Applications. The downloads stay in .cache and build, so the next build is quick.
# Usage: qgcnext/build.sh           Log: build/qgcnext.log
cd "$(dirname "$0")/.." && mkdir -p build && L=build/qgcnext.log
# without ~/.local/bin, whose uv is too old: the build then fetches its own
export PATH=/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin
# CMAKE_OSX_SYSROOT and CMAKE_IGNORE_PREFIX_PATH keep out the old Qt in /usr/local
nice -n 15 cmake -S . -B build -G Ninja -DQGC_CUSTOM_DIR=qgcnext -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_SYSROOT="$(xcrun --show-sdk-path)" -DCMAKE_PREFIX_PATH=/opt/homebrew -DCMAKE_IGNORE_PREFIX_PATH=/usr/local -DQGC_STABLE_BUILD=ON -DQGC_ENABLE_GST_VIDEOSTREAMING=OFF -DQGC_MACOS_UNIVERSAL_BUILD=OFF -DQGC_BUILD_INSTALLER=OFF -DQGC_ENABLE_WERROR=OFF > $L 2>&1 || { grep -A12 "CMake Error" $L | head -40; tail -5 $L; exit 1; }
nice -n 15 ninja -C build -j8 >> $L 2>&1 || { grep -E "error:|FAILED|Error" $L | sort -u | head -20; exit 1; }
A=build/Release/QGCNext.app; [ -d $A ] || { echo "no app in build/Release:"; ls build/Release; exit 1; }
rsync -a --delete $A/ /Applications/QGCNext.app/
# a real signature, so macOS remembers that it may open Documents (Alexei approved his certificate, 2026-12-24)
codesign --force --sign "Apple Development" /Applications/QGCNext.app 2>> $L || { echo "signing failed:"; tail -2 $L; exit 1; }
codesign --verify /Applications/QGCNext.app && echo "installed /Applications/QGCNext.app"
