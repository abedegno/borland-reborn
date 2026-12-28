/* opts: -B -Tm2 -O -Z */
/* GETFAT.C: getfatd(), getfat() and getdfree(), the size of a disk */
#include <dos.h>
/* getfat for the current drive */
void getfatd(struct fatinfo *dtable)
{
    getfat(0, dtable);
}
/* sectors per cluster, media byte, clusters and bytes per sector of drive (1 = A)
   bug: an invalid drive is not noticed, and the media byte is then read from anywhere. */
void getfat(unsigned char drive, struct fatinfo *dtable)
{
#ifndef __HUGE__                /* a huge model function saves DS itself */
    asm push ds
#endif
    asm mov ah, 1Ch
    asm mov dl, drive
    asm int 21h
    asm mov ah, [bx]
#ifndef __HUGE__
    asm pop ds
#endif
    *(int *)dtable = _AX;       /* fi_sclus and fi_fatid */
    dtable->fi_nclus = _DX;
    dtable->fi_bysec = _CX;
}
/* free and total clusters of drive (1 = A, 0 = the current one); df_sclus is -1 on an error */
void getdfree(unsigned char drive, struct dfree *dtable)
{
    unsigned avail;
    asm mov ah, 36h
    asm mov dl, drive
    asm int 21h
    avail = _BX;
    dtable->df_sclus = _AX;
    dtable->df_avail = avail;
    dtable->df_total = _DX;
    dtable->df_bsec = _CX;
}
