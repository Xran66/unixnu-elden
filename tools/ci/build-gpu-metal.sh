#!/usr/bin/env bash
# SPDX-License-Identifier: BSD-2-Clause-Patent
# Build the userspace GPU Metal stack (production v35b path, USE_GPU_V2=0):
#   Mesa Turnip (libvulkan_freedreno.dylib) -> metal2vulkan Rust bridge -> NativeAdrenoMetal.bundle
# Runs on macOS / Xcode 27 (iphoneos SDK), assembles the pubfast tree first.
set -euo pipefail

WS="${GITHUB_WORKSPACE:-$(pwd)}"
FORK="${FORK:-$WS/src}"
PUB="${PUB:-$WS/pubfast-userspace}"
TARGET="${GPU_METAL_TARGET:-ios27}"   # ios27 = arm64e iPadOS 27 (24B156) render server

say() { echo "== [build-gpu-metal] $* =="; }

export PATH="$(brew --prefix llvm)/bin:$PATH"
export PUB FORK

say "toolchain"
xcrun --sdk iphoneos --show-sdk-version || true
clang --version | head -1 || true
"$(brew --prefix llvm)/bin/clang" --version | head -1 || true
python3 -m pip install --quiet --upgrade pip 2>/dev/null || true
rustup toolchain install 1.98.0 --component rust-src --profile minimal 2>&1 | tail -3 || true
rustup default 1.98.0 2>/dev/null || true
rustc +1.98.0 --version

# 1. Assemble canonical flat tree (UniXNU base + fork delta + pinned upstream sources).
bash "$FORK/tools/ci/assemble-pubfast.sh"

cd "$PUB"

# 2. Turnip Vulkan driver (darwin KMD backend), arm64e iOS 27.
say "build Turnip ($TARGET)"
python3 scripts/build-turnip-darwin.py --target "$TARGET"

# 2b. Generate ScanoutScaleMetallib.h from scanout_scale.metal. GpuScanoutPresenter.h
#     includes it and the header is intentionally not committed (built at build time).
#     The plugin compiles with -I drivers/AdrenoMetal, so emit it there.
say "generate ScanoutScaleMetallib.h"
bash "$FORK/tools/gen-scanout-metallib-header.sh" \
  "$PUB/drivers/AdrenoMetal/shaders/scanout_scale.metal" \
  "$PUB/drivers/AdrenoMetal/ScanoutScaleMetallib.h"
test -f "$PUB/drivers/AdrenoMetal/ScanoutScaleMetallib.h"

# 3. Rust bridge (cached separately: the LTO build is ~37 min). Reuse a cached
#    bridge if present; build-adreno-metal-bridge.py --reuse-current validates
#    the archive's identity against the exact current sources before reusing.
BRIDGE_JSON="$PUB/build/adreno-metal-bridge/$TARGET/libadreno_metal_bridge.a.json"
if [ -f "$BRIDGE_JSON" ]; then
  say "reuse cached Rust bridge ($TARGET) if identity matches"
  python3 scripts/build-adreno-metal-bridge.py --target "$TARGET" --reuse-current
else
  say "build Rust bridge ($TARGET)"
  python3 scripts/build-adreno-metal-bridge.py --target "$TARGET"
fi

# 3b. Metal plugin bundle. NMB_PREBUILT_BRIDGE points at the bridge's identity
#     record; the plugin builder verifies sha256 + target/runtime identity before
#     reusing it, so this is safe. --no-replay skips the optional host-GPU capture.
say "build NativeAdrenoMetal.bundle ($TARGET)"
export NMB_PREBUILT_BRIDGE="$PUB/build/adreno-metal-bridge/$TARGET/libadreno_metal_bridge.a.json"
python3 scripts/build-adreno-metal-plugin.py --target "$TARGET" --no-replay

# 4. Locate + verify the produced bundle.
OUT="$PUB/build/adreno-metal-plugin27"
BUNDLE="$OUT/NativeAdrenoMetal.bundle"
[ "$TARGET" = "ios" ] && OUT="$PUB/build/adreno-metal-plugin" && BUNDLE="$OUT/NativeAdrenoMetal.bundle"
say "verify bundle"
test -x "$BUNDLE/NativeAdrenoMetal"
test -f "$BUNDLE/libvulkan_freedreno.dylib"
codesign --verify --strict "$BUNDLE"
python3 -c "
import json,hashlib,pathlib
b=pathlib.Path('$BUNDLE')
exe=b/'NativeAdrenoMetal'; dyl=b/'libvulkan_freedreno.dylib'
ver=json.loads((b/'gpu-build.json').read_text())
trust=json.loads((pathlib.Path('$OUT')/'trust.json').read_text())
assert exe.read_bytes()[:4]==b'\\xcf\\xfa\\xed\\xfe', 'not a little-endian Mach-O'
print('PASS: NativeAdrenoMetal', exe.stat().st_size, 'B, sha256', hashlib.sha256(exe.read_bytes()).hexdigest())
print('PASS: libvulkan_freedreno', dyl.stat().st_size, 'B, sha256', hashlib.sha256(dyl.read_bytes()).hexdigest())
print('target', ver.get('target'), 'runtime', ver.get('runtime'), 'cache_build', ver.get('cache_build'))
print('cdhash', trust.get('cdhash'), 'turnip_cdhash', trust.get('turnip_cdhash'))
"

# 5. Prepare a compact artifact directory (with license/trust metadata).
ART="$WS/gpu-metal-artifact"
rm -rf "$ART"; mkdir -p "$ART"
cp -R "$BUNDLE" "$ART/"
cp "$OUT/trust.json" "$ART/" 2>/dev/null || true
cp "$PUB/scripts/data/gpu-metal-vulkan-inputs.json" "$ART/" 2>/dev/null || true
cp "$PUB/scripts/data/adreno-compiler-inputs.json" "$ART/" 2>/dev/null || true
( cd "$ART" && python3 -c "
import json,pathlib,hashlib
man={}
for p in sorted(pathlib.Path('.').rglob('*')):
    if p.is_file(): man[str(p)]={'size':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
pathlib.Path('MANIFEST.json').write_text(json.dumps(man,indent=2)+'\n')
print('manifest entries',len(man))
" )
say "PASS: artifact ready at $ART"
