#!/bin/bash
# TASM
. "$(dirname "$0")/lib.sh"
python3 "$HERE/tasm.py" write .
for t in LINELOW LINEHIGH COMENT0 COMENT1; do rm -f $t.OBJ; o=/zd; [ ${t%?} = COMENT ] && o=/t; dos TASM.EXE /t $o $t; echo "$t: exit code $code"; done
python3 "$HERE/tasm.py" check .
for t in PLAINL NESTS NESTL; do echo "$t:"; dos TASM.EXE @$t.RSP | grep -E "LAST|Syntax"; done
