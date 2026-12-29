#!/bin/bash
# MAKE
. "$(dirname "$0")/lib.sh"
mkfile() { printf "$2" | perl -pe 's/\n/\r\n/' > $1; }
run() { echo "$1: $2"; LIMIT=5 dos MAKE.EXE -f$1 $2 | grep -v "^MAKE Version" | head -${LINES_MAX:-12} | cat -v; }
T='D:\\BIN\\TOUCH.COM'
echo "--- .IGNORE"
mkfile PLAIN.MAK "all:\n\t$T A.OUT\n"; mkfile IGNORE.MAK ".IGNORE\nall:\n\t$T B.OUT\n"
rm -f *.OUT *.out; run PLAIN.MAK; run IGNORE.MAK; ls *.OUT *.out 2>/dev/null
echo "--- a space before the )"
mkfile SPACE0.MAK 'X=abc\nall:\n\techo $(X)\n'; mkfile SPACE1.MAK 'X=abc\nall:\n\techo $(X )\n'
run SPACE0.MAK -n; run SPACE1.MAK -n
echo "--- a replacement"
mkfile SUBST.MAK 'A=one.c\nB=two.c\nall:\n\techo $(A) $(B)\n\techo $(A:.c=.obj)\n\techo $(A) $(B)\n'
run SUBST.MAK -n
echo "--- a comment at the end"
mkfile END0.MAK 'all:\n\techo x\n  # the end\n'; mkfile END1.MAK 'all:\n\techo x\n  # the end'; mkfile END2.MAK 'all:\n\techo x\n# the end'
for t in END0 END1 END2; do run $t.MAK -n; done
