#!/usr/bin/env python3
"""Install the Borland toolchains this repository needs from the WinWorld downloads.

    python3 scripts/setup-toolchains.py --bc20 PATH --tc201 PATH [--tc101 PATH]
                                        [--tc100 PATH] [--tasm101 PATH]
                                        [--tp55 PATH] [--tp60 PATH]
                                        [--bc30 PATH] [--freedos PATH]

PATH is the downloaded .7z archive, or a folder holding its floppy images:
  --bc20   Borland C++ 2.0, the "Borland CPP 2.0 (1991) (3.5-720k)" set (DISK01.IMG ... DISK11.IMG)
           https://winworldpc.com/product/borland-c/20
  --tc201  Borland Turbo C 2.01, 3.5" 720k images (Compiler.img, Header.img, ...)
           https://winworldpc.com/product/borland-turbo-c/2x
  --tc15   Borland Turbo C 1.5, the "Borland Turbo C 1.5 (5.25)" set
           For one file of the library in bc30/bcc.
  --tc101  Borland Turbo C++ 1.01, the "Borland Turbo C++ 1.01 (3.5)" set (Disk01.img ... Disk04.img)
           https://winworldpc.com/product/turbo-c/1x
           Only the Borland C++ 2.0 utilities (bc20/touch and the others) need it: Borland built
           them with Turbo C++.
  --tc100  Borland Turbo C++ 1.00, the "Borland Turbo CPP 1.00 (5.25-360k)" set
           https://winworldpc.com/product/turbo-c/1x
           For bc20/tdump, bc20/tdstrip and bc20/tdrf.
  --tasm101  Turbo Assembler 1.01, the "Borland Turbo Assembler 1.01 (5.25-360k)" set
           https://winworldpc.com/product/turbo-assembler/1x
           Only TASM.EXE is installed, for bc20/rtl/tools/overlay101.py.
  --tp55   Turbo Pascal 5.5, the "Turbo Pascal 5.5 (5.25)" set
  --tp60   Turbo Pascal 6.0, the "Borland Turbo Pascal 6.0 (10-23-1990) (3.5-720k)" set
           https://winworldpc.com/product/turbo-pascal/5x and .../6x
           Only TPC.EXE and TURBO.TPL are installed, for bc20/tdmem and bc20/tddev (5.5) and
           bc20/tdmap and bc20/tdpack (6.0).
  --bc30   Borland C++ 3.0, the "Borland CPP 3.0 (3.5-1.44mb)" set (disk01.img ... disk08.img)
           https://winworldpc.com/product/borland-c/30
           Only its DPMI host is installed, which bc20/tasmx's padded-build test runs TASMX on.
  --freedos  FreeDOS 1.3's Floppy Edition, FD13-FloppyEdition.zip (or its 144m/x86BOOT.img)
           https://www.freedos.org/download/
           Only the boot floppy is installed, which the tests that run in QEMU start from
           (bc20/tkernel and bc20/xloader; bc20/tools/qemudos.py).
Each product is unpacked into its folder of toolchains/ (BC20, TC201, TC101, ...) at the
repository root, and every file is checked against scripts/toolchain-manifest.sha256: the
builds reproduce the originals byte for byte only with exactly these compilers, assemblers,
linkers, libraries and headers. Products can be installed in separate runs.
Needs: 7z (p7zip) for .7z archives, mtools (mcopy, mdir) and unzip.

Borland's installer splits some archives across disks (CMDLINE.CA1 on disk 3, CMDLINE.CA2 on
disk 8): each part is a 4-byte header followed by a piece of an ordinary ZIP, so the parts are
joined without their headers and unzipped; no DOS installer is run."""
import argparse
import os
import hashlib
import shutil
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / 'toolchains'
MANIFEST = Path(__file__).with_name('toolchain-manifest.sha256')
REQUIRED = {'BC20/BIN/BCC.EXE', 'BC20/BIN/TASM.EXE', 'BC20/BIN/TLINK.EXE', 'BC20/LIB/CS.LIB',
            'TC201/BIN/TCC.EXE', 'TC201/BIN/CPP.EXE', 'TC201/BIN/TLINK.EXE',
            'TC201/LIB/C0T.OBJ', 'TC20/LIB/CS.LIB', 'TC20/LIB/CC.LIB', 'TC20/LIB/C0L.OBJ', 'TC20/LIB/CL.LIB', 'TC101/EXAMPLES/GREP2MSG.C', 'TC101/EXAMPLES/TASM2MSG.C', 'TC20/BIN/TCC.EXE', 'TC15/BIN/TCC.EXE',
            'TC101/BIN/TCC.EXE', 'TC101/BIN/TLINK.EXE', 'TC101/LIB/CS.LIB', 'TC101/STARTUP/C0.ASM',
            'TC100/BIN/TCC.EXE', 'TC100/BIN/TLINK.EXE', 'TC100/LIB/CL.LIB', 'TC100/LIB/CM.LIB', 'TC100/LIB/C0L.OBJ', 'TASM101/BIN/TASM.EXE',
            'TP55/TPC.EXE', 'TP55/TURBO.TPL', 'TP60/TPC.EXE', 'TP60/TURBO.TPL',
            'BC30/BIN/DPMIRES.EXE', 'BC30/BIN/DPMI16BI.OVL', 'BC30/BIN/DPMILOAD.EXE', 'FREEDOS/X86BOOT.IMG'}
