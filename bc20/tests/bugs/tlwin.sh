#!/bin/bash
# TLINK, programs for Windows
. "$(dirname "$0")/lib.sh"
python3 "$HERE/tlwin.py" write .
win() { rm -f $1.EXE; echo "$1:"; dos TLINK.EXE /c /Twd $2,$1.EXE,$1.MAP,,$1; echo "exit code $code"; }
for t in HEAPDEC HEAPZERO HEAPHEX HEAP08 ORDGAP ORDLOW ORDHIGH SEGPLAIN SEGNUM; do win $t W; done
for t in EXPNAME EXPORD EXPRES NOTHR THR0F1 THR1F1 THR0F0 THR1F0; do win $t $t; done
for t in NOTHR THR0F1 THR1F1 THR0F0 THR1F0; do dos TLINK.EXE $t,${t}D.EXE,$t.MAP; done
python3 "$HERE/tlwin.py" check .
