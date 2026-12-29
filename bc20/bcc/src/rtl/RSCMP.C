/* target: CODE_33_RSCMP */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p */
/* Role: run-time library. Entry points: STRING_COMPARE. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: STRING_COMPARE is the C library's strcmp on far strings
   (case matters).  It is used all over the compiler to compare identifier
   names and option strings.  The loop reads one byte of a (lodsb) and compares it with the byte of b
   (scasb) until they differ or the terminator is reached; the result is
   computed from the last bytes read. */
/* Borland run-time library strcmp with pascal calling
   (STRING_COMPARE): returns the byte difference, sign-extended with cbw.
   bug (read, not run): the difference is taken in 8 bits, so its sign is wrong when the
   characters differ by more than 127: STRING_COMPARE("\x01","\xC8") returns 57 where strcmp
   returns a negative value.  Tests for equality are not affected.
   Written the way Borland wrote these run-time functions (.CAS files): C
   with inline assembly, compiled by Turbo C 2.01.  Turbo C saves SI and DI
   because the inline assembly uses them; the result is left in AX (DX:AX)
   by the assembly and the function falls off its end, unless it
   returns a C value. */
#pragma inline
int far pascal STRING_COMPARE(char far *a,char far *b)   /* strcmp: compares two far strings; returns their difference. */
{
    asm cld
    asm push ds
    asm les di,b
    asm lds si,a
compare:
    asm lodsb
    asm scasb
    asm jne differ
    asm or al,al
    asm jne compare
differ:
    asm sub al,es:[di-1]
    asm cbw
    asm pop ds
}
