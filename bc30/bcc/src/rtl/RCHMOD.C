/* cc: TC201 */
/* opts: -mm -O -Z -p */
/* RCHMOD.C: _chmod() of the library: reads (func 0) or sets (func 1) the attributes of a file through function 43h of DOS. Returns
   the attributes, or 0 after they were set, or -1 after an error. SEARCHP.C asks with it whether a file exists. */
#pragma inline
extern int errno;

int cdecl _chmod(char far *path,int func,...)
{
    asm mov cx,word ptr func+2
    asm mov al,byte ptr func
    asm push ds
    asm lds dx,path
    asm mov ah,43h
    asm int 21h
    asm pop ds
    asm jnc done
    errno=_AX;      /* DOS error code */
    return -1;
done:
    if(func==1) return 0;
    return _CX;     /* the attributes DOS returned */
}
