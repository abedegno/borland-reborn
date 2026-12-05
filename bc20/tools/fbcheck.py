"""fbcheck.py GLOB...: every instruction a source keeps as bytes, checked to be one TASM 2.51
cannot write.

A generated draft (and some hand-kept sources) writes an instruction as `db` bytes, with the
instruction in the comment, where TASM would assemble it differently. This lists them by why,
and exits 1 if any is not one of the encodings TASM provably never picks (its listing for each
is in README.md, "What stays as bytes"):

- imm16-fits-imm8: 81h /r with a word immediate that fits a sign-extended byte (TASM: 83h)
- acc-imm16: an accumulator word immediate that fits a byte (05h, 0Dh, ...: TASM uses 83h)
- disp16-fits-disp8: a word displacement that fits a byte (mod 10b: TASM uses mod 01b)
- reg-reg-direction: a register-to-register ALU or MOV with the direction bit clear (00h, 89h
  ...: TASM sets it, 02h, 8Bh)
- near-jump-fits-short: E9h to a target a short jump reaches (TASM always shortens, even
  `jmp near ptr` and a known target)
- size-before-rep: 66h before F3h/F2h (TASM writes the REP first)
- patched-far-jump, patched-near-jump: a lone EAh or E9h opcode whose address is data patched at
  run time
Only lines whose comment starts with an instruction are checked (a data line's comment is not)."""
import collections, glob, re, sys


MNEMONIC = re.compile(r'(rep[a-z]* )?(aa[adms]|ad[cd]|and|bound|bs[fr]|bt[crs]?|call|cbw|cl[cdi]|cmc|cmp[a-z]*|cwd|da[as]|dec|div|'
                      r'enter|f[a-z]+|hlt|i?div|imul|in|inc|ins[bwd]?|int|into|iret|j[a-z]+|lahf|lcall|ljmp|l[defgs]s|lea|leave|lgdt|'
                      r'lidt|lldt|lmsw|lods[bwd]?|loop[a-z]*|ltr|mov[a-z]*|mul|neg|nop|not|or|out|outs[bwd]?|pop[a-z]*|push[a-z]*|'
                      r'rc[lr]|ret[fn]?|ro[lr]|sahf|sa[lr]|sbb|scas[bwd]?|set[a-z]+|sgdt|sh[lr]d?|sidt|sldt|smsw|st[cdi]|stos[bwd]?|'
                      r'str|sub|test|ver[rw]|wait|xchg|xlat[b]?|xor|jmp near|near call)\b')


def cls(b):
    i = 0; pre = []
    while i < len(b) and b[i] in (0x26, 0x2E, 0x36, 0x3E, 0x66, 0x67, 0xF2, 0xF3): pre.append(b[i]); i += 1
    if 0x66 in pre and (0xF2 in pre or 0xF3 in pre) and pre.index(0x66) < max(pre.index(x) for x in pre if x in (0xF2, 0xF3)):
        return 'size-before-rep'
    if i >= len(b): return None
    op = b[i]; m = b[i + 1] if i + 1 < len(b) else None
    if op in (0x00, 0x01, 0x08, 0x09, 0x10, 0x11, 0x18, 0x19, 0x20, 0x21, 0x28, 0x29, 0x30, 0x31, 0x38, 0x39, 0x88, 0x89) \
            and m is not None and m >> 6 == 3:
        return 'reg-reg-direction'
    nomodrm = op in (0x9A, 0xEA, 0xE8, 0xE9, 0xEB, 0xC2, 0xCA, 0xCD) or 0x70 <= op <= 0x7F or 0xB0 <= op <= 0xBF \
        or 0xE0 <= op <= 0xE3 or 0x04 <= op & 0xC7 <= 0x05
    if m is not None and not nomodrm:
        mod = m >> 6; rm = m & 7
        if mod == 2 and op not in (0x9A, 0xEA) and -128 <= int.from_bytes(bytes(b[i + 2:i + 4]), 'little', signed=True) <= 127:
            return 'disp16-fits-disp8'
        if op == 0x81:
            n = 2 + (2 if mod == 2 or (mod == 0 and rm == 6) else 1 if mod == 1 else 0)
            if -128 <= int.from_bytes(bytes(b[i + n:i + n + 2]), 'little', signed=True) <= 127: return 'imm16-fits-imm8'
    if op in (0x05, 0x0D, 0x15, 0x1D, 0x25, 0x2D, 0x35, 0x3D) and len(b) >= i + 3 and \
            -128 <= int.from_bytes(bytes(b[i + 1:i + 3]), 'little', signed=True) <= 127:
        return 'acc-imm16'
    if op == 0xEA and len(b) - i == 1: return 'patched-far-jump'
    if op == 0xE9 and len(b) - i == 1: return 'patched-near-jump'
    if op == 0xE9 and len(b) - i == 3 and -128 <= int.from_bytes(bytes(b[i + 1:i + 3]), 'little', signed=True) + 1 <= 127:
        return 'near-jump-fits-short'
    return None


def main():
    tot = collections.Counter(); others = []
    for pat in sys.argv[1:]:
        for f in sorted(glob.glob(pat)):
            for k, l in enumerate(open(f, encoding='latin1'), 1):
                m = re.match(r"^\S*\s+db\s+([^;']*);\s*([a-z][^;]*?)\s*(;@[0-9A-F]{5})?\s*$", l)
                if not m or not MNEMONIC.match(m.group(2)): continue     # (a data line's comment)
                try: bs = [int(x.strip().rstrip('hH'), 16) for x in m.group(1).split(',')]
                except ValueError: continue
                c = cls(bs) or 'other'; tot[c] += 1
                if c == 'other': others.append('%s:%d: %s' % (f, k, m.group(2)))
    for c, n in sorted(tot.items()): print('%6d  %s' % (n, c))
    for o in others: print('other: ' + o)
    sys.exit(1 if others else 0)


if __name__ == '__main__':
    main()
