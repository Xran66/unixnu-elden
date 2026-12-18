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

# --- provide weak defaults for BootDiagExport.c's weak_import diagnostics ------
# The upstream source-storage recipe generates weak defaults only for BootLog.c,
# but BootDiagExport.c (added by the 24B156 harness) has 150 extern weak_import
# declarations whose components are not built in the kernel-only elden build.
# A static kernel link cannot leave weak imports undefined, so generate the same
# hidden weak defaults for BootDiagExport.c and add them to the archive.
python3 - "$WS/unixnu/scripts/build-sheng-source-storage.py" <<'PY'
import sys
from pathlib import Path
p = Path(sys.argv[1])
t = p.read_text()
if 'boot_diag_defaults' in t:
    print('stage-board: BootDiagExport weak defaults already present')
    raise SystemExit(0)
a = "    boot_log_defaults.write_text(weak_defaults(device_source('BootLog.c')))\n"
b = a + "    boot_diag_defaults = out / 'BootDiagExportDefaults.c'\n" \
       "    boot_diag_defaults.write_text(weak_defaults(device_source('BootDiagExport.c')))\n"
assert a in t, 'BootLog defaults line not found'; t = t.replace(a, b, 1)
a2 = "        sources.append(device_source('BootDiagExport.c'))\n"
b2 = a2 + "        sources.append(boot_diag_defaults)\n"
assert a2 in t, 'BootDiagExport source line not found'; t = t.replace(a2, b2, 1)
p.write_text(t)
print('stage-board: added BootDiagExport weak defaults')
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
