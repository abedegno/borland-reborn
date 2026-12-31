/* target: ovr107 */
/* tprof: ovr138 */
/* tdw: seg004_0F60 */
/* td286: seg020 */
/* td286 bc30: seg021 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr145 */
/* tdw bc30: seg005_10CC */
/* tprofw bc30: seg004_1738 */
/* td bc30: ovr111 */
/* READFILE.C: files that are read through a buffer */
#include <fcntl.h>
#include <io.h>
#include "FILEWIN.H"
#include "MODWIN.H"
#ifdef BC30
#include "FILES.H"
#include "TOOLS.H"
#endif

#define IDLE_FILES	4		/* so many stay open for later */
#define NO_FILE		(-1)

/* a file is in use (0), or nobody uses it (RF_IDLE) */
#define setIdle(f, idle)	((f)->flags = (f)->flags & ~RF_IDLE | (idle))

unsigned bufferSize = 512;
static list *openFiles;			/* of readFile */
static char searches;			/* look for the file in the program's directories, too */
#ifdef TD286
int unusedSlots;			/* match: two bytes, here or in CURSOR.C, that nothing uses; only their place is known */
#endif

/* fill the buffer from the place where its next byte belongs. When reading fails, open the file anew and try again */
static void far loadBuffer(readFile *f)
{
	long at;

	at = lseek(f->handle, seekPosition(f, 0L, SEEK_CUR), SEEK_SET);
#ifdef BC30
	if (isRemoteHandle(f->handle))		/* (read, not run) nothing is read from a network drive */
		f->got = 0;
	else
#endif
	if ((f->got = read(f->handle, f->buffer, bufferSize)) == -1) {
		close(f->handle);
		f->handle = open(f->name, f->access);
		f->line = 0;
		lseek(f->handle, at, SEEK_SET);
		if ((f->got = read(f->handle, f->buffer, bufferSize)) == -1)
			f->got = 0;
	}
	f->next = f->buffer;
	if (f->got == 0)
		*f->buffer = 0;
}

/* for forEach(): open a suspended file again; 1 when it was one */
int far openIfClosed(readFile *f)
{
	if (f->suspended) {
		f->suspended = 0;
		if (f->handle)
			close(f->handle);
		f->handle = open(f->name, f->access);
		f->line = 0;
		seekPosition(f, 0L, SEEK_SET);
		return 1;
	}
	return 0;
}

/* open a suspended file again and count it as used; 1 when it was one */
static int far useAgain(readFile *f)
{
	if (openIfClosed(f)) {
		setIdle(f, 0);
		return 1;
	}
	return 0;
}

/* close the file and forget it; one that is to be kept is only suspended */
static void near pascal dropFile(readFile *f)
{
	if (!(f->flags & RF_KEEP)) {
		close(f->handle);
		dispose(f->buffer);
		dispose(f->name);
		removeItem(openFiles, f);
		dispose(f);
	} else
		f->suspended++;
}

/* for forEach(): give up a file that nobody uses, and stop there */
int far dropIfIdle(readFile *f)
{
	if ((f->flags & RF_IDLE) == RF_IDLE) {
		dropFile(f);
		return 0;
	}
	return 1;
}

readFile * far pascal openAnywhere(char *name, int access)
{
	readFile *f;

	searches = 1;
	f = openBufferedFile(name, access);
	searches = 0;
	return f;
}

/* open NAME. When memory is short, or many files are open, one that nobody uses is given up for it */
static readFile * near pascal newFile(char *name, int access)
{
	char path[128];
	readFile *f;

	if (!enoughMemory(2048) && forEach(openFiles, (visitor)dropIfIdle, 0)) {
		outOfMemory();
		return 0;
	}
	f = newZeroed(sizeof(readFile));
	if (f) {
		if ((f->buffer = newZeroed(bufferSize)) == 0) {
			dispose(f);
			f = 0;
		} else {
			if (openFiles == 0)
				openFiles = newList(0);
			f->access = access;
			if (searches) {
				f->handle = searchDirectories(name, path, access, 1);
				f->name = copyText(path);
			} else {
				f->name = copyText(name);
				f->handle = open(name, access);
			}
			if (f->handle < 0) {
				dispose(f->name);
				dispose(f->buffer);
				dispose(f);
				f = 0;
			} else {
				if (openFiles->count >= IDLE_FILES)
					forEach(openFiles, (visitor)dropIfIdle, 0);
				setIdle(f, 0);
				f->next = f->buffer;
				loadBuffer(f);
				addItem(openFiles, f);
			}
		}
	}
	return f;
}

/* the open file NAME, if it was opened in the same way; else it is closed */
static readFile * near pascal findOpenFile(char *name, int access)
{
	readFile **f;
	int n;

	if (openFiles) {
		f = (readFile **)openFiles->items;
		for (n = 1; openFiles->count >= n; n++, f++) {
			if (strcmp((*f)->name, name) == 0) {
				if ((*f)->access == access) {
					useAgain(*f);
					return *f;
				}
				closeFile((*f)->handle);
				break;
			}
		}
	}
	return 0;
}

