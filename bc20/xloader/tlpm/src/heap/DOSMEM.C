/* target: TL_DOSMEM */
/* opts: -mm -G -O -Z -p -r- -1 -B */
/* Role: far blocks straight from DOS, outside the heap (DOS_ALLOC_FAR, DOS_FREE_FAR).
   TLINK's own addition to the heap library: BCC.EXE's copy (and BCCX.OVY's)
   has no such module. */
/* TLINKX.OVY (protected mode) TL_DOSMEM, 7Dh bytes at file FDAFh (image
   FB6Bh).  TLINK.EXE's module rewritten for the DOS extender, built with -1
   (186 `leave').
   DOS_ALLOC_FAR(size) asks the extender (int 21h AX=E800h, the byte count in
   CX:DX) for a block and returns it as a far pointer with offset 0 (AX is
   its selector), or 0 when the extender refuses.  A size of FFFFFFFFh
   asks twice with CX:DX = FFFFFFFFh, as TLINK.EXE's real-mode copy asks DOS
   (AH=48h) twice for FFFFh paragraphs to take the largest block; the second
   call reuses the CX:DX the first left.  TLINK.EXE's byte-to-paragraph
   conversion (with its >> 8 slip) is gone: the extender takes bytes.
   The failure test is C on the offset just set to 0 (cmp [bp-4],0 / jae),
   unsigned and so never true: where TLINK.EXE tested the carry flag with
   asm jae, this compares the variable.  match: the code as found.
   DOS_FREE_FAR(block) gives a block back (AX=4900h, the selector in ES); it
   returns 0 when AX comes back 0Ah or above, else the heap's status word
   (TLINK.EXE tests the carry flag instead). */
#include <dos.h>
extern unsigned int HEAP_STATUS;

void far * far pascal _loadds DOS_ALLOC_FAR(unsigned long size)
{
    unsigned segment,offset;    /* the block's address */
    if(size==0xFFFFFFFFUL) {
        asm mov cx,0FFFFh;
        asm mov dx,cx;
        asm mov ax,0E800h;
        asm int 21h;
        asm mov ax,0E800h;
        asm int 21h;
        offset=0;
        segment=_AX;
    } else {
        asm mov cx,word ptr size+2;
        asm mov dx,word ptr size;
        asm mov ax,0E800h;
        asm int 21h;
        offset=0;
        segment=_AX;
        if(offset<0) return 0;
    }
    return MK_FP(segment,offset);
}

unsigned int far pascal _loadds DOS_FREE_FAR(void far *block)
{
    _ES=FP_SEG(block);
    asm mov ax,4900h;
    asm int 21h;
    if(_AX<0x0A) return HEAP_STATUS;
    return 0;
}
