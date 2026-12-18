#!/usr/bin/env bash
# SPDX-License-Identifier: BSD-2-Clause-Patent
# Assemble the canonical flat `pubfast-userspace` build tree from public pinned sources.
#
# Why this exists: the fork keeps its GPU userspace deltas under `gpu-metal/*` subdirs,
# but the UniXNU build scripts (build-turnip-darwin.py / build-adreno-metal-bridge.py /
# build-adreno-metal-plugin.py) hardcode the original flat layout:
#   ROOT/scripts/{build-*.py,gen-*.py,rust-pac-rewrite.py,macho-self-bind-weak-imports.py,data/*.json}
#   ROOT/drivers/{AdrenoMetal,Adreno740,GopFramebuffer}
#   ROOT/kits/AdrenoPM4
#   ROOT/patches/mesa/*.patch
#   ROOT/.cache/{mesa-work,gpu-reference/metal2vulkan,mesa-venv,mesa-tools}
# This script reconstructs that tree so the upstream build entry points run verbatim.
#
# Inputs (env):
#   PUB          - destination root (default: $GITHUB_WORKSPACE/pubfast-userspace)
#   FORK         - fork checkout root (default: $GITHUB_WORKSPACE/src)
#   UNIXNU_PIN   - UniXNU base commit (default from upstream-pins.json)
set -euo pipefail

WS="${GITHUB_WORKSPACE:-$(pwd)}"
PUB="${PUB:-$WS/pubfast-userspace}"
FORK="${FORK:-$WS/src}"
UNIXNU_PIN="${UNIXNU_PIN:-563595abedfdfa413ad583b66b6176d82007e633}"

say() { echo "== [assemble-pubfast] $* =="; }

# Retry a shallow fetch of one commit; large repos through a proxy can drop the
# connection (curl 56 / early EOF). $1 = repo dir, $2 = commit, $3 = extra args.
git_fetch_commit() {
  local dir="$1" commit="$2" extra="${3:-}"
  local attempt
  for attempt in 1 2 3 4; do
    if git -C "$dir" -c http.sslBackend=openssl -c http.postBuffer=524288000 \
         fetch -q --depth 1 $extra origin "$commit"; then
      return 0
    fi
    say "fetch retry $attempt/4 for ${commit:0:12} in $dir"
    sleep $((attempt * 3))
  done
  return 1
}

say "destination=$PUB fork=$FORK"
rm -rf "$PUB"
mkdir -p "$PUB"

# ---------------------------------------------------------------------------
# 1. Base: UniXNU tree @ pinned commit (provides the canonical flat layout,
#    helper scripts, kits/AdrenoPM4, drivers/Adreno740, drivers/GopFramebuffer,
#    scripts/data/*.json, scripts/requirements-adreno-compiler.txt).
# ---------------------------------------------------------------------------
say "clone UniXNU base @ ${UNIXNU_PIN:0:12}"
git init -q "$PUB"
git -C "$PUB" remote add origin https://github.com/UniXNU/UniXNU.git
git_fetch_commit "$PUB" "$UNIXNU_PIN"
git -C "$PUB" checkout -q --detach FETCH_HEAD

# Four directories the Metal build reads are git submodules; a shallow clone
# leaves them empty. Initialise exactly those (we overlay newer fork files on top
# of AdrenoMetal afterwards):
#   drivers/AdrenoMetal   - component base (RustPacBoundary.c, smoke shaders, tools)
#   drivers/GopFramebuffer- GOP headers incl. the display wire
#   drivers/Adreno740     - Vulkan ABI headers consumed by the Turnip build
#   kits/AdrenoPM4        - AdrenoPM4.c compiled into the plugin bundle
say "init submodules AdrenoMetal/GopFramebuffer/Adreno740/AdrenoPM4"
SUBMODS="drivers/AdrenoMetal drivers/GopFramebuffer drivers/Adreno740 kits/AdrenoPM4"
sub_ok=0
for attempt in 1 2 3 4; do
  if git -C "$PUB" -c http.sslBackend=openssl -c http.postBuffer=524288000 \
       submodule update --init --depth 1 $SUBMODS 2>/dev/null; then sub_ok=1; break; fi
  say "submodule retry $attempt/4"
  sleep $((attempt * 3))
done
[ "$sub_ok" = 1 ] || git -C "$PUB" -c http.sslBackend=openssl submodule update --init $SUBMODS
for d in $SUBMODS; do
  test -n "$(ls -A "$PUB/$d" 2>/dev/null)" || { echo "FATAL: submodule empty: $d"; exit 1; }
done

# Ensure the pin manifests are materialised (defensive against a partial checkout).
git -C "$PUB" checkout -q HEAD -- scripts/data
for mf in scripts/data/gpu-metal-vulkan-inputs.json scripts/data/adreno-compiler-inputs.json \
          scripts/requirements-adreno-compiler.txt; do
  test -f "$PUB/$mf" || { echo "FATAL: base checkout missing $mf"; exit 1; }