readFile * far pascal openBufferedFile(char *name, int access)
{
	readFile *f;

	f = findOpenFile(name, access);
	if (f) {
		setIdle(f, 0);
		return f;
	}
	return newFile(name, access);
}

readFile * far pascal fileOfHandle(int *handle)
{
	readFile **f;
	int n;

	if (openFiles && *handle) {
		f = (readFile **)openFiles->items;
		for (n = 1; openFiles->count >= n; n++, f++) {
			readFile *this = *f;

			if (this->handle == *handle) {
				if (useAgain(this))
					*handle = this->handle;
				return *f;
			}
		}
	}
	return 0;
}

/* the file is not needed now, but it may stay open */
void far pascal releaseFileHandle(int handle)
{
	readFile *f;

	if (handle) {
		f = fileOfHandle(&handle);
		if (f == 0)
			close(handle);
		else if (openFiles->count > IDLE_FILES)
			dropFile(f);
		else
			setIdle(f, RF_IDLE);
	}
}

void far pascal closeFile(int handle)
{
	readFile *f;

	f = fileOfHandle(&handle);
	if (f && f->handle == handle)
		dropFile(f);
}

/* bug (read, not run): when the new place is outside the buffer, SEEK_CUR counts from the end of the buffer and not from the next byte */
long far pascal seekPosition(readFile *f, long to, int from)
{
	long at;

	if (from == SEEK_CUR) {
		int used = f->next - f->buffer;

		at = lseek(f->handle, 0L, SEEK_CUR) - f->got + used;
		if (to == 0)
			return at;
		if (-used <= to && f->got - used > to) {
			f->next += (int)to;
			return at;
		}
	}
	at = lseek(f->handle, to, from);
	f->got = 0;
	f->next = f->buffer;
	loadBuffer(f);
	return at;
}

int far pascal nextByteFromFile(readFile *f)
{
	unsigned char c;

	c = *f->next;
	if (f->got > 0) {
		f->next++;
		if (f->buffer + f->got == f->next)
			loadBuffer(f);
	} else
		return END_OF_TEXT;
	return c;
}

/* the high byte comes first */
int far pascal readIntegerFromFile(readFile *f)
{
	int high;

	high = nextByteFromFile(f) << 8;
	return high + nextByteFromFile(f);
}

/* reads up to the next line feed. What is longer than ROOM is lost, and so are carriage returns; a 0 becomes a blank */
int far pascal readLineFromFile(char *to, int room, readFile *f)
{
	int n = 1;
	int c;
#ifdef BC30
	char *start = to;
#endif

	if ((c = nextByteFromFile(f)) == END_OF_TEXT)
		n = 0;
	else
		do {
			if (c == '\n')
				break;
			if (c == 0)
				c = ' ';
			if (n < room && c != '\r') {
				*to++ = c;
				n++;
			}
		} while ((c = nextByteFromFile(f)) != END_OF_TEXT);
	*to = 0;
#ifdef BC30
	ansiToOem(start, start);
#endif
	return n;
}

/* the byte before the place, which goes back by one. At the start of the buffer, read the part of the file before it */
int far pascal previousByteFrom(readFile *f)
{
	long at;

	if (f->next == f->buffer) {
		int n;

		if ((at = seekPosition(f, 0L, SEEK_CUR)) == 0)
			return END_OF_TEXT;
		n = bufferSize > at ? at : bufferSize;
		at -= n;
		lseek(f->handle, at, SEEK_SET);
		if ((f->got = read(f->handle, f->buffer, bufferSize)) <= 0)
			return END_OF_TEXT;
		f->next = f->buffer + n;
	}
	return (unsigned char)*--f->next;
}

int far pascal readFileBlock(char *to, int n, readFile *f)
{
	int c;
	int wanted = n;

	while (n && (c = nextByteFromFile(f)) != END_OF_TEXT) {
		*to++ = c;
		n--;
	}
	return wanted - n;
}

#ifndef PROFILER
/* ---- all files, when the program ends: DOS closes them then. The windows forget their handles, and get new ones afterwards */

int far markFile(readFile *f)
{
	f->suspended++;
	return 1;
}

int far forgetWindowFile(window *w)
{
	fileView *v = 0;

	if (w->kind == W_MODULE)
		v = viewOfModuleWindow(w);
	else if (w->kind == W_FILE)
		v = viewOfFileWindow(w);
	if (v) {
		v->handle = 0;
		v->atLine = 0;
	}
	return 0;
}

void far suspendFiles(void)
{
	forEach(openFiles, (visitor)markFile, 0);
	findWindow((windowTest)forgetWindowFile, 0);
}

int far reopenItsFile(window *w)
{
	if (w->kind == W_MODULE)
		openItsAgain(w);
	else if (w->kind == W_FILE)
		openItsFile(w);
	return 0;
}

void far reopenFiles(void)
{
	forEach(openFiles, (visitor)openIfClosed, 0);
	findWindow((windowTest)reopenItsFile, 0);
}
#endif

int far closeFileQuietly(readFile *f)
{
	close(f->handle);
	return 1;
}

void far closeFiles(void)
{
	forEach(openFiles, (visitor)closeFileQuietly, 0);
}