# which projects need each product
NEEDED_BY = {'TC15': 'bc30/bcc', 'TC20': 'TOUCH.COM, MAKE.EXE, CPP.EXE, TEMC.EXE and the message filters of Turbo C++ 1.01 (tc101)', 'BC20': 'every project', 'TC201': 'bc20/bcc, bc20/cpp, bc20/tlib, bc20/objxref, bc20/td, and GRAPHICS.LIB of Turbo C++ 1.01 (bc20/rtl)', 'TC101': 'the Borland C++ 2.0 utilities (bc20/touch, bc20/tlib, bc20/make)',
             'TC100': 'bc20/td, bc20/tdump, bc20/tdstrip, bc20/tdrf, bc20/tdconvrt, bc20/tdremote, bc20/tfremote, bc20/td286ins', 'TASM101': 'bc20/rtl: tools/overlay101.py, and OVERLAY.LIB and GRAPHICS.LIB of Turbo C++ 1.01',
             'TP55': 'bc20/tdmem, bc20/tddev, tc101/tour', 'TP60': 'bc20/tdmap, bc20/tdpack, tc101/tour',
             'BC30': "bc30, and bc20/tasmx's make padtest", 'FREEDOS': "bc20/tkernel's and bc20/xloader's make padtest"}


def die(msg):
    sys.exit('setup-toolchains: ' + msg)


def need(tool):
    if shutil.which(tool) is None:
        die(f'{tool} is needed (see docs/SETUP.md)')


def images(path, work):
    """the floppy images of a download (.7z or folder), extracted under work"""
    p = Path(path).expanduser()
    if p.is_file():
        need('7z')
        out = work / p.stem
        subprocess.run(['7z', 'x', '-y', f'-o{out}', str(p)], check=True, capture_output=True)
        p = out
    imgs = sorted(q for q in p.rglob('*') if q.suffix.lower() == '.img')
    if not imgs:
        die(f'no .img floppy images found in {path}')
    return imgs


def copy_all(img, out):
    """every file of a FAT floppy image into out (mtools, recursive)"""
    need('mcopy')
    out.mkdir(parents=True, exist_ok=True)
    subprocess.run(['mcopy', '-s', '-n', '-o', '-i', str(img), '::*', str(out)], check=True, capture_output=True)


def unzip(archive, out, members=None):
    need('unzip')
    out.mkdir(parents=True, exist_ok=True)
    cmd = ['unzip', '-o', '-qq', '-C', str(archive)] + (members or []) + ['-d', str(out)]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode not in (0, 1, 11):      # 11: some of the named members are not in this archive
        die(f'unzip {archive.name} failed: {r.stderr.strip()}')


def find(root, name):
    hits = [p for p in root.rglob('*') if p.name.upper() == name.upper()]
    return hits[0] if hits else None


