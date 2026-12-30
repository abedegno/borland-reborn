/* target: ovr149_C221UNIT */
/* Role: code generation: the data byte pool: appends bytes and merges a byte string with an
   earlier identical copy (string literals and floating constants). Entry points: BYTE_POOL_LENGTH,
   APPEND_POOL_BYTE, MERGE_DUPLICATE_BYTES. Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -O -Z -p -Y -y -B */
/* opts101: -a -mm -G -O -Z -p -Y -y */
/* Overview: the data byte pool, a far pool (DATA_BYTE_POOL_SEG, its length in
   DATA_BYTE_POOL_LENGTH) that collects data bytes one at a time. APPEND_POOL_BYTE appends a byte
   (INITDATA.C uses it for initialisers in 'direct' mode); after a byte string has been
   appended, MERGE_DUPLICATE_BYTES looks for an identical earlier copy in the pool and, if
   there is one, drops the new copy and returns the old offset, so identical strings are
   stored once. Strings come from the lexer (STRLIT.C, LEXER.C), from expr/EXPRPARS.C
   (merged there only with OPTION_MERGE_STRINGS) and from parser/CDECL.C, floating
   constants from EMIT_FLOAT_CONSTANT (SAVEREGS.C).
   MERGE_DUPLICATE_BYTES has inline assembler, so the file is compiled with -B (through TASM). */
#include "VERSION.H"
#include <dos.h>
#include "DATA.H"
#include "IDE.H"


/* BYTE_POOL_LENGTH: returns the number of bytes in the data byte pool, which is also the
   offset the next byte will get. */
unsigned int far pascal BYTE_POOL_LENGTH(void)
{
    return DATA_BYTE_POOL_LENGTH;
}


extern unsigned int far POOL_ALLOC(unsigned int far *pool, unsigned int size);
extern unsigned int DATA_BYTE_POOL_SEG;

/* APPEND_POOL_BYTE: appends one byte to the data byte pool. */
void far pascal APPEND_POOL_BYTE(char value)
{
    register unsigned int position;

    position = POOL_ALLOC(&DATA_BYTE_POOL_SEG, 1);
    *(char far *)MK_FP(DATA_BYTE_POOL_SEG, position) = value;
}


/* MERGE_DUPLICATE_BYTES: looks the byte string at offset 'value' of the data byte pool
   (it ends at DATA_BYTE_POOL_LENGTH) up among the bytes before it. If an earlier copy
   exists, the pool is cut back to 'value' (DATA_BYTE_POOL_LENGTH = value,
   DATA_BYTE_POOL_WORD6 = 0) and the copy's offset is returned; otherwise 'value' is
   returned. A copy may begin at any byte before the string, also in the middle of an
   earlier string, but it must end before 'value'. The compiler's search is inline
   assembler: repne scasb finds the first byte and repe cmpsb confirms the rest, with DS
   pointing at the pool. */
#ifdef TC101
/* 1.01 has the search in C: it compares the string with every place before it. */
unsigned int far pascal MERGE_DUPLICATE_BYTES(REGISTER_TC unsigned int value)
{
    unsigned int length;
#ifdef IDE
    unsigned int string;
    unsigned char far *a;
    int count;
    unsigned char far *b;
    register unsigned int found;
    unsigned int from;
#else
    unsigned int from;
    unsigned int string;
    unsigned char far *a;
    unsigned char far *b;
    register unsigned int found;
    register int count;
#endif

    length = DATA_BYTE_POOL_LENGTH - value;
    from = 0;
    string = value;
    found = 0;
    if (value < length) return value;
    for (;;) {
        if (value - length < found) break;
        a = MK_FP(DATA_BYTE_POOL_SEG, string);
        b = MK_FP(DATA_BYTE_POOL_SEG, from);
        count = length;
        while (*a++ == *b++)
            if (!--count) {
                DATA_BYTE_POOL_WORD6 = 0;
                DATA_BYTE_POOL_LENGTH = value;
                return found;
            }
        found++;
        from++;
    }
    return value;
}
#elif defined(IDE)
/* The IDE has the search in C: it compares the string with every place before it. */
unsigned int far pascal MERGE_DUPLICATE_BYTES(unsigned int value)
{
    unsigned int from;
    unsigned int string;
    unsigned char far *a;
    int count;
    unsigned char far *b;
    unsigned int length;
    unsigned int found;

    length = DATA_BYTE_POOL_LENGTH - value;
    if (value < length || length == 0) return value;
    from = 0;
    string = value;
    found = 0;
    for (;;) {
        if (value - length < found) break;
        a = MK_FP(DATA_BYTE_POOL_SEG, string);
        b = MK_FP(DATA_BYTE_POOL_SEG, from);
        count = length;
        while (*a++ == *b++)
            if (!--count) {
                DATA_BYTE_POOL_WORD6 = 0;
                DATA_BYTE_POOL_LENGTH = value;
                return found;
            }
        found++;
        from++;
    }
    return value;
}
#else
unsigned int far pascal MERGE_DUPLICATE_BYTES(unsigned int value)
{
    unsigned int remaining;
    unsigned int starts;
    unsigned int result;

    /* remaining: the string's length, then (after --) the bytes cmpsb
       compares after the first; starts: the number of start positions scasb tries */
    remaining = DATA_BYTE_POOL_LENGTH - value;
    /* Nothing to merge with when the new string is empty or longer than all the bytes before
       it. */
    if (value < remaining || remaining == 0) return value;
    --remaining;
    starts = value - remaining;
    asm push ds;
    asm cld;
    asm mov es,word ptr DGROUP:DATA_BYTE_POOL_SEG;
    asm xor di,di;
    asm mov si,value;
    asm mov ds,word ptr DGROUP:DATA_BYTE_POOL_SEG;
    asm mov cx,starts;
    asm lodsb;
search:
    asm repne scasb;
    asm jne failed;
    asm mov dx,cx;
    asm mov cx,remaining;
    asm jcxz found;
    asm mov bx,di;
    asm push si;
    asm repe cmpsb;
    asm pop si;
    asm mov di,bx;
    asm mov cx,dx;
    asm jne search;
found:
    asm dec di;
    asm mov result,di;
    asm pop ds;
    DATA_BYTE_POOL_WORD6 = 0;
    DATA_BYTE_POOL_LENGTH = value;
    return result;
failed:
    asm pop ds;
    return value;
}
#endif
