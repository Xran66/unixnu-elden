#!/usr/bin/env bash
# Stage the source-only unixnu-elden repository into the build layout the UniXNU harness
# and the board build scripts expect.
#
# Layout produced (mirrors the author's local tree):
#   $WS/artifacts/24b156/                <- "artifacts/24b156" (DEVICE.parents[1])
#       buttons/ audio/ sensors/ ...      <- driver domains from src/drivers
#       backlight/                        <- completed backlight backend
#       home/board/                       <- the board directory (UNIXNU_DEVICE)
#           board.toml configs/ patches/xnu/ dts/ soc/
#           scripts/                      <- board scripts (+ ABI fixtures, AES probe source)
#           package/                      <- the "elden" kit (tree/kits/elden):
#                                            board packages + display/touch/keystore probes
#                                            + the source-storage device runtime
#           drivers/                      <- EldenNovatekTouch, EldenSpmi, ShengUfs, adreno830
#   $WS/staged/gop-framebuffer/          <- GopFramebuffer local module override
set -euo pipefail

SRC="${SRC:-$GITHUB_WORKSPACE/src}"
WS="${WS:-$GITHUB_WORKSPACE}"
ART="$WS/artifacts/24b156"
STAGE="$ART/home"
BOARD="$STAGE/board"
GOP="$WS/staged/gop-framebuffer"

echo "staging: SRC=$SRC ART=$ART BOARD=$BOARD"
rm -rf "$ART" "$GOP"
mkdir -p "$BOARD"/{configs,patches/xnu,dts,scripts,soc,package,drivers}
mkdir -p "$GOP"

