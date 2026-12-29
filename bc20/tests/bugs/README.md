# Tests of Borland's mistakes

Small inputs that show the mistakes marked `bug (seen by running)` in the sources of `bcc`, `tlink`, `tasm`, `make` and `rtl`, each with a
control beside it. They run Borland's own programs in the DOS emulator emu2:

    BC20=directory-of-Borland-C++-2.0 EMU2=emu2 ./run.sh

The output should be that in [expected.txt](expected.txt), but for free memory and the like. A program that hangs is stopped
after 10 seconds or less. `WORK` is the directory for the files that are made; the default is in `TMPDIR`. The tests were run on macOS. emu2 makes
files with names in small letters, so a file system that tells large from small letters needs changes in the scripts. Python 3, Perl
and `script` are needed too.
