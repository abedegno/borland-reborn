/* RSNCMP.C: strncmp() for far strings, as in the library's STRNCMP. The other string routines are 4.0's (../../../bc20/tlink/src/rtl). */
#pragma inline
int far pascal STRING_COMPARE_N(char far *a,char far *b,unsigned int count)
{
    asm cld
    asm push ds
    asm les di,b
    asm mov si,di
    asm mov cx,count
    asm jcxz none
    asm mov bx,cx
    asm xor al,al
    asm repne scasb
    asm sub bx,cx
    asm mov cx,bx
    asm mov di,si
    asm lds si,a
    asm repe cmpsb
    asm mov al,[si-1]
    asm xor ah,ah
    asm mov cl,es:[di-1]
    asm xor ch,ch
    asm sub ax,cx
done:
    asm pop ds
    return;
none:
    asm xchg ax,cx
    asm jmp done
}
