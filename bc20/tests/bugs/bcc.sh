#!/bin/bash
# The compiler
. "$(dirname "$0")/lib.sh"
for f in INLSTMT.CPP INLELSE.CPP CMP.C EMIT.C MAIN.C SECOND.C WARN.C; do crlf $f; done
cp CMP.C CMPCPP.CPP
echo "--- inline functions"
for c in 0 1 2 3 4; do echo "CASE $c"; rm -f INLSTMT.ASM; bcc -S -DCASE=$c INLSTMT.CPP; [ -f INLSTMT.ASM ] && grep "call" INLSTMT.ASM; done
echo "CASE 1 with -vi-, without expansion"; bcc -S -vi- -DCASE=1 INLSTMT.CPP;  grep "call" INLSTMT.ASM
bcc -c INLELSE.CPP; bcc -c -DSTRAY INLELSE.CPP
echo "--- comparisons with a constant at the end of the range"
bcc -c CMP.C; bcc -c CMPCPP.CPP
echo "--- __emit__"
for c in 0 1 2 6; do echo "CASE $c"; bcc -c -DCASE=$c EMIT.C; done
echo "CASE 3, -j4"; bcc -c -j4 -DCASE=3 EMIT.C
echo "CASE 3, -j0"; LIMIT=3 bcc -c -j0 -DCASE=3 EMIT.C | sort | uniq -c | sort -rn | awk '$1 > 1000 { $1 = "more than 1000 times:" } { print }' | head -2
echo "--- options after the first file name"
for o in -v -v- -Yo -a -d -f -k -l -p -w -y -G -K -O -Z -Dx -Ix -e; do echo "$o: $(bcc -c MAIN.C $o SECOND.C | grep Error)"; done
echo "--- an unknown name in #pragma warn"
bcc -c WARN.C
