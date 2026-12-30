/* target: CODE_32_RSTRCHR */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p */
/* Role: run-time library. Entry points: RTL_STRCHR, STRING_FIND_LAST_CHAR. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: the C library's strchr (RTL_STRCHR) and strrchr
   (STRING_FIND_LAST_CHAR, despite its name the search from the end).  Both
   return a far pointer to the character found or NULL.  The character is
   tested before the terminator, so searching for 0 finds the terminator,
   as in standard strchr.  STRING_FIND_LAST_CHAR is called by DRVLINK;
   RTL_STRCHR has no caller in the sources. */
/* Borland run-time library strchr and strrchr with
   pascal calling and far pointers (Turbo C 2.01).  strchr's scan is inline
   assembly (two characters per lodsw); on a match the asm leaves the result
   in DX:AX and the function falls off its end.
   RTL_STRCHR = strchr, STRING_FIND_LAST_CHAR = strrchr. */
#ifndef TC101   /* 1.01 compiles this file directly, 2.0 through TASM (as -B does) */
#pragma inline
#endif
extern unsigned int far pascal STRING_LENGTH(char far *);
/* strchr: returns the first c in string, or 0. */
char far * far pascal RTL_STRCHR(char far *string,char c)
{
    asm push ds
    asm lds si,string
    asm mov bl,c
    /* lodsw loads two characters (AL first, then AH) and advances SI by 2. */
scan:
    asm lodsw
    asm cmp al,bl
    asm je low
    asm or al,al
    asm je none
    asm cmp ah,bl
    asm je high
    asm or ah,ah
    asm jne scan
none:
    asm pop ds
    return 0;
    /* Found in AL: the character is at SI-2.  Found in AH: at SI-1.  The
       result is DS:(SI-1) after the extra dec for the AL case. */
low:
    asm dec si
high:
    asm mov dx,ds
    asm mov ax,si
    asm dec ax
    asm pop ds
}
/* strrchr: returns the last c in string, or 0. */
char far * far pascal STRING_FIND_LAST_CHAR(char far *string,char c)
{
    char far *p;
    p=string+STRING_LENGTH(string)-1;
    while(p>string) {
        if(*p==c) return p;
        p--;
    }
    /* bug (read, not run): for an empty string p is string-1, so this tests the byte in
       front of the string and, when that byte is c, returns a pointer to it. */
    return *p==c ? p : 0;
}