def setup_bc20(path, work):
    disks = work / 'bc20-disks'
    for img in images(path, work):
        copy_all(img, disks / img.stem.upper())
    bc = DEST / 'BC20'
    for sub in ('BIN', 'INCLUDE', 'LIB', 'STARTUP'):
        (bc / sub).mkdir(parents=True, exist_ok=True)
    # the command-line tools: CMDLINE.CA1 + CMDLINE.CA2, a ZIP split across two disks
    ca1, ca2 = find(disks, 'CMDLINE.CA1'), find(disks, 'CMDLINE.CA2')
    if not ca1 or not ca2:
        die('CMDLINE.CA1/CMDLINE.CA2 not found: is this the 3.5" "Borland CPP 2.0 (1991)" set?')
    joined = work / 'CMDLINE.ZIP'
    joined.write_bytes(ca1.read_bytes()[4:] + ca2.read_bytes()[4:])
    unzip(joined, bc / 'BIN')
    # the run-time libraries of every memory model, and the startup code's source
    for name, sub in (('TASM.ZIP', 'BIN'), ('BIN.ZIP', 'BIN'), ('BCC.ZIP', 'BIN'), ('INCLUDE.ZIP', 'INCLUDE'),
                      ('SLIB.ZIP', 'LIB'), ('CLIB.ZIP', 'LIB'), ('MLIB.ZIP', 'LIB'), ('LLIB.ZIP', 'LIB'),
                      ('HLIB.ZIP', 'LIB'), ('XLIB.ZIP', 'LIB'), ('WINLIB.ZIP', 'LIB'), ('STARTUP.ZIP', 'STARTUP')):
        z = find(disks, name)
        if not z:
            die(f'{name} not found on the Borland C++ 2.0 disks')
        unzip(z, bc / sub)
    # some archives keep a SYS/ or nested folder: flatten headers that landed one level down
    for h in list((bc / 'INCLUDE').rglob('*.H')):
        if h.parent.name.upper() == 'SYS' or h.parent == bc / 'INCLUDE':
            continue
        shutil.move(str(h), bc / 'INCLUDE' / h.name)
    # INCLUDE.ZIP holds STAT.H, TIMEB.H and TYPES.H at its top level; Borland's INSTALL.EXE
    # puts them in INCLUDE\SYS (it names \SYS\STAT.H and the others), where
    # #include <sys\stat.h> finds them
    (bc / 'INCLUDE' / 'SYS').mkdir(exist_ok=True)
    for name in ('STAT.H', 'TIMEB.H', 'TYPES.H'):
        if (bc / 'INCLUDE' / name).exists():
            shutil.move(str(bc / 'INCLUDE' / name), bc / 'INCLUDE' / 'SYS' / name)
    # the programs that are not command-line tools, kept apart from BIN: the IDE and its helpers, the
    # Windows tools, Turbo Debugger and Turbo Profiler, and the disks' own programs
    ide = bc / 'IDE'
    for parts in (('BC.CA1', 'BC.CA2', 'BC.CA3'), ('WBIN.CA1', 'WBIN.CA2'), ('TD.CA1', 'TD.CA2')):
        joined = work / (parts[0].split('.')[0] + '-joined.ZIP')
        joined.write_bytes(b''.join(find(disks, p).read_bytes()[4:] for p in parts))
        unzip(joined, ide, IDE_FILES)
    for name in ('IDE.ZIP', 'TDW.ZIP', 'TPROF.ZIP', 'TDUTIL.ZIP', 'BGI.ZIP'):
        unzip(find(disks, name), ide, IDE_FILES)
    for name in ('INSTALL.EXE', 'UNZIP.EXE', 'README.COM', 'TDH386.SYS'):
        shutil.copy(find(disks, name), ide / name)
    # the graphics drivers and fonts, in a directory of their own as Borland's installer has them (bc20/bgi)
    (bc / 'BGI').mkdir(exist_ok=True)
    unzip(find(disks, 'BGI.ZIP'), bc / 'BGI', ['*.BGI', '*.CHR'])
    install_examples(disks, bc)