# --- board.toml / configs / lock / feeds -------------------------------------
cp "$SRC/configs/board.toml" "$BOARD/board.toml"
cp "$SRC/configs"/* "$BOARD/configs/" 2>/dev/null || true
cp "$SRC/configs/unixnu.lock" "$BOARD/unixnu.lock" 2>/dev/null || true
cat > "$BOARD/feeds.toml" <<'EOF'
[[source]]
name = "sm8750"
kind = "soc"
local = "soc/sm8750"
EOF

# --- xnu patches (series + patch files) ---------------------------------------
cp "$SRC/xnu-patches"/*.patch "$BOARD/patches/xnu/"
cp "$SRC/xnu-patches/series" "$BOARD/patches/xnu/series"
cp "$SRC/xnu-patches/arm64e-console-series" "$BOARD/patches/xnu/arm64e-console-series"
# the generic [kernel] section names a console-series; provide the arm64e series
cp "$SRC/xnu-patches/arm64e-console-series" "$BOARD/patches/xnu/console-series"
# RELEASE-only compat patches (listed in the kernel patch series after the console series;
# needed by the RELEASE fileset-reference comparison kernel the prelink step reads).
cp "$SRC/xnu-patches/release"/*.patch "$BOARD/patches/xnu/"
ls "$SRC/xnu-patches/release"/*.patch | xargs -n1 basename > "$BOARD/patches/xnu/release-series"

# --- device tree / soc --------------------------------------------------------
cp "$SRC/dts"/* "$BOARD/dts/"
cp -R "$SRC/soc/sm8750" "$BOARD/soc/sm8750"

# --- board scripts (scripts/ of device repo) ---------------------------------
cp "$SRC/tools/board-scripts"/*.py "$BOARD/scripts/"
cp "$SRC/tools/board-scripts"/*.json "$BOARD/scripts/"
cp "$SRC/tools/board-scripts/Elden24B156AesProbe.cpp" "$BOARD/scripts/"
cp "$SRC/drivers/build-elden-buttons-audio-24b156.py" "$BOARD/scripts/"
cp "$SRC/drivers/touch/build-elden-touch-24b156.py" "$BOARD/scripts/"
cp "$SRC/drivers/wifi/build_peach_24b156.py" "$BOARD/scripts/" 2>/dev/null || true

# --- kit "elden" == board/package (tree/kits/elden) --------------------------
PKG="$BOARD/package"
# board packages
cp -R "$SRC/drivers/battery/EldenBattery24B156" "$PKG/EldenBattery24B156"
cp -R "$SRC/drivers/wifi/EldenWifi24B156" "$PKG/EldenWifi24B156"
cp -R "$SRC/drivers/iris-vpu/EldenIris24B156" "$PKG/EldenIris24B156"
# display kit (LegacyDisplayProbe + LCD + VideoToolboxPV)
cp "$SRC/drivers/backlight-lcd/LegacyDisplayProbe.cpp" "$PKG/"
cp "$SRC/drivers/backlight-lcd/EldenScanoutHardware.h" "$PKG/"
cp "$SRC/drivers/backlight-lcd/NativeGOPFlipWire.h" "$PKG/"
cp "$SRC/drivers/adreno830/NativeGOPWire.h" "$PKG/"
cp -R "$SRC/drivers/backlight-lcd/lcd" "$PKG/EldenLcd24B156"
cp "$SRC/drivers/iris-vpu/EldenVideoToolboxPV.cpp" "$PKG/"
# keystore probe
cp "$SRC/drivers/keystore/KeyStoreProbe.cpp" "$PKG/"
# touch kit
cp "$SRC/drivers/touch/EldenTouchHid.cpp" "$SRC/drivers/touch/EldenTouchHid.h" \
   "$SRC/drivers/touch/EldenTouchService.cpp" "$SRC/drivers/touch/EldenTouchService.h" \
   "$SRC/drivers/touch/EldenTouchProbe.cpp" "$SRC/drivers/touch/EldenInputTest.h" "$PKG/"
# source-storage device runtime (from the shared UniXNU-sheng device package, BSD-2-Clause-Patent)
cp "$SRC/device-package/runtime"/* "$PKG/"

# --- board/drivers -----------------------------------------------------------
cp -R "$SRC/drivers/touch/EldenNovatekTouch" "$BOARD/drivers/EldenNovatekTouch"
cp -R "$SRC/drivers/battery/EldenSpmi" "$BOARD/drivers/EldenSpmi"
cp -R "$SRC/drivers/ufs" "$BOARD/drivers/ShengUfs"
cp -R "$SRC/drivers/adreno830" "$BOARD/drivers/adreno830"
if [ -d "$SRC/drivers/wifi/component" ]; then
  cp -R "$SRC/drivers/wifi/component" "$BOARD/drivers/Ath12kWifi"
fi

# --- artifacts/24b156 driver domains (sibling of home/, i.e. DEVICE.parents[1])
mkdir -p "$ART"
for d in buttons audio sensors haptics haptics-p2 bluetooth bluetooth-p2 usbc-host usbc-host-p2 \
         camera camera-p2 camera-p3 dp-altmode sdcard wifi usb; do
  if [ -d "$SRC/drivers/$d" ]; then
    cp -R "$SRC/drivers/$d" "$ART/$d"
  fi
done
# backlight backend lives at drivers/backlight-lcd/backlight
cp -R "$SRC/drivers/backlight-lcd/backlight" "$ART/backlight"

# --- GopFramebuffer local module (repo snapshot + upstream base headers) -----
cp "$SRC/drivers/backlight-lcd/NativeLegacyDisplay.cpp" "$GOP/"
cp "$SRC/drivers/backlight-lcd/NativeGOPPresenter.cpp" "$GOP/"
cp "$SRC/drivers/adreno830/NativeGOPWire.h" "$GOP/"
cp "$SRC/drivers/backlight-lcd/NativeGOPFlipWire.h" "$GOP/"
cp "$SRC/drivers/backlight-lcd/EldenScanoutHardware.h" "$GOP/"
cp "$SRC/drivers/backlight-lcd/EldenScanoutQueue.h" "$GOP/"
cp "$SRC/drivers/backlight-lcd/EldenLegacyScanout.inc" "$GOP/"
cp "$SRC/device-package/gop"/* "$GOP/"

# --- link bring-up weak defaults for providers absent from this snapshot --------
# The source-only snapshot omits several optional provider components (Ath12kWifi,
# GT9764 camera, AppOS, deep-sleep, and the sheng diagnostic counters). Their
# consumers (BootLog/BootDiagExport and the board drivers) still reference ~140
# symbols, which a static kernel link cannot leave undefined. EldenBringUpWeakDefaults.c
# (staged into board/package with device-package/runtime) supplies hidden weak
# fallbacks: functions return -1, variables are zero storage. A real definition
# in any linked object wins. All these features are boot-arg-gated, so the
# fallbacks never run on the boot path.
python3 - "$WS/unixnu/scripts/build-sheng-source-storage.py" <<'PY'
import sys
from pathlib import Path
p = Path(sys.argv[1])
t = p.read_text()
if 'EldenBringUpWeakDefaults.c' in t:
    print('stage-board: bring-up weak defaults already linked')
    raise SystemExit(0)
# Add the weak-defaults source right after the sources list is built (before the loop that compiles them).
a2 = "    latency = next((directory / 'BootLatencyTrace.c' for directory in package_dirs\n"
b2 = "    weak_defaults_src = device_source('EldenBringUpWeakDefaults.c')\n" \
     "    if weak_defaults_src.is_file():\n" \
     "        sources.append(weak_defaults_src)\n" + a2
assert a2 in t, 'latency source line not found'; t = t.replace(a2, b2, 1)
p.write_text(t)
print('stage-board: linked EldenBringUpWeakDefaults.c into source-storage')
PY

echo "== board listing =="
ls -la "$BOARD"
echo "== board/package listing =="
ls "$BOARD/package" | head -60
echo "== artifacts listing =="
ls -la "$ART" | head -40
echo "== gop-framebuffer listing =="
ls "$GOP"
echo "staging done"
