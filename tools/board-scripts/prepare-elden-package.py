#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause-Patent
"""Make the device package visible under the legacy kit name used by build-sheng-source-storage.py.

The Elden board package is linked at kits/elden (board.toml kit = "elden"), while the UniXNU
source-storage recipe (written for the sheng device package) looks for the device runtime under
kits/sheng. Both names resolve to the same directory.
"""
from pathlib import Path

tree = Path.cwd()
kit = tree / 'kits/elden'
link = tree / 'kits/sheng'
if not kit.is_dir():
    raise SystemExit(f'prepare-elden-package: {kit} missing')
if not link.exists() and not link.is_symlink():
    link.symlink_to('elden')
print('prepare-elden-package: kits/sheng -> elden')