IDE_FILES = ['*.EXE', '*.COM', '*.OVY', '*.DLL', 'RCPP.ERR']      # RCPP.ERR: the resource compiler's messages


# Borland's example programs and class library: source the modding build's tests compile
# (bc20/bcc/tools/modtest.py, bc20/bcc/tests/modbuild/BORLAND.TSV).  Only the C and C++ sources
# and headers are installed, where Borland's installer puts them; WINCLUDE.ZIP holds
# WINDOWS.H, which the Windows examples include.
EXAMPLES = [('EXAMPLES.ZIP', 'EXAMPLES'), ('WEXAMPLE.ZIP', 'EXAMPLES/WIN'),
            ('CHAPXMPL.ZIP', 'EXAMPLES/CHAPXMPL'), ('TCALC.ZIP', 'EXAMPLES/TCALC'),
            ('BGI.ZIP', 'EXAMPLES/BGI'), ('TFEXMPL.ZIP', 'EXAMPLES/TF'),
            ('TDEXMPL.ZIP', 'EXAMPLES/TD'), ('TDWEXMPL.ZIP', 'EXAMPLES/TDW'),
            ('CLASSSRC.ZIP', 'CLASSLIB/SOURCE'), ('CLASSINC.ZIP', 'CLASSLIB/INCLUDE'),
            ('CLASSEXM.ZIP', 'CLASSLIB/EXAMPLES'), ('WINCLUDE.ZIP', 'INCLUDE')]


def install_examples(disks, bc):
    for name, sub in EXAMPLES:
        z = find(disks, name)
        if not z:
            die(f'{name} not found on the Borland C++ 2.0 disks')
        (bc / sub).mkdir(parents=True, exist_ok=True)
        unzip(z, bc / sub, ['*.C', '*.CPP', '*.H', '*.HPP'])


def setup_tc15(path, work):
    """Turbo C 1.5: its compiler and headers (searchpath() in the library of Borland C++ 3.0's BCC.EXE)"""
    disks = work / 'tc15-disks'
    for img in images(path, work):
        copy_all(img, disks / img.stem.upper())
    tc = DEST / 'TC15'
    for sub in ('BIN', 'INCLUDE'):
        (tc / sub).mkdir(parents=True, exist_ok=True)
    for name in ('TCC.EXE', 'CPP.EXE', 'TLINK.EXE'):
        f = find(disks, name)
        if not f:
            die(f'{name} not found on the Turbo C 1.5 disks')
        shutil.copy(f, tc / 'BIN' / name)
    for h in disks.rglob('*'):
        if h.is_file() and h.suffix.upper() == '.H' and h.parent.name.upper() != 'SYS':
            shutil.copy(h, tc / 'INCLUDE' / h.name.upper())


def setup_tc20(path, work):
    """Turbo C 2.0: its libraries (tc101's TOUCH.COM is linked with CS.LIB, MAKE.EXE with CC.LIB), its
    startup modules (the message filters of Turbo C++ 1.0x have C0L.OBJ)
    and its compiler (the heap and run-time files of Turbo C++ 1.01's CPP.EXE)"""
    disks = work / 'tc20-disks'
    for img in images(path, work):
        copy_all(img, disks / img.stem.upper())
    for z in list(disks.rglob('*')):
        if z.suffix.upper() == '.ZIP' and zipfile.is_zipfile(z):
            unzip(z, z.parent)
    lib = DEST / 'TC20' / 'LIB'
    lib.mkdir(parents=True, exist_ok=True)
    if not find(disks, 'CS.LIB'):
        die('CS.LIB not found on the Turbo C 2.0 disks')
    for f in disks.rglob('*'):
        name = f.name.upper()
        if f.is_file() and (name.endswith('.LIB') or (name.startswith('C0') and name.endswith('.OBJ'))):
            shutil.copy(f, lib / name)
        elif f.is_file() and f.suffix.upper() == '.H' and f.parent.name.upper() != 'SYS':
            (DEST / 'TC20' / 'INCLUDE').mkdir(exist_ok=True)
            shutil.copy(f, DEST / 'TC20' / 'INCLUDE' / f.name.upper())
    (DEST / 'TC20' / 'BIN').mkdir(exist_ok=True)
    for name in ('TCC.EXE', 'CPP.EXE', 'TLINK.EXE'):
        f = find(disks, name)
        if not f:
            die(f'{name} not found on the Turbo C 2.0 disks')
        shutil.copy(f, DEST / 'TC20' / 'BIN' / name)


