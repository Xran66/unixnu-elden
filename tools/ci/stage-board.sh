#!/usr/bin/env bash
# Stage the source-only unixnu-elden repository into the build layout the
# UniXNU harness and the board build scripts expect.
#
# Layout produced (mirrors the author's local tree):
#   $WS/artifacts/24b156/                <- "artifacts/24b156" (DEVICE.parents[1])
#       buttons/ audio/ sensors/ ...      <- driver domains from src/drivers
#       home/board/                       <- the board directory (UNIXNU_DEVICE)
#           board.toml configs/ patches/xnu/ dts/ soc/ kits/elden/ scripts/ ...
#           package/ drivers/             <- assembled from src/drivers
set -euo pipefail

SRC="${SRC:-$GITHUB_WORKSPACE/src}"
WS="${WS:-$GITHUB_WORKSPACE}"
ART="$WS/artifacts/24b156"
STAGE="$ART/home"
BOARD="$STAGE/board"

echo "staging: SRC=$SRC ART=$ART BOARD=$BOARD"
rm -rf "$ART"
mkdir -p "$BOARD"/{configs,patches/xnu,dts,scripts,soc,kits,package,drivers}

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
cp "$SRC/drivers/build-elden-buttons-audio-24b156.py" "$BOARD/scripts/"
cp "$SRC/drivers/touch/build-elden-touch-24b156.py" "$BOARD/scripts/"
cp "$SRC/drivers/wifi/build_peach_24b156.py" "$BOARD/scripts/" 2>/dev/null || true

# --- kits/elden (display kit: LegacyDisplayProbe + LCD + VideoToolboxPV) -----
mkdir -p "$BOARD/kits/elden"
cp "$SRC/drivers/backlight-lcd/LegacyDisplayProbe.cpp" "$BOARD/kits/elden/" 2>/dev/null || true
cp "$SRC/drivers/iris-vpu/EldenVideoToolboxPV.cpp" "$BOARD/kits/elden/" 2>/dev/null || true
cp -R "$SRC/drivers/backlight-lcd/lcd" "$BOARD/kits/elden/EldenLcd24B156" 2>/dev/null || true
# other kit files if present
cp "$SRC/drivers/backlight-lcd"/*.h "$BOARD/kits/elden/" 2>/dev/null || true
cp "$SRC/drivers/backlight-lcd"/*.inc "$BOARD/kits/elden/" 2>/dev/null || true
cp "$SRC/drivers/backlight-lcd"/Native*.cpp "$SRC/drivers/backlight-lcd"/Native*.h "$BOARD/kits/elden/" 2>/dev/null || true

# --- device drivers/package pieces expected by the board scripts -------------
# package/EldenBattery24B156 (battery + pmic)
cp -R "$SRC/drivers/battery/EldenBattery24B156" "$BOARD/package/EldenBattery24B156"
mkdir -p "$BOARD/drivers"
cp -R "$SRC/drivers/battery/EldenSpmi" "$BOARD/drivers/EldenSpmi"
# package/EldenWifi24B156 (Peach Wi-Fi)
cp -R "$SRC/drivers/wifi/EldenWifi24B156" "$BOARD/package/EldenWifi24B156"
# package/EldenIris24B156 (VPU35)
cp -R "$SRC/drivers/iris-vpu/EldenIris24B156" "$BOARD/package/EldenIris24B156"
# drivers/EldenNovatekTouch (touch)
cp -R "$SRC/drivers/touch/EldenNovatekTouch" "$BOARD/drivers/EldenNovatekTouch"
# drivers/Ath12kWifi (PEACH component headers)
if [ -d "$SRC/drivers/wifi/component" ]; then
  cp -R "$SRC/drivers/wifi/component" "$BOARD/drivers/Ath12kWifi"
fi

# --- artifacts/24b156 driver domains (sibling of home/, i.e. DEVICE.parents[1])
mkdir -p "$ART"
for d in buttons audio sensors haptics haptics-p2 bluetooth bluetooth-p2 usbc-host usbc-host-p2 camera camera-p2 camera-p3 dp-altmode sdcard wifi usb; do
  if [ -d "$SRC/drivers/$d" ]; then
    cp -R "$SRC/drivers/$d" "$ART/$d"
  fi
done
# backlight backend lives at drivers/backlight-lcd/backlight
if [ -d "$SRC/drivers/backlight-lcd/backlight" ]; then
  cp -R "$SRC/drivers/backlight-lcd/backlight" "$ART/backlight"
fi

# --- copy the full drivers tree as well (scripts may resolve beside the board)
# Nothing else: the harness gets --local-module for the modules it builds.

echo "== board listing =="
ls -la "$BOARD"
echo "== artifacts listing =="
ls -la "$ART" | head -40
echo "staging done"
