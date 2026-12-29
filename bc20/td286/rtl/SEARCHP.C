/* opts: -mm */
/* SEARCHP.C: searchpath() and __searchpath() */
#include <dir.h>
#include <dos.h>
#include <stdlib.h>
#include <string.h>
#include <_asm.h>
#include <_process.h>

#ifdef TD286L
#define s_name s_fileName		/* match: it lies behind s_drive there, and the name decides that */
#endif
static char s_ext[MAXEXT + 1];
static char s_dir[MAXDIR + 1];
static char s_fullpath[MAXPATH];
static char s_name[MAXFILE + 1];
static char s_drive[MAXDRIVE + 1];

/* copies src to dst in upper case; returns the end of dst */
static char *pascal near CopyUpper(char *dst, char *src)
{
	PUSH_DS
	asm	LDS_	si, src
	asm	LES_	di, dst
	asm	cld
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
	return (char *)_DI;
#if LDATA
	asm	mov	dx, es
#endif
}

/* builds the full upper case path drive:\dir\name.ext in path and looks for it; 1 when found. A directory is found
   only without _PROGRAM in mode */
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
	return findfirst(path, &ff, (mode & _PROGRAM) ? FA_RDONLY | FA_HIDDEN | FA_SYSTEM | FA_ARCH
						  : FA_RDONLY | FA_HIDDEN | FA_SYSTEM | FA_DIREC | FA_ARCH) + 1;
}

/* looks for file as given and then, with _USEPATH in mode, in each directory of PATH, with _PROGRAM also as
 * .COM and .EXE; its full path, or 0 */
char *pascal __searchpath(char *file, int mode)
{
	register char *path;
	register char *env;
	int flags;

	path = s_fullpath;
	env = 0;
	flags = 0;
	if (file != 0 || *file)		/* bug (read, not run): must be &&: 0 is read, and "" is taken apart */
		flags = fnsplit(file, s_drive, s_dir, s_name, s_ext);
	if ((flags & (WILDCARDS | FILENAME)) != FILENAME)
		return 0;
	if (mode & _PROGRAM) {
		if (flags & DIRECTORY)
			mode &= ~_USEPATH;
		if (flags & EXTENSION)
			mode &= ~_PROGRAM;
	}
	if (mode & _USEPATH)
		env = getenv("PATH");
	while (1) {
		if (TryPath(path, s_drive, s_dir, s_name, s_ext, mode))
			break;
		if (mode & _PROGRAM) {
			if (TryPath(path, s_drive, s_dir, s_name, ".COM", mode))
				break;
			if (TryPath(path, s_drive, s_dir, s_name, ".EXE", mode))
				break;
		}
		if (env == 0 || *env == 0) {
			path = 0;
			break;
		}
		flags = 0;
		if (env[1] == ':') {
			s_drive[flags++] = *env++;
			s_drive[flags++] = *env++;
		}
		s_drive[flags] = 0;
		for (flags = 0; (s_dir[flags] = *env++) != 0; flags++)
			if (s_dir[flags] == ';') {
				s_dir[flags] = 0;
				env++;
				break;
			}
		env--;
		if (s_dir[0] == 0) {
			s_dir[0] = '\\';
			s_dir[1] = 0;
		}
	}
	return path;
}

/* __searchpath() with the PATH and no extensions added */
char *searchpath(const char *file)
{
	return __searchpath((char *)file, _USEPATH);
}
