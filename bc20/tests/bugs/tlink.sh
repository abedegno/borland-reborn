#!/bin/bash
# TLINK, programs for DOS
. "$(dirname "$0")/lib.sh"
echo "--- a communal name of two kinds"
python3 "$HERE/tlcomdef.py" write .
for t in SAME OTHER; do dos TLINK.EXE DEFS+$t,$t.EXE,$t.MAP; echo "exit code $code"; done
python3 "$HERE/tlcomdef.py" check .
echo "--- segments, repeated data, unknown records"
python3 "$HERE/tlseg.py" write .
dos TASM.EXE MANY
for t in MANY FIRST SECOND ODD; do rm -f $t.EXE; echo "$t:"; dos TLINK.EXE $t,$t.EXE,$t.MAP; echo "exit code $code"; done
python3 "$HERE/tlseg.py" check .
for t in GROUP ALONE; do echo "$t:";  dos TLINK.EXE $t+MORE,$t.EXE,$t.MAP; echo "exit code $code"; done
dos TLINK.EXE "/?" >/dev/null; echo "/?: exit code $code"
