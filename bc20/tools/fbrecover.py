"""fbrecover.py ASM... : the fallback list a committed draft was generated with.

exegen.py writes a fallback (an instruction it decoded but writes as bytes) as a db line that
keeps the instruction in a comment, `db 75h, 0E3h ; jne @@1 ;@0A325`, and an undecoded run as
a db line without one. So the fallback list is the marked address of every db line that
carries an instruction comment, and of every db line followed by the relocated word or
far pointer of an instruction (`db 0BBh` then `dw seg X`). Prints the list in genloop.py's
format (hex, space-separated)."""
import re, sys

MARKED_DB = re.compile(r'^\S*\s+db\s[^;]*;@([0-9A-F]{5})\s*$', re.I)
FB = re.compile(r'^\S*\s+db\s[^;]*;\s*[a-z][^;]*;@([0-9A-F]{5})\s*$', re.I)


def recover(paths):
    out = set()
    for p in paths:
        lines = [l.rstrip('\r\n') for l in open(p, encoding='latin1')]
        for k, l in enumerate(lines):
            m = FB.match(l)
            if m:
                out.add(int(m.group(1), 16))
            # an instruction whose operand is relocated: its opcode bytes, then the word or
            # far pointer as dw/dd (an untraced data line of the same shape does no harm here)
            m = MARKED_DB.match(l)
            if m and k + 1 < len(lines) and re.match(r'^\s+d[wd]\s', lines[k + 1]):
                out.add(int(m.group(1), 16))
    return sorted(out)


if __name__ == '__main__':
    print(' '.join('%X' % a for a in recover(sys.argv[1:])))
