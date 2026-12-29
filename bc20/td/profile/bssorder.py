"""Turbo C++ 1.00 orders names as 1.01 does, by the key function of exhume's borland-tc101 profile, and makes the key of
the name as the source spells it. A pascal function stands in the object in capitals, so its name is first looked up in
../src to get its spelling back."""
import glob, importlib.util, os, re
_here = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('tc101_bssorder', os.path.join(_here, '..', '..', '..', 'exhume', 'profiles', 'borland-tc101', 'bssorder.py'))
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)
_spelling = {}


def spelled(name):
    if not _spelling:
        _spelling[''] = ''
        for f in sorted(glob.glob(os.path.join(_here, '..', 'src', '**', '*.[CH]'), recursive=True)):
            text = open(f, encoding='latin-1').read()
            # a header may turn a name into the one that the linker sees: #define goodName nameThatFits
            for n in re.findall(r'\bpascal\s+\**\s*(\w+)\s*\(', text) + re.findall(r'(?m)^#define[ \t]+[a-z]\w*[ \t]+([a-z]\w*)', text):
                _spelling.setdefault(n.upper(), n)
    return _spelling.get(name, name)


def key(name):
    return _m.key(spelled(name))


def order_key(name, start=0):
    return (key(name) - start) % 1024
