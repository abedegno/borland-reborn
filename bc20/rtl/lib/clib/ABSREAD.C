/* opts: -B -Tm2 -O -Z */
/* ABSREAD.C: absread() and abswrite() read or write disk sectors by number with DOS interrupts 25h
   and 26h */
#include <dos.h>
#include <errno.h>
#include <_asm.h>

/* The packet of the big form: its size, and the sector count that says it is one.
   match: BCC adds 6 to its count of initialized data for every assembler statement outside a
   function, whatever the statement, so in isBig it takes last to be 12 bytes further on
   than it is.
   bug: so isBig reads and writes a word of some other module's data. */
asm PACKET equ 10;
asm IS_PACKET equ 0FFFFh;

/* 1 if the drive (0 = A) has more than 65535 sectors and so needs the DOS 4 call,
   where the arguments are in a packet. The answer for the last drive is kept.
   bug: fi_sclus and fi_nclus are signed in struct fatinfo, so a drive with 128 sectors
   to a cluster, or with 32768 clusters or more, gives a negative product and counts as small. */
#ifdef BC30
#define PRODUCT (unsigned long)
#else
#define PRODUCT (long)
#endif

static int isBig(int drive)
{
    static int last = -1;
    static int big;
    struct fatinfo f;
    if (drive != last) {
        last = drive;
        getfat(drive + 1, &f);
        big = PRODUCT f.fi_sclus * f.fi_nclus > 0xFFFFL;
    }
    return big;
}

/* The body of both functions; intno is 25h to read and 26h to write.
   The packet of the big form is built on the stack: long first sector, int count, far
   buffer address. Both interrupts leave the caller's flags on
   the stack, which the pop bx takes off, and may change every register but the segments
   (match: SI and DI are named only so that the compiler saves them). */
#if LDATA
#define BUFFER_SEG asm mov dx, word ptr buffer + 2; asm mov [bx + 8], dx;
#else
#define BUFFER_SEG asm mov [bx + 8], ds;
#endif
#ifdef __HUGE__
#define SET_ERRNO asm mov bx, seg errno; asm mov es, bx; asm mov es:errno, ax;
#else
#define SET_ERRNO asm mov errno, ax;
#endif
#define TRANSFER(intno) \
    _SI; _DI; \
    PUSH_DS \
    if (isBig(drive)) { \
        asm mov al, byte ptr drive; \
        asm push ss; \
        asm pop ds; \
        asm sub sp, PACKET; \
        asm mov bx, sp; \
        asm mov dx, word ptr lsect; \
        asm mov [bx], dx; \
        asm mov dx, word ptr lsect + 2; \
        asm mov [bx + 2], dx; \
        asm mov cx, nsects; \
        asm mov [bx + 4], cx; \
        asm mov dx, word ptr buffer; \
        asm mov [bx + 6], dx; \
        BUFFER_SEG \
        asm mov cx, IS_PACKET; \
        asm int intno; \
        asm sbb cx, cx; \
        asm add sp, PACKET; \
    } else { \
        asm mov al, byte ptr drive; \
        asm mov cx, nsects; \
        asm mov dx, word ptr lsect; \
        asm LDS_ bx, buffer; \
        asm int intno; \
        asm sbb cx, cx; \
    } \
    asm pop bx; \
    POP_DS \
    asm jcxz done; \
    SET_ERRNO \
    return -1; \
done: \
    return 0;

/* reads nsects sectors from lsect on; -1 and the DOS error in errno if it fails */
int absread(int drive, int nsects, long lsect, void *buffer)
{
    TRANSFER(25h)
}

/* writes nsects sectors from lsect on; -1 and the DOS error in errno if it fails */
int abswrite(int drive, int nsects, long lsect, void *buffer)
{
    TRANSFER(26h)
}
