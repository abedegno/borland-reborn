/* opts: -B -Tq -Tm2 -O1 -X */
/* comments30: SEARCHP.C 1991-11-07 00:00:00 */     /* (the time is not recorded) */
/* SEARCHP.C: __searchpath() and _searchenv(), which look for a file in the directories of an environment variable */
#include <dir.h>
#include <dos.h>
#include <string.h>
#include <stdlib.h>
#include <_asm.h>
#include <_dir.h>

#define PATHNOTFOUND	3		/* DOS's error */

static char s_path[MAXPATH];
static char s_drive[MAXDRIVE + 1];
static char s_dirs[MAXDIR + 1];
static char s_fname[MAXFILE + 1];
static char s_ext[MAXEXT + 1];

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

/* stores the current directory of drive (1 = A) in dir, without the first \; 0, or DOS's error */
static int pascal CurrentDir(int drive, char *dir)
{
	PUSH_DS
	asm	mov	ah, 47h
	asm	mov	dl, byte ptr drive
	asm	LDS_	si, dir
	asm	int	21h
	POP_DS
	asm	jc	failed
	return 0;
failed:
	return _AX;
}

/* builds the full upper case path drive:\dir\name.ext in path and looks for it; 0 when found, or DOS's error */
static int pascal near TryPath(char *path, char *drive, char *dir, char *name, char *ext, int mode)
{
	register char *p;
	unsigned curdrive;
	struct find_t ff;
#ifndef IDE
	int length;
#endif

	p = path;
	if (*drive == 0)
		_dos_getdrive(&curdrive);
	else
		curdrive = *drive & 0x1F;
	*p++ = curdrive + '@';
	*p++ = ':';
	if (*dir != '\\' && *dir != '/') {
		*p++ = '\\';
		if (CurrentDir(curdrive, p) != 0)
			return PATHNOTFOUND;
#ifdef IDE		/* BC.EXE has the file before this was corrected: two \ in the root directory */
		p += strlen(p);
		*p++ = '\\';
#else
		length = strlen(p);
		if (length != 0) {
			p += length;
			*p++ = '\\';
		}
#endif
	}
	p = CopyUpper(p, dir);
	if (p[-1] != '\\' && p[-1] != '/')
		*p++ = '\\';
	p = CopyUpper(p, name);
	if (ext)
		CopyUpper(p, ext);
	return _dos_findfirst(path, (mode & 2) ? 0x27 : 0x37, &ff);
}

/* looks for file as given and then, with mode bit 0, in each directory of the variable env, with bit 1 also as
 * .COM and .EXE; its full path, or NULL */
static char *pascal near Search(char *file, int mode, char *env)
{
	register char *path;
	register char *dirs;
	int flags;
	int error;

	path = s_path;
	dirs = NULL;
	flags = 0;
	if (file != NULL || *file)		/* bug: must be &&: NULL is read, and "" is taken apart */
		flags = _fnsplit(file, s_drive, s_dirs, s_fname, s_ext);
	if ((flags & (WILDCARDS | FILENAME)) != FILENAME)
		return NULL;
	if (mode & 2) {
		if (flags & DIRECTORY)
			mode &= ~1;
		if (flags & EXTENSION)
			mode &= ~2;
	}
	if (mode & 1)
		dirs = getenv(env);
	for (;;) {
		if ((error = TryPath(path, s_drive, s_dirs, s_fname, s_ext, mode)) == 0)
			break;
		if (error != PATHNOTFOUND && mode & 2) {
			if ((error = TryPath(path, s_drive, s_dirs, s_fname, ".COM", mode)) == 0)
				break;
			if (error != PATHNOTFOUND && TryPath(path, s_drive, s_dirs, s_fname, ".EXE", mode) == 0)
				break;
		}
		if (dirs == NULL || *dirs == 0) {
			path = NULL;
			break;
		}
		flags = 0;
		if (dirs[1] == ':') {
			s_drive[flags++] = *dirs++;
			s_drive[flags++] = *dirs++;
		}
		s_drive[flags] = 0;
		for (flags = 0; (s_dirs[flags] = *dirs++) != 0; flags++)
			if (s_dirs[flags] == ';') {
				s_dirs[flags] = 0;
				dirs++;
				break;
			}
		dirs--;
		if (s_dirs[0] == 0) {
			s_dirs[0] = '\\';
			s_dirs[1] = 0;
		}
	}
	return path;
}

/* the same in PATH */
char *pascal near __searchpath(char *file, int mode)
{
	return Search(file, mode, "PATH");
}

/* looks for file in the directories of the variable env; stores its full path in buf, or "" */
void _searchenv(const char *file, const char *env, char *buf)
{
	char *path;

	if ((path = Search((char *)file, 1, (char *)env)) == NULL)
		*buf = 0;
	else
		strcpy(buf, path);
}