def setup_tc201(path, work):
    disks = work / 'tc201-disks'
    for img in images(path, work):
        copy_all(img, disks / img.stem.upper())
    # archives on the disks, if any, are unpacked in place first
    for z in list(disks.rglob('*')):
        if z.suffix.upper() == '.ZIP' and zipfile.is_zipfile(z):
            unzip(z, z.parent)
    tc = DEST / 'TC201'
    for sub in ('BIN', 'INCLUDE', 'LIB'):
        (tc / sub).mkdir(parents=True, exist_ok=True)
    for name in ('TCC.EXE', 'CPP.EXE', 'TLINK.EXE'):
        f = find(disks, name)
        if not f:
            die(f'{name} not found on the Turbo C 2.01 disks')
        shutil.copy(f, tc / 'BIN' / name)
    # the startup modules and libraries (bc20/objxref links Turbo C 2.01's own C0C.OBJ and CC.LIB)
    for f in disks.rglob('*'):
        n = f.name.upper()
        if f.is_file() and (n.endswith('.LIB') or (n.startswith('C0') and n.endswith('.OBJ'))):
            shutil.copy(f, tc / 'LIB' / n)
    for h in disks.rglob('*'):
        if h.suffix.upper() == '.H':
            target = tc / 'INCLUDE' / ('SYS' if h.parent.name.upper() == 'SYS' else '') / h.name.upper()
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(h, target)


# Turbo C++ 1.01's archives, spread over its four disks: the compiler and tools, headers,
# startup code and the libraries of every memory model (XLIB: OVERLAY.LIB, the maths
# emulator, WILDARGS.OBJ). Files go where Turbo C++'s INSTALL puts them.
TC101_ZIPS = ('TCC', 'BIN1', 'BIN2', 'INCLUDE', 'STARTUP', 'SLIB', 'CLIB', 'MLIB', 'LLIB', 'HLIB', 'XLIB')
TC101_DIRS = {'.EXE': 'BIN', '.COM': 'BIN', '.H': 'INCLUDE', '.OBJ': 'LIB', '.LIB': 'LIB',
              '.ASM': 'STARTUP', '.ASI': 'STARTUP', '.BAT': 'STARTUP'}


def message_filters(disks, tc):
    """the C sources of GREP2MSG.EXE and TASM2MSG.EXE, which Borland shipped as examples"""
    z = find(disks, 'EXAMPLES.ZIP')
    if not z:
        die('EXAMPLES.ZIP not found on the Turbo C++ disks')
    (tc / 'EXAMPLES').mkdir(parents=True, exist_ok=True)
    unzip(z, tc / 'EXAMPLES', ['GREP2MSG.C', 'TASM2MSG.C', 'FILTER.H'])


def installer_and_bgiobj(disks, tc):
    """INSTALL.EXE and BGIOBJ.EXE (in BGI.ZIP), to compare with: beside the IDE, as for Borland C++ 2.0"""
    installer, z = find(disks, 'INSTALL.EXE'), find(disks, 'BGI.ZIP')
    if not installer or not z:
        die('INSTALL.EXE or BGI.ZIP not found on the Turbo C++ disks')
    (tc / 'IDE').mkdir(parents=True, exist_ok=True)
    shutil.copy(installer, tc / 'IDE' / 'INSTALL.EXE')
    unzip(z, tc / 'IDE', ['BGIOBJ.EXE'])


