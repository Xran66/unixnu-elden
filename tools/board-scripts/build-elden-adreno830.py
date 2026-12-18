#!/usr/bin/env python3
# SPDX-License-Identifier: BSD-2-Clause-Patent
"""Build build/adreno830/libEldenAdreno830Metal.a for the Elden board.

Runs inside the UniXNU kernel step as an archive recipe (cwd = tree):
  1. drivers/adreno830/scripts/build-adreno830.py builds the generic A830 core archive
     (build/adreno830/libAdreno830.a) with the kernel's own compile records.
  2. The Elden board sources (EldenAdreno830MetalBoard.cpp + board/*) are compiled with the same
     kernel recipe and appended, producing libEldenAdreno830Metal.a as referenced by
     CONFIG_XNU_EXTRA_LD_ARCHIVES in the board defconfig.
"""
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

TREE = Path.cwd().resolve()
DEVICE = Path(os.environ.get('UNIXNU_DEVICE') or '').resolve()
if not (DEVICE / 'board.toml').is_file():
    raise SystemExit(f'build-elden-adreno830: UNIXNU_DEVICE does not name the board directory ({DEVICE})')

SOURCE = DEVICE / 'drivers/adreno830'
OUT = TREE / 'build/adreno830'
RECORD_DIR = Path('build/xnu/ios-obj/DEVELOPMENT_ARM64_BCM2837')
CXX_RECORD = RECORD_DIR / 'iokit/DEVELOPMENT/IOPlatformExpert.cpo.json'
C_RECORD = RECORD_DIR / 'bsd/DEVELOPMENT/bsd_init.o.json'
WARNINGS = ['-Wall', '-Wextra', '-Werror', '-Wno-unused-parameter', '-Wno-c99-designator', '-Wno-reorder-init-list',
            '-Wno-deprecated-enum-enum-conversion', '-Wno-unnecessary-virtual-specifier',
            '-Wno-unused-but-set-variable', '-Wno-deprecated-declarations', '-Wno-sign-compare', '-Wno-sign-conversion',
            '-Wno-shorten-64-to-32']

BOARD_SOURCES = [
    ('cxx', 'EldenAdreno830MetalBoard.cpp'),
    ('cxx', 'board/EldenAdreno830MetalPanel.cpp'),
    ('c', 'board/EldenAdreno830MetalPattern.c'),
    ('c', 'board/EldenAdreno830MetalPlatform.c'),
]


def run(cmd, **kw):
    print('+', ' '.join(str(x) for x in cmd), flush=True)
    subprocess.run([str(x) for x in cmd], check=True, **kw)


def load_record(relative):
    path = TREE / relative
    if not path.is_file():
        raise SystemExit(f'build-elden-adreno830: {path} missing (bootstrap pass must run first)')
    return json.loads(path.read_text().strip().rstrip(','))


def command(record, source, obj, includes):
    result, args, i = [], record['arguments'], 0
    while i < len(args):
        value = args[i]
        if value == record['file']:
            result.append(str(source))
        elif value == '-o':
            result += ['-o', str(obj)]
            i += 1
        elif value in ('-MF', '-MJ', '-MT', '-MQ'):
            i += 1
        elif value == '-Xclang' and i + 1 < len(args) and args[i + 1].startswith('-W'):
            i += 1
        elif not value.startswith('-W'):
            result.append(value)
        i += 1
    return result + WARNINGS + includes


