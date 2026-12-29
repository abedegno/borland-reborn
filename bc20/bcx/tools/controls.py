"""Do the checks find deliberate mistakes? Each one is made in a copy of the sources (the last in an object), and there must be a difference.

    ../../.venv/bin/python tools/controls.py"""
import os, re, shutil, struct, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
BCX = os.path.dirname(HERE)
COPY = os.path.join(BCX, 'build', 'controls')
# file, what it is, the text as a pattern, what comes in its place (every time it is there)
IDE = [
    ('debugger/BREAKTAB.C', 'no mistake', None, None),
    ('debugger/BREAKTAB.C', 'another constant', r'== *0\)', '== 1)'),
    ('debugger/BREAKTAB.C', 'the call of another function', r'!fileExists\(', '!IN_EDITOR('),
    ('main/ENABLE.C', 'no mistake', None, None),
    ('main/ENABLE.C', 'a test turned round', r'if *\((\w)', r'if (!\1'),
    ('screen/SELECTOR.ASM', 'no mistake', None, None),
    ('screen/SELECTOR.ASM', 'another constant', r'mov\tdx, 16', 'mov\tdx, 8'),
    ('screen/SELECTOR.ASM', 'another variable', r'haveExtended', 'EXTENDEDSIZE'),
]
COMPILER = [
    ('parser/TYPSTART.C', 'no mistake', None, None),
    ('parser/TYPSTART.C', 'another constant', r'\] & 8\)', '] & 4)'),
    ('parser/TASSERT.C', 'the call of another function', r'ADVANCE_TOKEN', 'PEEK_TOKEN'),
]


def run(tool, *args):
    p = subprocess.run([sys.executable, os.path.join(HERE, tool), *args], capture_output=True, text=True)
    return p.returncode, p.stdout + p.stderr


def changed(tree, name, old, new):
    """the path of a copy of NAME in a copy of its tree, with the mistake"""
    shutil.rmtree(COPY, ignore_errors=True); shutil.copytree(tree, COPY)
    path = os.path.join(COPY, name); text = open(path, encoding='latin1', newline='').read()
    if old:
        text, n = re.subn(old, new, text)
        if not n:
            sys.exit('%s: the text for the mistake is not there: %s' % (name, old))
        open(path, 'w', encoding='latin1', newline='').write(text)
    return path


def wrong_table():
    """True when compilercheck sees that one entry of a jump table leads two bytes further"""
    sys.path.insert(0, HERE)
    import compilercheck as c
    im = c.load_ovy(); o = c.fixups(c.compiled()['parser/STMTC.C'])
    ci = next(i for i, s in enumerate(o['segs']) if s and s[1] == 'CODE' and len(o['data'].get(i, b'')))
    code = bytearray(o['data'][ci]); s, at = c.places(o, ci, code, im)[0]
    entry = next(f['off'] for f in o['fixups'] if f['seg'] == ci and f['loc'] == 1 and f['rel'] and f['target'] == (0, ci))
    before = c.names(o, ci, code, s, at, im)[1]
    struct.pack_into('<H', code, entry, struct.unpack_from('<H', code, entry)[0] + 2)
    return not before and bool(c.names(o, ci, code, s, at, im)[1])


def main():
    bad = 0

    def say(name, what, right, more=''):
        nonlocal bad
        bad += not right
        print('%-18s %-30s %s' % (name, what, 'as it must be' if right else 'WRONG: ' + more[-300:]))
    for name, what, old, new in IDE:
        path = changed(os.path.join(BCX, '..', 'bc', 'src'), name, old, new)
        code, said = run('ovycheck.py', '--src', COPY, '-q', path)
        say(name, what, (code == 0) == (old is None) and 'files equal' in said, said)
    for name, what, old, new in COMPILER:
        changed(os.path.join(BCX, '..', 'bcc', 'src'), name, old, new)
        code, said = run('compilercheck.py', '--src', COPY, '--out', COPY)
        table = os.path.join(COPY, 'compiler.tsv')
        verdict = dict((l.split('\t')[0], l.rstrip('\n').split('\t')[-1]) for l in open(table)) if code == 0 else {}
        if name in verdict:
            say(name, what, (verdict[name] == 'equal') == (old is None), verdict[name])
        else:
            say(name, what, False, 'not compiled; ' + said)
    say('parser/STMTC.C', 'an entry of a jump table', wrong_table())
    shutil.rmtree(COPY, ignore_errors=True)
    print('%d wrong' % bad)
    return bad > 0


if __name__ == '__main__':
    sys.exit(main())