def setup_tc101(path, work):
    disks = work / 'tc101-disks'
    for img in images(path, work):
        copy_all(img, disks / img.stem.upper())
    files = work / 'tc101-files'
    for name in TC101_ZIPS:
        z = find(disks, name + '.ZIP')
        if not z:
            die(f'{name}.ZIP not found on the Turbo C++ 1.01 disks')
        unzip(z, files)
    tc = DEST / 'TC101'
    for f in files.rglob('*'):
        sub = TC101_DIRS.get(f.suffix.upper()) if f.is_file() else None
        if not sub:
            continue
        # <sys\stat.h> and the others live in INCLUDE\SYS
        if sub == 'INCLUDE' and f.name.upper() in ('STAT.H', 'TIMEB.H', 'TYPES.H'):
            sub = 'INCLUDE/SYS'
        (tc / sub).mkdir(parents=True, exist_ok=True)
        shutil.copy(f, tc / sub / f.name.upper())
    # the IDE, in a directory of its own as for Borland C++ 2.0; its archive is in two parts with a 4-byte header each
    joined = work / 'TC-joined.ZIP'
    joined.write_bytes(b''.join(find(disks, p).read_bytes()[4:] for p in ('TC.CA1', 'TC.CA2')))
    unzip(joined, tc / 'IDE', ['TC.EXE'])
    message_filters(disks, tc)
    installer_and_bgiobj(disks, tc)
    # the program that starts the guided tour, to compare with
    tour = find(disks, 'TOUR.ZIP')
    if not tour:
        die('TOUR.ZIP not found on the Turbo C++ 1.01 disks')
    unzip(tour, tc / 'TOUR', ['TCTOUR.EXE'])


def setup_tc100(path, work):
    disks = work / 'tc100-disks'
    for img in images(path, work):
        copy_all(img, disks / img.stem.upper())
    parts = [('TCC', 'BIN'), ('BIN1', 'BIN'), ('BIN2', 'BIN'), ('INCLUDE', 'INCLUDE'), ('STARTUP', 'STARTUP')]
    for name, sub in parts + [(m + 'LIB', 'LIB') for m in 'SMCLHX']:
        z = find(disks, name + '.ZIP')
        if not z:
            die(f'{name}.ZIP not found on the Turbo C++ 1.00 disks')
        files = work / 'tc100-files' / name
        unzip(z, files)
        for f in files.rglob('*'):
            if not f.is_file() or (sub == 'BIN' and f.suffix.upper() not in ('.EXE', '.COM')):
                continue
            to = DEST / 'TC100' / sub
            if sub == 'INCLUDE' and f.name.upper() in ('STAT.H', 'TIMEB.H', 'TYPES.H'):
                to = to / 'SYS'
            to.mkdir(parents=True, exist_ok=True)
            shutil.copy(f, to / f.name.upper())
    message_filters(disks, DEST / 'TC100')
    installer_and_bgiobj(disks, DEST / 'TC100')


def setup_tasm101(path, work):
    disks = work / 'tasm101-disks'
    for img in images(path, work):
        copy_all(img, disks / img.stem.upper())
    f = find(disks, 'TASM.EXE')
    if not f:
        die('TASM.EXE not found on the Turbo Assembler 1.01 disks')
    (DEST / 'TASM101' / 'BIN').mkdir(parents=True, exist_ok=True)
    shutil.copy(f, DEST / 'TASM101' / 'BIN' / 'TASM.EXE')


def setup_pascal(path, work, name):
    """the command-line compiler and its library of units, loose on the disks or in a ZIP"""
    disks = work / (name + '-disks')
    for img in images(path, work):
        copy_all(img, disks / img.stem.upper())
    for z in [p for p in disks.rglob('*') if p.suffix.upper() == '.ZIP']:
        unzip(z, work / (name + '-files'), ['TPC.EXE', 'TURBO.TPL'])
    for wanted in ('TPC.EXE', 'TURBO.TPL'):
        f = find(work / (name + '-files'), wanted) or find(disks, wanted)
        if not f:
            die(f'{wanted} not found on the {name} disks')
        (DEST / name).mkdir(parents=True, exist_ok=True)
        shutil.copy(f, DEST / name / wanted)


