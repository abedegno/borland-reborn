/* opts: -B -Tm2 -O -Z */
/* SEARCHP.C: searchpath() and __searchpath() */
#include <dir.h>
#include <dos.h>
#include <stdlib.h>
#include <string.h>
#include <_asm.h>
#include <_process.h>
#include <_dir.h>

static char s_ext[MAXEXT + 1];
static char s_dirs[MAXDIR + 1];
static char s_path[MAXPATH];
static char s_fname[MAXFILE + 1];
static char s_drive[MAXDRIVE + 1];

/* copies src to dst in upper case; returns the end of dst */
static char *pascal near CopyUpper(char *dst, char *src)
{
	PUSH_DS
	asm	LDS_	si, src
	asm	LES_	di, dst
	asm	cld
#if !LDATA
	asm	push	ds
	asm	pop	es
#endif
next:
	asm	lodsb
	asm	cmp	al, 'a'
	asm	jb	store
	asm	cmp	al, 'z'
	asm	ja	store
	asm	sub	al, 'a' - 'A'
store:
	asm	stosb
	asm	or	al, al
	asm	jnz	next
	asm	dec	di
	asm	xchg	ax, di
	POP_DS
#if LDATA
	asm	mov	dx, es
#endif
}

/* builds the full upper case path drive:\dir\name.ext in path and looks for it; 1 when found */
static int pascal near TryPath(char *path, char *drive, char *dir, char *name, char *ext, int mode)
{
	char *p;
	struct ffblk ff;

	p = path;
	if (*drive == 0)
		*drive = getdisk() + 'A';
	else
		*drive &= 0xDF;
	*p++ = *drive;
	*p++ = ':';
	if (*dir != '\\' && *dir != '/') {
		*p++ = '\\';
		getcurdir(*drive - '@', p);
		if (*p) {
			p = CopyUpper(p, p);
			*p++ = '\\';
		}
	}
	p = CopyUpper(p, dir);
	if (p[-1] != '\\' && p[-1] != '/')
		*p++ = '\\';
	p = CopyUpper(p, name);
	if (ext)
		CopyUpper(p, ext);
	return findfirst(path, &ff, (mode & 2) ? 0x27 : 0x37) + 1;
}

/* looks for file as given and then, with mode bit 0, in each directory of PATH, with bit 1 also as
 * .COM and .EXE; its full path, or NULL */
char *pascal near __searchpath(char *file, int mode)
{
	register char *path;
	register char *env;
	int flags;

	path = s_path;
	env = NULL;
	flags = 0;
	if (file != NULL || *file)		/* bug: must be &&: NULL is read, and "" is taken apart */
		flags = fnsplit(file, s_drive, s_dirs, s_fname, s_ext);
	if ((flags & (WILDCARDS | FILENAME)) != FILENAME)
		return NULL;
	if (mode & 2) {
		if (flags & DIRECTORY)
			mode &= ~1;
		if (flags & EXTENSION)
			mode &= ~2;
	}
	if (mode & 1)
		env = getenv("PATH");
	for (;;) {
		if (TryPath(path, s_drive, s_dirs, s_fname, s_ext, mode))
			break;
		if (mode & 2) {
			if (TryPath(path, s_drive, s_dirs, s_fname, ".COM", mode))
				break;
			if (TryPath(path, s_drive, s_dirs, s_fname, ".EXE", mode))
				break;
		}
		if (env == NULL || *env == 0) {
			path = NULL;
			break;
		}
		flags = 0;
		if (env[1] == ':') {
			s_drive[flags++] = *env++;
			s_drive[flags++] = *env++;
		}
		s_drive[flags] = 0;
		for (flags = 0; (s_dirs[flags] = *env++) != 0; flags++)
			if (s_dirs[flags] == ';') {
				s_dirs[flags] = 0;
				env++;
				break;
			}
		env--;
		if (s_dirs[0] == 0) {
			s_dirs[0] = '\\';
			s_dirs[1] = 0;
		}
	}
	return path;
}

/* __searchpath() with the PATH and no extensions added */
char *searchpath(const char *file)
{
	return __searchpath((char *)file, 1);
}
