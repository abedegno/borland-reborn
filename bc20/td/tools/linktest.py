"""Which linker? Link a small program with one overlay with the TLINKs we have, and compare the marks they leave.

    ../../.venv/bin/python tools/linktest.py

Prints for each: the count of INT 3Fh and INT 0FEh in the file, and the 8 bytes at 1Ch, where TLINK signs. TD.EXE has
INT 0FEh in its stubs and 01 00 FB 30 6A 72 00 00. Works in build/linktest."""
import importlib.util, os, shutil, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image
spec = importlib.util.spec_from_file_location('tdremote_build', os.path.join(image.R, '..', 'tdremote', 'tools', 'build.py'))
trb = importlib.util.module_from_spec(spec); spec.loader.exec_module(trb)
lib = trb.lib
B = os.path.join(image.R, 'build', 'linktest')


def show(what, path):
    d = open(path, 'rb').read()
    print('%-22s INT 3Fh %4d  INT 0FEh %4d  %s' % (what, d.count(b'\xcd\x3f'), d.count(b'\xcd\xfe'), d[0x1c:0x24].hex(' ')))


def main():
    shutil.rmtree(B, ignore_errors=True); os.makedirs(B)
    open(os.path.join(B, 'A.C'), 'w').write('extern int b(int);\nmain(){ return b(3); }\n')
    open(os.path.join(B, 'B.C'), 'w').write('int b(int x){ return x * 2; }\n')
    show('TD.EXE', image.TD)
    for box in ('TC100', 'TC101', 'BC20'):
        for n, switch in enumerate(('', '/o#fe')):
            files = [os.path.join(B, 'A.C'), os.path.join(B, 'B.C'), lib.tool('TC100', 'TCC.EXE'), lib.tool(box, 'TLINK.EXE')] + \
                    [os.path.join(lib.TC, 'TC100', 'LIB', f) for f in ('C0M.OBJ', 'CM.LIB', 'OVERLAY.LIB')]
            out = os.path.join(B, box + str(n))
            trb.dos(out, [x for f in files for x in ('-f', f)], ['TCC -c -mm -Y A.C B.C', 'TLINK %s C0M A /o B, T, T, OVERLAY CM' % switch], ['T.EXE'])
            show('TLINK of %s %s' % (box, switch), os.path.join(out, 'T.EXE'))


if __name__ == '__main__':
    if sys.argv[1:]:
        sys.exit(__doc__)
    main()