# Borland C++ 3.0's DPMI host (BC 2.0's own DPMILOAD.EXE has no server with it)
# where the archives of Borland C++ 3.0 go: as setup_bc20 has them, what runs at the command line in BIN, all
# other programs in IDE. An archive split over several disks is named without its .CA number.
BC30_PLACES = [
    ('BIN', ['*.EXE', '*.COM', '*.DLL', '*.OVL', '*.MSG'], ['CMDLINE', 'BIN', 'TASM']),
    ('IDE', ['*.EXE', '*.COM', '*.DLL', '*.SYS', 'RCPP.ERR'], ['BC', 'IDE', 'WBIN', 'TD', 'TDW', 'TDUTIL', 'TPROF', 'TPROFW', 'BGI', 'RW', 'BWCC', 'BINDLL', 'WHELP1']),
    ('BGI', ['*.BGI', '*.CHR'], ['BGI']),
    ('LIB', ['*.LIB', '*.OBJ'], ['SLIB', 'CLIB', 'MLIB', 'LLIB', 'HLIB', 'XLIB', 'WINLIB', 'CLASSLIB', 'RWBCLIB']),
    ('STARTUP', [], ['STARTUP']),
    ('CLASSLIB', ['MAKEFILE'], ['CLASSBLD']), ('CLASSLIB/SOURCE', [], ['CLASSSRC']), ('CLASSLIB/INCLUDE', [], ['CLASSINC']),      # bc20/rtl/tools/classlib.py
    ('EXAMPLES', ['*MSG.C', 'FILTER.H'], ['EXAMPLES']),         # the message filters' source (bc20/msgfilters)
    ('INCLUDE', ['*.H'], ['INCLUDE', 'WINCLUDE', 'RWBCINC'])]


def setup_bc30(path, work):
    disks = work / 'bc30-disks'
    for img in images(path, work):
        copy_all(img, disks / img.stem.upper())
    bc = DEST / 'BC30'
    for sub, members, archives in BC30_PLACES:
        for name in archives:
            z = find(disks, name + '.ZIP')
            if not z:
                parts = sorted((p for p in disks.rglob('*') if p.stem.upper() == name and p.suffix.upper().startswith('.CA')), key=lambda p: p.suffix)
                if not parts:
                    die(f'{name}.ZIP not found: is this the 3.5" "Borland CPP 3.0" set?')
                z = work / (name + '-joined.ZIP')
                z.write_bytes(b''.join(p.read_bytes()[4:] for p in parts))
            unzip(z, bc / sub, members)
    # these are included as <sys/stat.h> and so on
    (bc / 'INCLUDE' / 'SYS').mkdir(exist_ok=True)
    for name in ('STAT.H', 'TIMEB.H', 'TYPES.H', 'LOCKING.H'):
        if (bc / 'INCLUDE' / name).exists():
            shutil.move(str(bc / 'INCLUDE' / name), bc / 'INCLUDE' / 'SYS' / name)
    for name in ('INSTALL.EXE', 'UNZIP.EXE', 'README.COM'):
        shutil.copy(find(disks, name), bc / 'IDE' / name)


def setup_freedos(path, work):
    p = Path(path).expanduser()
    if p.is_file() and zipfile.is_zipfile(p):
        with zipfile.ZipFile(p) as z:
            hits = [n for n in z.namelist() if n.lower() == '144m/x86boot.img']
            if not hits:
                die(f'no 144m/x86BOOT.img in {p.name}: is it FD13-FloppyEdition.zip?')
            data = z.read(hits[0])
    elif p.is_file():
        data = p.read_bytes()
    else:
        die(f'{path} is not a file')
    (DEST / 'FREEDOS').mkdir(parents=True, exist_ok=True)
    (DEST / 'FREEDOS' / 'X86BOOT.IMG').write_bytes(data)