done

# ---------------------------------------------------------------------------
# 2. Overlay the fork's newer userspace-GPU component + build scripts.
#    The fork is a delta on top of this exact UniXNU base (see UPSTREAM-PIN.json:
#    AdrenoMetal c9ebd2fb, metal2vulkan 46e7cc96, Mesa 85fda3b3).
# ---------------------------------------------------------------------------
FGPU="$FORK/gpu-metal"

# Component sources (newer frontend/plugin .mm/.h + bridge .rs/.c + shaders + tools).
say "overlay AdrenoMetal component from fork delta"
cp -f "$FGPU"/adreno-metal/*.h    "$PUB/drivers/AdrenoMetal/" 2>/dev/null || true
cp -f "$FGPU"/adreno-metal/*.mm   "$PUB/drivers/AdrenoMetal/" 2>/dev/null || true
mkdir -p "$PUB/drivers/AdrenoMetal/bridge/patches" "$PUB/drivers/AdrenoMetal/shaders" "$PUB/drivers/AdrenoMetal/tools"
cp -f "$FGPU"/adreno-metal/bridge/*.h  "$PUB/drivers/AdrenoMetal/bridge/" 2>/dev/null || true
cp -f "$FGPU"/adreno-metal/bridge/*.rs "$PUB/drivers/AdrenoMetal/bridge/" 2>/dev/null || true
cp -f "$FGPU"/adreno-metal/bridge/*.c  "$PUB/drivers/AdrenoMetal/bridge/" 2>/dev/null || true
cp -f "$FGPU"/adreno-metal/bridge/patches/*.patch "$PUB/drivers/AdrenoMetal/bridge/patches/"
cp -f "$FGPU"/adreno-metal/shaders/* "$PUB/drivers/AdrenoMetal/shaders/" 2>/dev/null || true
cp -f "$FGPU"/adreno-metal/tools/*   "$PUB/drivers/AdrenoMetal/tools/" 2>/dev/null || true

# The fork's newer bridge/patch list (0063..0132) and plugin builder replace the base scripts.
say "overlay build scripts (bridge/plugin/turnip) from fork delta"
cp -f "$FGPU"/adreno-metal/scripts/build-adreno-metal-bridge.py "$PUB/scripts/"
cp -f "$FGPU"/adreno-metal/scripts/build-adreno-metal-plugin.py "$PUB/scripts/"

# Mesa Turnip builder + pin manifest + patch identity, and the 57 Mesa patches.
# adreno-compiler-inputs.json lists patches as `patches/mesa/NAME.patch` relative to ROOT.
cp -f "$FGPU"/mesa-patches/build-turnip-darwin.py "$PUB/scripts/"
cp -f "$FGPU"/mesa-patches/mesa_patch_identity.py  "$PUB/scripts/"
cp -f "$FGPU"/mesa-patches/adreno-compiler-inputs.json "$PUB/scripts/data/"
mkdir -p "$PUB/patches/mesa"
cp -f "$FGPU"/mesa-patches/*.patch "$PUB/patches/mesa/"

# Elden's GOP flip-wire header is the one the plugin hashes into its build id.
# (Stage-board copies it from drivers/backlight-lcd; here we place it at the path
#  build-adreno-metal-plugin.py expects: ROOT/drivers/GopFramebuffer/NativeGOPFlipWire.h)
cp -f "$FORK/drivers/adreno830/NativeGOPFlipWire.h" "$PUB/drivers/GopFramebuffer/NativeGOPFlipWire.h"

# The fork's GpuScanoutPresenter.h / GpuScanoutClient.h use the R42 P3 colour
# formats (NGP_XRGB2101010_P3, NGP_RGBA16F_LINEAR_P3_10, NGP_BGRX8888_TO_P3_10,
# ...). Those live in the fork's drivers/adreno830/NativeGOPWire.h; the base
# GopFramebuffer submodule's copy only has the 3 legacy enum values. Mirror
# stage-board.sh (which overlays the same file) so the plugin compile resolves
# them. NGP_VERSION stays 1 in both, so this is ABI-compatible.
cp -f "$FORK/drivers/adreno830/NativeGOPWire.h" "$PUB/drivers/GopFramebuffer/NativeGOPWire.h"

# The fork's R42 Mesa patches (tu_knl_darwin.cc) use the A830 ABI additions
# (NativeAdrenoAbiStatusPage / SurfaceAssociation / StatusPage magic ...). The
# base Adreno740 submodule's NativeAdrenoABI.h is the older A740 ABI and lacks
# them, so the Turnip build fails with "unknown type name". The fork's
# NativeAdrenoABI.h is self-contained (only <stdint.h>) and is a drop-in for the
# -Dtu-darwin-abi-dir=ROOT/drivers/Adreno740 include.
cp -f "$FORK/drivers/adreno830/NativeAdrenoABI.h" "$PUB/drivers/Adreno740/NativeAdrenoABI.h"

# ---------------------------------------------------------------------------
# 3. Fetch pinned translator (metal2vulkan) source for the Rust bridge.
#    build-adreno-metal-bridge.py applies the recorded 0063..0132 patch chain
#    itself and verifies the resulting git tree, so SOURCE must be pristine pin.
# ---------------------------------------------------------------------------
M2V_PIN=$(python3 -c "import json;print(json.load(open('$PUB/scripts/data/gpu-metal-vulkan-inputs.json'))['translator']['commit'])")
M2V_URL=$(python3 -c "import json;print(json.load(open('$PUB/scripts/data/gpu-metal-vulkan-inputs.json'))['translator']['repository'])")
say "fetch metal2vulkan @ ${M2V_PIN:0:12}"
M2V="$PUB/.cache/gpu-reference/metal2vulkan"
mkdir -p "$M2V"
git init -q "$M2V"
git -C "$M2V" remote add origin "$M2V_URL"
git_fetch_commit "$M2V" "$M2V_PIN"
git -C "$M2V" checkout -q --detach FETCH_HEAD

# ---------------------------------------------------------------------------
# 4. Fetch pinned Mesa source (sparse) and apply the 57 recorded patches.
#    build-turnip-darwin.py checks HEAD == pin and validate_recorded_patches().
# ---------------------------------------------------------------------------
MESA_PIN=$(python3 -c "import json;print(json.load(open('$PUB/scripts/data/adreno-compiler-inputs.json'))['mesa']['commit'])")
MESA_URL=$(python3 -c "import json;print(json.load(open('$PUB/scripts/data/adreno-compiler-inputs.json'))['mesa']['mirror'])")
say "fetch Mesa @ ${MESA_PIN:0:12} (sparse)"
MESA="$PUB/.cache/mesa-work"
mkdir -p "$MESA"
git init -q "$MESA"
git -C "$MESA" remote add origin "$MESA_URL"
git_fetch_commit "$MESA" "$MESA_PIN" "--filter=blob:none"
python3 -c "
import json,subprocess,sys
pins=json.load(open('$PUB/scripts/data/adreno-compiler-inputs.json'))
dirs=pins['mesa']['sparse_directories']
# Cone mode (the default) always includes root-level files such as meson.build
# and meson.options, which several of the 57 recorded patches modify. --no-cone
# would exclude them and make 'git apply' fail, so do NOT pass --no-cone here.
subprocess.run(['git','-C','$MESA','sparse-checkout','init','--cone'],check=True)
subprocess.run(['git','-C','$MESA','sparse-checkout','set',*dirs],check=True)
"
git -C "$MESA" checkout -q --detach FETCH_HEAD
say "apply $(python3 -c "import json;print(len(json.load(open('$PUB/scripts/data/adreno-compiler-inputs.json'))['patches']))") Mesa patches"
python3 -c "
import json,subprocess
pins=json.load(open('$PUB/scripts/data/adreno-compiler-inputs.json'))
for p in pins['patches']:
    subprocess.run(['git','-C','$MESA','apply','$PUB/'+p],check=True)
"

# ---------------------------------------------------------------------------
# 5. meson venv + tools.
# ---------------------------------------------------------------------------
say "set up meson venv"
VENV="$PUB/.cache/mesa-venv"
python3 -m venv "$VENV"
"$VENV/bin/python" -m pip install -q -r "$PUB/scripts/requirements-adreno-compiler.txt"
mkdir -p "$PUB/.cache/mesa-tools/bin"
for c in "$(command -v bison || true)" /opt/homebrew/opt/bison/bin/bison /usr/local/opt/bison/bin/bison; do
  if [ -n "$c" ] && [ -x "$c" ]; then ln -sf "$(cd "$(dirname "$c")" && pwd)/$(basename "$c")" "$PUB/.cache/mesa-tools/bin/bison"; break; fi
done

# ---------------------------------------------------------------------------
# 6. Optional prime list (embedded in the plugin's __DATA,__primelist) — generated
#    from the OS payload if present; harmless to omit for a bring-up build.
# ---------------------------------------------------------------------------
if [ -f "$WS/inputs/firmware/prime-list.txt" ]; then
  mkdir -p "$PUB/build"
  cp "$WS/inputs/firmware/prime-list.txt" "$PUB/build/prime-list.txt"
fi

say "PASS: pubfast tree assembled at $PUB"
printf '  AdrenoMetal component: %s\n' "$(git -C "$PUB/drivers/AdrenoMetal" rev-parse HEAD 2>/dev/null || echo 'fork-delta (no .git)')"
printf '  metal2vulkan:          %s\n' "$(git -C "$M2V" rev-parse HEAD)"
printf '  Mesa:                  %s\n' "$(git -C "$MESA" rev-parse HEAD)"
