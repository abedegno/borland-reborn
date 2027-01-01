/* in BCC: 49 at 0000 */
/* in the IDE: 129 at 1724 */
/* opts in the IDE: -K -b- -B */
/* opts: -B */
/* BYTEPOOL.C: the strings of the program stand in a table until the end of the file. A string that is there already is not
   kept twice. */
#include "CODE.H"

/* where the next string will begin */
unsigned far pascal STRING_POOL_LENGTH(void)
{
    return STRING_POOL.used;
}

void far pascal KEEP_STRING_BYTE(byte value)
{
    register unsigned place;

    place = TABLE_EXTEND(&STRING_POOL, 1);
    *(byte far *) MK_FP(STRING_POOL.segment, place) = value;
}

/* The bytes from START on are a new string. When the same bytes stand before them, also in the middle of a longer string, they are
   taken away again. The result is where the string is. */
unsigned far pascal MERGE_DUPLICATE_STRING(unsigned start)
{
    unsigned left, places, found;

    left = STRING_POOL.used - start;
    if (start < left || left == 0)
        return start;
    left--;                             /* the first byte is looked for on its own */
    places = start - left;
    asm push ds
    asm cld
    asm mov es,word ptr STRING_POOL
    asm xor di,di
    asm mov si,start
    asm mov ds,word ptr STRING_POOL
    asm mov cx,places
    asm lodsb
search:
    asm repne scasb
    asm jne new_one
    asm mov dx,cx
    asm mov cx,left
    asm jcxz known
    asm mov bx,di
    asm push si
    asm repe cmpsb
    asm pop si
    asm mov di,bx
    asm mov cx,dx
    asm jne search
known:
    asm dec di
    asm mov found,di
    asm pop ds
    STRING_POOL.free = 0;
    STRING_POOL.used = start;
    return found;
new_one:
    asm pop ds
    return start;
}