def verify():
    bad, missing, ok = [], [], 0
    absent = set()
    for line in MANIFEST.read_text().splitlines():
        sha, rel = line.split(None, 1)
        p = DEST / rel
        product = rel.split('/')[0]
        if not (DEST / product).is_dir():
            absent.add(product)
            continue
        if not p.exists():
            (bad if rel in REQUIRED else missing).append(rel + ' (missing)')
            continue
        if hashlib.sha256(p.read_bytes()).hexdigest() != sha:
            bad.append(rel + ' (differs)')
        else:
            ok += 1
    for m in missing:
        print('note: optional file not installed:', m)
    for product in sorted(absent):
        print(f'note: {product} is not installed (needed by {NEEDED_BY.get(product, "?")})')
    if bad:
        die('these files do not match the manifest:\n  ' + '\n  '.join(bad) +
            '\nThe build needs exactly the WinWorld releases named in docs/SETUP.md.')
    print(f'toolchains: {ok} files verified in {DEST}')


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--bc20', help='Borland C++ 2.0 download (.7z) or folder of its floppy images')
    ap.add_argument('--tc201', help='Turbo C 2.01 download (.7z) or folder of its floppy images')
    ap.add_argument('--tc15', help='Turbo C 1.5 download (.7z) or folder of its floppy images (for bc30/bcc)')
    ap.add_argument('--tc20', help='Turbo C 2.0 download (.7z) or folder of its floppy images (its libraries and compiler)')
    ap.add_argument('--tc101', help='Turbo C++ 1.01 download (.7z) or folder of its floppy images')
    ap.add_argument('--tc100', help='Turbo C++ 1.00 download (.7z) or folder of its floppy images')
    ap.add_argument('--tasm101', help='Turbo Assembler 1.01 download (.7z) or folder of its floppy images (TASM.EXE only)')
    ap.add_argument('--tp55', help='Turbo Pascal 5.5 download (.7z) or folder of its floppy images (TPC.EXE and TURBO.TPL only)')
    ap.add_argument('--tp60', help='Turbo Pascal 6.0 download (.7z) or folder of its floppy images (TPC.EXE and TURBO.TPL only)')
    ap.add_argument('--bc30', help='Borland C++ 3.0 download (.7z) or folder of its floppy images (its DPMI host only)')
    ap.add_argument('--freedos', help="FreeDOS 1.3's FD13-FloppyEdition.zip (its boot floppy only)")
    ap.add_argument('--verify-only', action='store_true', help='only check an existing toolchains/ folder')
    a = ap.parse_args()
    if not a.verify_only:
        if not (a.bc20 or a.tc201 or a.tc20 or a.tc15 or a.tc101 or a.tc100 or a.tasm101 or a.tp55 or a.tp60 or a.bc30 or a.freedos):
            ap.error('name at least one of --bc20, --tc201, --tc20, --tc15, --tc101, --tc100, --tasm101, --tp55, --tp60, --bc30 and --freedos (or --verify-only)')
        with tempfile.TemporaryDirectory() as tmp:
            if a.bc20:
                setup_bc20(a.bc20, Path(tmp))
            if a.tc201:
                setup_tc201(a.tc201, Path(tmp))
            if a.tc15:
                setup_tc15(a.tc15, Path(tmp))
            if a.tc20:
                setup_tc20(a.tc20, Path(tmp))
            if a.tc101:
                setup_tc101(a.tc101, Path(tmp))
            if a.tc100:
                setup_tc100(a.tc100, Path(tmp))
            if a.tasm101:
                setup_tasm101(a.tasm101, Path(tmp))
            if a.tp55:
                setup_pascal(a.tp55, Path(tmp), 'TP55')
            if a.tp60:
                setup_pascal(a.tp60, Path(tmp), 'TP60')
            if a.bc30:
                setup_bc30(a.bc30, Path(tmp))
            if a.freedos:
                setup_freedos(a.freedos, Path(tmp))
    verify()
    link_projects()


def link_projects():
    """Each version's directory (one holding an exhume.toml) refers to its toolchain as
    toolchain/: point that at the shared toolchains/ folder."""
    for cfg in sorted(c for depth in ('*', '*/*', '*/*/*') for c in ROOT.glob(depth + '/exhume.toml')
                      if 'build' not in c.parts):
        if cfg.parts[len(ROOT.parts)] == 'exhume':
            continue
        link = cfg.parent / 'toolchain'
        if link.is_symlink() or link.exists():
            continue
        target = Path(os.path.relpath(ROOT / 'toolchains', cfg.parent))
        link.symlink_to(target, target_is_directory=True)
        print(f'linked {link.relative_to(ROOT)} -> {target}')


if __name__ == '__main__':
    main()
