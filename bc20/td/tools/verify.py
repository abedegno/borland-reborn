"""exhume's verify.py, with one more rule. An overlaid function that its own file calls can have two addresses: the one in
the overlay, for a far call that the linker made near, and its entry in the overlay's stub. PARSER.C has such a call. They
are one function when the entry in the program leads to that place, and then the name has the address of the entry.

And with the switch -B the assembler writes the object, so the publics come in its order and not by the compiler's key. For
such a source the order in the object itself is compared.

A near datum of TD.EXE whose segment another fixup takes from DGROUP is the same datum. And inline assembler that names a
variable of its file without DGROUP: gets the offset from the paragraph where _BSS begins (KEYHOOK.C has this bug).

    ../../.venv/bin/python tools/verify.py src/FILE.C [--update] --config exhume.toml"""
import os, runpy, sys
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
E = os.path.join(R, '..', '..', 'exhume', 'tools')
sys.path[:0] = [E]
import importlib.util
s = importlib.util.spec_from_file_location('exhume_verify', os.path.join(E, 'verify.py'))
V = importlib.util.module_from_spec(s); s.loader.exec_module(V)
s = importlib.util.spec_from_file_location('td_image', os.path.join(R, 'tools', 'image.py'))
I = importlib.util.module_from_spec(s); s.loader.exec_module(I)
theirs = V.update


def place(text, im):
    """the (segment, offset) of the code at an address as symbols.tsv writes it"""
    p = text.split(':')
    if p[0] == 'OVL':
        return int(p[1], 16), int(p[2], 16)
    return tuple(im.resolve(int(p[0], 16), int(p[1], 16), False) or ()) if len(p) == 2 and p[0] != 'DS' else ()


def update(syms, pubs, problems, write=True):
    syms = dict(syms); im = None
    for n, (v, k) in list(syms.items()):
        if n in pubs and V.fmt(v).startswith('OVL:') and V.fmt(v) != V.fmt(pubs[n]):
            im = im or I.Image(I.program_at(os.path.dirname(V.CFG.file)))
            if place(V.fmt(v), im) == place(V.fmt(pubs[n]), im):
                syms[n] = (pubs[n], k)
    return theirs(syms, pubs, problems, write)


by_name = V.stub_key


def stub_key():
    """the key for the order of the public names: with -B the place in the object, counted from its end as TLINK does"""
    src = next(a for a in sys.argv[1:] if a.upper().endswith('.C'))
    if '-B' not in (V.CFG.directives(src)[1] or '').split():
        return by_name()
    from fixups import fixups
    names = list(fixups(open(V.CFG.obj(src), 'rb').read())['pubs'])[::-1]
    return {n[1:] if n[:1] == '_' else n: k for k, n in enumerate(names)}.get


note_theirs, fixups_theirs = V.note_reference, V.fixups
BSS_FRAME = 0x7DD0              # the paragraph of the whole program's _BSS, from DGROUP on


def note_reference(syms, problems, name, val, where, aliases):
    if val[0] == 'FAR' and val[1] == V.CFG.dgroup_para:
        val = ('DS', val[2])
    return note_theirs(syms, problems, name, val, where, aliases)


def fixups(d):
    o = fixups_theirs(d)
    for f in o['fixups']:
        if f['loc'] == 1 and f['frame'][0] != 1 and f['target'][0] == 0 and o['segs'][f['target'][1]][0] == '_BSS':
            f['disp'] -= BSS_FRAME
    return o


V.note_reference, V.fixups = note_reference, fixups
V.update = update
V.stub_key = stub_key
if __name__ == '__main__':
    sys.exit(V.main())
