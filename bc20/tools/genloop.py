"""genloop.py SPEC [--iter=N] [--check]: make, or check, a generated assembler draft.

A draft is exegen.py's output for SPEC: assembler that rebuilds part of an executable. The
generator decodes what it can and writes the rest as bytes. Some decodings assemble to other
bytes than the original's (TASM picks another encoding, a jump gets another size); those
addresses go on the fallback list, the file SPEC's FALLBACKS names (default: SPEC with .fb),
and are written as bytes too.

    genloop.py SPEC           generate, build, compare, and add fallbacks until the built
                              image equals the original, or a pass adds none; saves the list
    genloop.py SPEC --check   generate once from the saved list and compare the files with
                              the committed draft (SPEC's SRC); exit status 0 when equal

SPEC is an exegen spec (see exegen.py) with, in addition:
    SRC        the committed draft: a file, or the directory holding the MODULES
    BUILD      a function (asm_files, work_dir) -> (image bytes, log), using dosbuild.py
    ORIGINAL   optional: a function returning the bytes the build must give (default: the
               image of EXE)
    POST       optional: a function (filename, text) -> text, applied to each generated file
    IMAGE_ONLY optional (lo, hi): the part of the image to compare
SPEC is read with SPEC_DIR set to its own directory, so its paths can be made from it. Work
files go to build/gen/<spec name> of the project (two levels above SPEC_DIR)."""
import glob, os, re, struct, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import dosbuild


def load(spec_path):
    g = {'SPEC_DIR': os.path.dirname(os.path.abspath(spec_path)), '__file__': os.path.abspath(spec_path)}
    exec(open(spec_path).read(), g)
    return g


def image_of(exe):
    d = open(exe, 'rb').read()
    return d[struct.unpack_from('<H', d, 8)[0] * 16:]


def generate(spec_path, out, fb, spec):
    subprocess.run([sys.executable, os.path.join(HERE, 'exegen.py'), spec_path, out, fb], check=True,
                   env=dict(os.environ, MARK='1'))
    files = [os.path.join(out, f) for f, _ in spec['MODULES']] if spec.get('MODULES') else [out]
    if spec.get('POST'):
        for f in files:
            t = open(f, encoding='latin1').read().replace('\r\n', '\n')
            open(f, 'w', encoding='latin1', newline='\r\n').write(spec['POST'](os.path.basename(f), t))
    return files


def piece_start(spec):
    pieces = sorted((s[1], s[2]) for s in spec['SEGS'])
    def start(a):
        for lo, hi in pieces:
            if lo <= a < hi:
                return lo
    return start


