"""Count how much of the code of BC.EXE 3.0 has a source that compiles to the same bytes.

    python3 tools/coverage.py COMPILER.txt OWN.txt

The two files are what ../cpp/tools/match.py prints for --ide --all and for --own --all. Segment 186 and the run-time library count as
covered; run linkercheck.py and librarycheck.py for them. A file that is shorter than Borland's at its end is equal for match.py, because
another file may follow there: the bytes between two files that are not 0 are listed here. Exit status 0 when there are none."""
import collections, os, re, sys
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, '..', 'cpp', 'tools')]
import match as M
from librarycheck import FIRST, SEGMENT

LIBRARY_END = 0x1d56


def main():
    M.the_ide(); P = M.Program(); parts = collections.defaultdict(list)
    for path in sys.argv[1:]:
        for m in re.finditer(r'^(\w+) +EQUAL +(\d+):([0-9A-F]+)-([0-9A-F]+) |^(\w+) +differs .*functions, *$', open(path, encoding='latin1').read(), re.M):
            if m[2]: parts[int(m[2])].append((int(m[3], 16), int(m[4], 16)))
        for m in re.finditer(r'^\w+ +differs +(\d+):([0-9A-F]+)-([0-9A-F]+) +(\d+) of (\d+) functions', open(path, encoding='latin1').read(), re.M):
            if m[4] == m[5]: parts[int(m[1])].append((int(m[2], 16), int(m[3], 16)))         # only names or data differ
    parts[186].append((0, 0x10000)); parts[SEGMENT].append((FIRST, LIBRARY_END))
    total = covered = zeros = 0; left = []
    for s, d in sorted(P.code.items()):
        if P.flags[s] & 1: continue
        k = bytearray(len(d)); total += len(d)
        for a, b in parts[s]: k[a:min(b, len(d))] = b'\1' * (min(b, len(d)) - a)
        covered += sum(k)
        for m in re.finditer(b'\0+', bytes(k)):
            if any(d[m.start():m.end()]): left.append('%d:%04X-%04X  %s' % (s, m.start(), m.end(), d[m.start():m.end()][:16].hex(' ')))
            else: zeros += m.end() - m.start()
    print('%d bytes of code, %d with a source, %d are zeros between files' % (total, covered, zeros))
    for l in left: print('without a source: ' + l)
    return bool(left)


if __name__ == '__main__': sys.exit(main())
