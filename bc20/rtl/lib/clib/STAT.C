/* opts: -B -Tm2 -O -Z */
/* STAT.C: stat() */
#include <sys\stat.h>
#include <dir.h>
#include <dos.h>
#include <_asm.h>
#include <_io.h>
#include <_time.h>

#define FA_DEVICE	40h		/* what DOS's find first gives for a device */

/* what DOS knows of the file or directory path in *statbuf; 0, or -1 with errno set */
int stat(char *path, struct stat *statbuf)
{
	struct ffblk ff;

	PUSH_DS
#if LDATA
	asm	push	ss
	asm	pop	ds
#endif
	asm	lea	dx, ff
	asm	mov	ah, 1Ah
	asm	int	21h
	POP_DS
	asm	jc	failed
	PUSH_DS
	asm	LDS_	dx, path
	asm	mov	cx, FA_HIDDEN or FA_SYSTEM or FA_DIREC
	asm	mov	ah, 4Eh
	asm	int	21h
	POP_DS
	asm	jc	failed
	asm	mov	dl, ff.ff_attrib
	asm	sub	si, si			/* si: the mode */
	asm	test	dl, FA_DEVICE
	asm	jnz	device
	asm	or	si, S_IREAD
	asm	dec	byte ptr ff		/* the drive, 1 for A: */
	asm	test	dl, FA_DIREC
	asm	jnz	directory
	asm	or	si, S_IFREG or S_IREAD
	asm	test	dl, FA_RDONLY
	asm	jnz	times
	asm	or	si, S_IWRITE
	asm	jmp	short times
failed:
	return __IOerror(_AX);
directory:
	asm	or	si, S_IFDIR or S_IEXEC
times:
	__DOStimeToU(ff.ff_fdate, ff.ff_ftime);
	asm	xchg	ax, cx			/* dx:cx: the time */
	asm	jmp	short fill
device:
	asm	mov	word ptr ff, -1
	asm	or	si, S_IFCHR or S_IREAD or S_IWRITE
	asm	sub	cx, cx
	asm	mov	dx, cx
fill:
	asm	LES_	di, statbuf
#if !LDATA
	asm	push	ds
	asm	pop	es
#endif
	asm	cld
	asm	mov	al, byte ptr ff
	asm	cbw
	asm	stosw				/* st_dev */
	asm	xchg	ax, bx
	asm	sub	ax, ax
	asm	stosw				/* st_ino */
	asm	xchg	ax, si
	asm	stosw				/* st_mode */
	asm	mov	ax, 1
	asm	stosw				/* st_nlink */
	asm	xchg	ax, si
	asm	stosw				/* st_uid */
	asm	stosw				/* st_gid */
	asm	xchg	ax, bx
	asm	stosw				/* st_rdev */
	asm	mov	ax, word ptr ff.ff_fsize
	asm	stosw				/* st_size */
	asm	mov	ax, word ptr ff.ff_fsize + 2
	asm	stosw
	asm	xchg	ax, cx
	asm	stosw				/* st_atime */
	asm	xchg	ax, dx
	asm	stosw
	asm	xchg	ax, dx
	asm	stosw				/* st_mtime */
	asm	xchg	ax, dx
	asm	stosw
	asm	xchg	ax, dx
	asm	stosw				/* st_ctime */
	asm	xchg	ax, dx
	asm	stosw
	return 0;
}
