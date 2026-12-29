# Shared by the test scripts. BC20 = the directory of Borland C++ 2.0 (BIN, LIB, INCLUDE); EMU2 = the emulator.
# Everything is written below WORK.
: ${BC20:?set BC20 to the directory of Borland C++ 2.0}
: ${EMU2:=emu2}
: ${WORK:=${TMPDIR:-/tmp}/bc20-bugs}
HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$WORK"; cd "$WORK"
# limited COMMAND...: stopped after LIMIT seconds with code 124 (the emulator takes the alarm signal for itself)
limited() { perl -e '$n=shift; $p=fork; if(!$p){open STDIN,"</dev/null"; exec @ARGV; exit 127}
    $SIG{ALRM}=sub{kill 9,$p; waitpid $p,0; print "\n[stopped after $n seconds]\n"; exit 124}; alarm $n; waitpid $p,0; exit($?>>8)' ${LIMIT:-10} "$@"; }
dos() {   # dos TOOL args...: C: is the work directory, D: is Borland's
    local t=$1; shift
    EMU2_DRIVE_C=$WORK EMU2_DRIVE_D=$BC20 EMU2_CWD='C:\' EMU2_DEFAULT_DRIVE=C \
    EMU2_PROGNAME="D:\\BIN\\$t" limited \
        "$EMU2" "$BC20/BIN/$t" "$@" -- 'PATH=D:\BIN' 'COMSPEC=C:\COMMAND.COM' > "$WORK/out.txt" 2>&1
    code=$?
    tr -d "\r" < "$WORK/out.txt" | sed "s|^/[^ :]*/||" | grep -vE "^$|^Turbo Link|^Turbo Assembler|^Borland C|Available memory|No stack"
    return $code
}
prog() { local p=$1; shift; EMU2_DRIVE_C=$WORK EMU2_CWD='C:\' limited "$EMU2" "$WORK/$p" "$@" 2>&1 | tr -d '\r'; return ${PIPESTATUS[0]}; }
bcc() { dos BCC.EXE -ID:\\INCLUDE -LD:\\LIB "$@"; }
crlf() { perl -pe 's/\r?\n/\r\n/' "$HERE/$1" > "$WORK/$1"; }
