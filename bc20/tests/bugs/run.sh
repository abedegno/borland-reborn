#!/bin/bash
# Runs all the tests: BC20=directory-of-Borland-C++-2.0 EMU2=emulator ./run.sh
d=$(cd "$(dirname "$0")" && pwd)
for t in bcc tlink tlwin tasm make rtl; do echo "=== $t"; bash "$d/$t.sh"; done
