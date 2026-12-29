/* target: FNSPLIT */
/* opts: -mc -O -Z -d -a */
/* FNSPLIT.C: MAKE's own fnsplit() and fnmerge(), linked in place of the library's. In
 * fnsplit() a path's '.' always ends the extension, so . and .. are not known as directory
 * names; fnmerge() is the library's, compiled with MAKE's options. */
#include <dir.h>
#include <string.h>

/* copies src into dst, a buffer of maxlen bytes (when dst is not NULL), then cuts the path at
 * src */
static void pascal CopyIt(char *dst, char *src, unsigned maxlen)
{
	if (dst) {
		strncpy(dst, src, maxlen - 1);
		dst[maxlen - 1] = 0;
	}
	*src = 0;
}

/* splits path into drive, directory, name and extension, working back from its end: flags for
 * the parts found */
int fnsplit(const char *path, char *drive, char *dir, char *name, char *ext)
{
	char *p;
	register int wrk;
	register int ret;
	char buf[MAXPATH + 2];

	ret = 0;
	if (drive)
		*drive = 0;
	if (dir)
		*dir = 0;
	if (name)
		*name = 0;
	if (ext)
		*ext = 0;
	p = buf;
	while (*path == ' ')
		path++;
	if ((wrk = strlen(path)) > MAXPATH)
		wrk = MAXPATH;
	*p++ = 0;
	strncpy(p, path, wrk);
	p += wrk;
	*p = 0;
	wrk = 0;
	for (;;) {
		switch (*--p) {
		case '.':
			if (!wrk && !(ret & EXTENSION)) {
				ret |= EXTENSION;
				CopyIt(ext, p, MAXEXT);
			}
			continue;
		case ':':
		case 0:
			if (wrk) {
				if (*++p)
					ret |= DIRECTORY;
				CopyIt(dir, p, MAXDIR);
				p--;
				break;
			}
		case '/':
		case '\\':
			if (!wrk) {
				wrk++;
				if (*++p)
					ret |= FILENAME;
				CopyIt(name, p, MAXFILE);
				p--;
				if (*p == ':' || *p == 0)
					break;
			}
			continue;
		case '*':
		case '?':
			if (!wrk)
				ret |= WILDCARDS;
			continue;
		default:
			continue;
		}
		break;
	}
	if (*p == ':') {
		if (buf[1])
			ret |= DRIVE;
		CopyIt(drive, &buf[1], MAXDRIVE);
	}
	return ret;
}

/* joins the parts into path; a part that is NULL or empty is left out, and dir gets a '\\' at
 * its end when it has none */
void fnmerge(char *path, const char *drive, const char *dir, const char *name, const char *ext)
{
	if (drive && *drive) {
		*path++ = *drive++;
		*path++ = ':';
	}
	if (dir && *dir) {
		path = stpcpy(path, dir);
		if (path[-1] != '\\' && path[-1] != '/')
			*path++ = '\\';
	}
	if (name)
		path = stpcpy(path, name);
	if (ext)
		path = stpcpy(path, ext);
	*path = 0;
}