def new_fallbacks(files, work, spec, original, log, image=None):
    new = set()
    # assembler errors: the marked line at or before the error
    for f in files:
        name = os.path.basename(f)
        lines = open(f, encoding='latin1').read().split('\n')
        for e in re.findall(r'%s\((\d+)\)' % re.escape(name), log, re.I):
            k = int(e) - 1
            while k >= 0 and not dosbuild.MARK.search(lines[k]):
                k -= 1
            if k >= 0:
                new.add(int(dosbuild.MARK.search(lines[k]).group(1), 16))
    # linker fixup overflows: the instruction holding the fixup starts a few bytes before it
    for seg, off in re.findall(r'Fixup overflow at ([A-Za-z_][\w]*):([0-9A-F]{4})', log):
        base = [s[1] for s in spec['SEGS'] if s[0] == seg or (len(s) > 6 and s[6] == seg)]
        if base:
            new.update(min(base) + int(off, 16) - k for k in range(1, 6))
    if new:
        return new
    # listings: the first line whose offset drifts, and every line whose bytes differ
    start = piece_start(spec)
    for f in files:
        lst = os.path.join(work, 'obj', os.path.basename(f).rsplit('.', 1)[0].upper() + '.LST')
        if not os.path.exists(lst):
            continue
        prev = None; seen_diff = False
        for a, off, bs, wild, text in dosbuild.listing(lst):
            s = start(a)
            if s is None:
                continue
            if off != a - s:
                # the line before changed size (or, failing one, this line)
                new.add(prev if prev is not None else a)
                break
            prev = a
            o = original[a:a + len(bs)]
            if len(o) < len(bs) or any(o[j] != bs[j] and not wild[j] for j in range(len(bs))):
                # a relative jump or call whose displacement differs is most often the victim of a
                # change of size elsewhere: blamed only when it is the module's first difference
                rel = bs and (bs[0] in (0xE8, 0xE9, 0xEB) or 0x70 <= bs[0] <= 0x7F or 0xE0 <= bs[0] <= 0xE3
                              or bs[0] == 0x0F and len(bs) > 1 and 0x80 <= bs[1] <= 0x8F)
                if not rel or not seen_diff:
                    new.add(a)
                seen_diff = True
    # none: a difference under a fixup (a short jump to another module's label lands a byte
    # off): the listed line holding each differing byte of the built image
    if not new and image is not None and len(image) == len(original):
        diff = [k for k in range(len(image)) if image[k] != original[k]]
        if diff:
            for f in files:
                lst = os.path.join(work, 'obj', os.path.basename(f).rsplit('.', 1)[0].upper() + '.LST')
                if not os.path.exists(lst):
                    continue
                for a, off, bs, wild, text in dosbuild.listing(lst):
                    if any(a <= k < a + len(bs) for k in diff):
                        new.add(a)
    return new


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    spec_path = args[0]
    spec = load(spec_path)
    fb = spec.get('FALLBACKS', os.path.splitext(spec_path)[0] + '.fb')
    work = os.path.join(spec['SPEC_DIR'], '..', '..', 'build', 'gen', os.path.splitext(os.path.basename(spec_path))[0])
    os.makedirs(work, exist_ok=True)
    gen = os.path.join(work, 'src') if spec.get('MODULES') else os.path.join(work, 'DRAFT.ASM')
    if spec.get('MODULES'):
        os.makedirs(gen, exist_ok=True)
        # (no module files left from a run that cut the draft into more of them)
        for f in glob.glob(os.path.join(gen, '*.ASM')): os.remove(f)

    if '--check' in sys.argv:
        files = generate(spec_path, gen, fb, spec)
        src = spec['SRC']; bad = []
        for f in files:
            ref = os.path.join(src, os.path.basename(f)) if os.path.isdir(src) else src
            a = open(f, encoding='latin1').read().replace('\r\n', '\n').rstrip('\n')
            b = open(ref, encoding='latin1').read().replace('\r\n', '\n').rstrip('\n')
            if a != b:
                bad.append(os.path.basename(f))
        name = os.path.basename(spec_path)
        print('%s: %s' % (name, 'the generator gives the committed draft' if not bad else
                          'differs from the committed draft in ' + ', '.join(bad)))
        return 1 if bad else 0

    original = spec['ORIGINAL']() if spec.get('ORIGINAL') else image_of(spec['EXE'])
    lo, hi = spec.get('IMAGE_ONLY', (0, len(original)))
    iters = int(next((a.split('=', 1)[1] for a in sys.argv if a.startswith('--iter=')), '200'))
    have = set(open(fb).read().split()) if os.path.exists(fb) else set()
    for it in range(iters):
        files = generate(spec_path, gen, fb, spec)
        try:
            image, log = spec['BUILD'](files, work)
        except dosbuild.DosError as e:
            image, log = None, str(e)
        if image is not None and image[lo:hi] == original[lo:hi]:
            print('pass %d: the image is identical (%d fallbacks)' % (it, len(have)))
            return 0
        new = {'%X' % a for a in new_fallbacks(files, work, spec, original, log or '', image)} - have
        print('pass %d: %d new fallbacks' % (it, len(new)), flush=True)
        if not new:
            print('no progress; the log ends:\n' + (log or '')[-1500:])
            return 1
        have |= new
        open(fb, 'w').write(' '.join(sorted(have, key=lambda x: int(x, 16))) + '\n')
    return 1


if __name__ == '__main__':
    sys.exit(main())
