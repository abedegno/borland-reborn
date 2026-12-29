#!/bin/bash
# The library, in small programs
. "$(dirname "$0")/lib.sh"
make() { crlf $1; bcc -ms $1 | grep -E "Error|Warning|Fatal"; }
make RTL1.C; make RTL2.C
prog rtl1.exe
prog rtl1.exe 'one two "three four" five'
prog rtl1.exe 'a"b"' 
prog rtl1.exe '"" x'
prog rtl2.exe 5; prog rtl2.exe 2; LIMIT=5 prog rtl2.exe 1
make RTL3.CPP; prog rtl3.exe
make RTL4.C; prog rtl4.exe 3; prog rtl4.exe 12
make RTL5.C
for a in "" bios; do    # the emulator needs a terminal for the screen
    EMU2_DRIVE_C=$WORK EMU2_CWD='C:\' limited script -q /dev/null "$EMU2" "$WORK/rtl5.exe" $a >/dev/null 2>&1
    tr -d '\r' < screen.txt
done
