/* opts: -O1 */
/* FULLPATH.C: _fullpath(), which makes a full path of one that begins at the current directory */
#include <ctype.h>
#include <direct.h>
#include <dos.h>
#include <stdlib.h>
#include <string.h>

#define WORKSIZE	(2 * _MAX_PATH + 1)

static int pascal near isSlash(int c)
{
	return c == '\\' || c == '/';
}

/* puts the drive and the current directory in front of path if it has none, and takes out . and ..;
 * stores the result in buffer, or in a block from malloc() if buffer is NULL. Gives NULL if it does not
 * fit in buflen bytes, if the drive has no current directory, or if .. goes above the root. */
char *_fullpath(char *buffer, const char *path, size_t buflen)
{
	char *work;
	register char *out;
	register const char *in;
	int c;
	int letter;
	unsigned drive;
	unsigned size;

	if ((work = malloc(WORKSIZE)) == NULL)
		return NULL;
	in = path;
	if (isalpha(*in) && in[1] == ':') {
		letter = *in;
		drive = toupper(letter) - '@';
		in += 2;
	} else {
		_dos_getdrive(&drive);
		letter = drive + 'A' - 1;
	}
	if (!isSlash(*in)) {
		if (_getdcwd(drive, work, WORKSIZE) == NULL) {
fail:
			free(work);
			return NULL;
		}
		out = work + strlen(work);
		if (!isSlash(out[-1]))
			*out++ = '\\';
	} else {
		out = work;
		*out++ = letter;
		*out++ = ':';
	}
	strcpy(out, in);
	in = out = work;
	for (;;) {
		if ((c = *in++) == 0 || isSlash(c)) {		/* the end of a name */
			if (out[-1] == '.' && isSlash(out[-2]))
				out -= 2;
			else if (out[-1] == '.' && out[-2] == '.' && isSlash(out[-3])) {
				out -= 3;
				if (out[-1] == ':')
					goto fail;
				while (!isSlash(*--out))
					;
			}
			if (c == 0) {
				if (isSlash(out[-1]))
					out--;
				if (out[-1] == ':')
					*out++ = '\\';
				*out = 0;
				break;
			}
		}
		*out++ = c;
	}
	size = strlen(work) + 1;
	if (buffer != NULL) {
		if (size > buflen)
			goto fail;
		strcpy(buffer, work);
		free(work);
		return buffer;
	}
	return realloc(work, size);
}
