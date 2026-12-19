#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause-Patent
"""Run UniXNU's build-fileset-release-reference.py and surface its link log on failure.

The reference builder writes the RELEASE link output to an isolated tree under
build/xnu/fileset-reference/lto-*/lto-build.log and only reports the exit code;
on failure print the tail of that log so CI logs show the real linker errors.
"""
import subprocess
import sys
from pathlib import Path

TREE = Path.cwd().resolve()
script = TREE / 'scripts/build-fileset-release-reference.py'
if not script.is_file():
    raise SystemExit(f'build-fileset-reference-elden: missing {script}')

result = subprocess.run([sys.executable, str(script), '--tree', '.', '--lto'], cwd=TREE)
if result.returncode:
    logs = sorted((TREE / 'build/xnu/fileset-reference').glob('lto-*/lto-build.log'),
                  key=lambda p: p.stat().st_mtime)
    if logs:
        lines = logs[-1].read_text(errors='ignore').splitlines()
        print('=== reference build log tail (last 120 lines) ===')
        print('\n'.join(lines[-120:]))
    raise SystemExit(result.returncode)
