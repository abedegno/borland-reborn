"""pmdiff.py SRC [--no-build]: compile a protected-mode source and diff its whole code segment
with TLINKX.OVY, instruction by instruction.

match.py (exhume) gives the verdict, WHOLE SEGMENT MATCHES; it only diffs public functions, and
most heap functions are static. This lines up the object's code with the target table's bytes
from its base and prints a unified diff of the two disassemblies. Bytes a fixup writes (calls,
globals, segment values) are taken from TLINKX.OVY, so only real differences show; a far call the
linker turned into nop/push cs/call near counts as equal. Ends with the first differing offset,
or MATCH."""
import difflib, os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.dirname(HERE)
EX = os.path.join(P, '..', '..', '..', 'exhume', 'tools'); sys.path.insert(0, EX)
os.environ.setdefault('EXHUME_CONFIG', os.path.join(P, 'exhume.toml'))
import config
from omf import module_masked
from capstone import Cs, CS_ARCH_X86, CS_MODE_16


def main():
    a = sys.argv[1:]
    if not a: sys.exit(__doc__)
    src = os.path.abspath(a[0])
    if '--no-build' not in a:
        r = subprocess.run([sys.executable, os.path.join(EX, 'match.py'), src], capture_output=True, text=True, cwd=P)
        print(r.stdout.strip().split('\n')[-1])
    cfg = config.Config(config.find(os.path.join(P, 'exhume.toml')))
    seg, _ = cfg.directives(src)
    base, size, rows, _ = cfg.load_targets(seg)
    exe = cfg.exe
    _, segs, data, mask, _ = module_masked(open(cfg.obj(cfg.stem(src)), 'rb').read())
    ci = [i for i, s in enumerate(segs, 1) if s[1] == 'CODE'][0]
    code, cm = bytearray(data[ci]), mask[ci]
    n = max(len(code), size)
    tgt = exe[base:base + n]
    for k in range(len(code)):
        if cm[k] and k < len(tgt): code[k] = tgt[k]
    for k in range(len(code) - 4):   # 9A far call rewritten by the linker to 90 0E E8 rel16
        if code[k] == 0x9A and cm[k + 1] and k + 5 <= len(tgt) and tgt[k:k + 2] == b'\x90\x0e' and tgt[k + 2] == 0xE8:
            code[k:k + 5] = tgt[k:k + 5]
    md = Cs(CS_ARCH_X86, CS_MODE_16)
    names = {off: c for c, _, off, _ in rows}
    def dis(b, lim):
        out = []
        for i in md.disasm(bytes(b[:lim]), 0):
            if i.address in names: out.append(names[i.address] + ':')
            out.append('  %-24s %s' % (i.mnemonic + ' ' + i.op_str, i.bytes.hex()))
        return out
    first = next((k for k in range(min(len(code), size)) if code[k] != tgt[k]), None)
    if first is None and len(code) == size: print('MATCH (%d bytes)' % size); return 0
    for l in difflib.unified_diff(dis(tgt, size), dis(code, len(code)), 'TLINKX.OVY', 'object', lineterm='', n=3):
        print(l)
    print('object %d bytes, target %d; first difference at +%X' % (len(code), size, first if first is not None else min(len(code), size)))
    return 1


if __name__ == '__main__':
    sys.exit(main())