def main():
    if not SOURCE.is_dir():
        raise SystemExit(f'build-elden-adreno830: {SOURCE} missing (stage drivers/adreno830 into the board)')
    if not (SOURCE / 'EldenAdreno830MetalFirmware.h').is_file():
        raise SystemExit('build-elden-adreno830: EldenAdreno830MetalFirmware.h missing; '
                         'run tools/gen-firmware-headers.py before the kernel build')
    # AdrenoMetal's OriginalAcceleratorABI.h is needed for the accelerator binding; the generic
    # component has a payload-stage build recipe that is not part of this kernel-only archive plan,
    # so link its source directory into the tree directly instead of selecting it as a component.
    metal = TREE / 'drivers/AdrenoMetal'
    if not (metal / 'OriginalAcceleratorABI.h').is_file():
        unixnu_src = Path(os.environ.get('UNIXNU_SRC_DIR') or (TREE.parents[4] / 'unixnu')).resolve()
        candidate = unixnu_src / 'drivers/AdrenoMetal'
        if not (candidate / 'OriginalAcceleratorABI.h').is_file():
            raise SystemExit('build-elden-adreno830: AdrenoMetal/OriginalAcceleratorABI.h missing in tree and in '
                             f'UniXNU clone ({candidate}); check submodules and UNIXNU_SRC_DIR')
        metal.parent.mkdir(parents=True, exist_ok=True)
        if metal.is_symlink() or metal.exists():
            metal.unlink()
        metal.symlink_to(candidate)

    # The generic builder only checks that the platform kit directory exists; the SM8750 headers
    # live in drivers/adreno830/platform/sm8750 itself.
    (TREE / 'kits/Sm8750Platform').mkdir(parents=True, exist_ok=True)
    # The accelerator ABI plan (original IOAcceleratorES layout of this exact 24B156 kernelcache).
    plan_src = SOURCE / 'abi/ioaccelerator-base-abi-24B156.json'
    plan_dst = TREE / 'scripts/data/ioaccelerator-base-abi.json'
    plan_dst.parent.mkdir(parents=True, exist_ok=True)
    if not plan_dst.is_file():
        shutil.copyfile(plan_src, plan_dst)

    generic = [sys.executable, SOURCE / 'scripts/build-adreno830.py', '--tree', TREE, '--source', SOURCE, '--out', OUT]
    # Sources that postdate the generic recipe's explicit lists (e.g. A830Preempt.cpp from the
    # Round 41/42 scheduler work) are passed through --extra instead of editing the upstream list.
    listed = (SOURCE / 'scripts/build-adreno830.py').read_text()
    for extra_name in ('A830Preempt.cpp',):
        if (SOURCE / extra_name).is_file() and f"'{extra_name}'" not in listed:
            generic += ['--extra', extra_name]
    run(generic)

    core = OUT / 'libAdreno830.a'
    target = OUT / 'libEldenAdreno830Metal.a'
    if not core.is_file():
        raise SystemExit(f'build-elden-adreno830: {core} was not produced')
    shutil.copyfile(core, target)

    cxx_record, c_record = load_record(CXX_RECORD), load_record(C_RECORD)
    includes = ['-I', str(SOURCE), '-I', str(SOURCE / 'platform/sm8750'), '-I', str(SOURCE / 'board'),
                '-I', str(TREE / 'kits/ArmSmmu4K'), '-I', str(TREE / 'kits/AdrenoPM4'),
                '-I', str(TREE / 'kits/Sm8750Platform'), '-I', str(TREE / 'drivers/AdrenoMetal'),
                '-I', str(TREE / '.cache/xnu-work/osfmk')]
    objdir = OUT / 'obj/board'
    objdir.mkdir(parents=True, exist_ok=True)
    objects = []
    for kind, relative in BOARD_SOURCES:
        src = SOURCE / relative
        if not src.is_file():
            raise SystemExit(f'build-elden-adreno830: {src} missing')
        obj = objdir / (src.stem + ('.o' if kind == 'cxx' else '.board.o'))
        record = cxx_record if kind == 'cxx' else c_record
        run(command(record, src, obj, includes), cwd=record['directory'])
        objects.append(obj)
    run(['xcrun', 'ar', 'rcs', target, *objects])
    members = subprocess.run(['xcrun', 'ar', 't', target], check=True, capture_output=True, text=True).stdout.split()
    print(f'build-elden-adreno830: {target} ({len(members)} members)')


if __name__ == '__main__':
    main()
