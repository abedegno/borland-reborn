/* target: ovr107 */
/* tprof: ovr138 */
/* tdw: seg004_0F60 seg004_1622 */
/* opts: -mm -O -d -Y -Z */
/* READFILE.C: files that are read through a buffer */
#include <fcntl.h>
#include <io.h>
#include "FILEWIN.H"
#include "MODWIN.H"

#define IDLE_FILES	4		/* so many stay open for later */
#define NO_FILE		(-1)

unsigned bufferSize = 512;
list *openFiles;			/* of readFile */
char searches;			/* look for the file in the program's directories, too */

/* fill the buffer from the place where its next byte belongs. When reading fails, open the file anew and try again */
static void far loadBuffer(register readFile *f)
{
	long at;

	at = lseek(f->handle, seekPosition(f, 0L, SEEK_CUR), SEEK_SET);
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
int far openIfClosed(register readFile *f)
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
static int far useAgain(register readFile *f)
{
	if (openIfClosed(f)) {
		f->flags &= ~RF_IDLE;
		return 1;
	}
	return 0;
}

/* close the file and forget it; one that is to be kept is only suspended */
static void near pascal dropFile(register readFile *f)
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
int far dropIfIdle(register readFile *f)
{
	if ((f->flags & RF_IDLE) == RF_IDLE) {
		dropFile(f);
		return 0;
	}
	return 1;
}

readFile * far pascal openAnywhere(char *name, register int access)
{
	register readFile *f;

	searches = 1;
	f = openBufferedFile(name, access);
	searches = 0;
	return f;
}

/* open NAME. When memory is short, or many files are open, one that nobody uses is given up for it */
static readFile * near pascal newFile(char *name, register int access)
{
	char path[128];
	register readFile *f;

	if (!enoughMemory(2048) && forEach(openFiles, (visitor)dropIfIdle, 0)) {
		outOfMemory();
		return 0;
	}
	if ((f = newZeroed(sizeof(readFile))) != 0) {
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
				f->flags &= ~RF_IDLE;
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
	register readFile **f;
	register int n;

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

readFile * far pascal openBufferedFile(char *name, register int access)
{
	register readFile *f;

	if ((f = findOpenFile(name, access)) != 0) {
		f->flags &= ~RF_IDLE;
		return f;
	}
	return newFile(name, access);
}

readFile * far pascal fileOfHandle(register int *handle)
{
	register readFile **f;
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
	register readFile *f;

	if (handle) {
		if ((f = fileOfHandle(&handle)) == 0)
			close(handle);
		else if (openFiles->count > IDLE_FILES)
			dropFile(f);
		else
			f->flags = f->flags & ~RF_IDLE | RF_IDLE;
	}
}

void far pascal closeFile(int handle)
{
	register readFile *f;

	if ((f = fileOfHandle(&handle)) != 0 && f->handle == handle)
		dropFile(f);
}

/* bug (read, not run): when the new place is outside the buffer, SEEK_CUR counts from the end of the buffer and not from the next byte */
long far pascal seekPosition(register readFile *f, long to, int from)
{
	long at;

	if (from == SEEK_CUR) {
		register int used = f->next - f->buffer;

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

int far pascal nextByteFromFile(register readFile *f)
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
int far pascal readIntegerFromFile(register readFile *f)
{
	int high;

	high = nextByteFromFile(f) << 8;
	return high + nextByteFromFile(f);
}

/* reads up to the next line feed. What is longer than ROOM is lost, and so are carriage returns; a 0 becomes a blank */
int far pascal readLineFromFile(register char *to, int room, readFile *f)
{
	int n = 1;
	int c;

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
	return n;
}

/* the byte before the place, which goes back by one. At the start of the buffer, read the part of the file before it */
int far pascal previousByteFrom(register readFile *f)
{
	long at;

	if (f->next == f->buffer) {
		register int n;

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

int far pascal readFileBlock(char *to, register int n, readFile *f)
{
	int c;
	int wanted = n;

	while (n && (c = nextByteFromFile(f)) != END_OF_TEXT) {
		*to++ = c;
		n--;
	}
	return wanted - n;
}

#ifdef TDW
#pragma codeseg SUSPEND_TEXT	/* a piece of its own there: it calls openIfClosed() as a function of another segment */
#endif
#ifndef PROFILER
/* ---- all files, when the program ends: DOS closes them then. The windows forget their handles, and get new ones afterwards */

int far markFile(register readFile *f)
{
	f->suspended++;
	return 1;
}

int far forgetWindowFile(register window *w)
{
	register fileView *v = 0;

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

int far reopenItsFile(register window *w)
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

int far closeFileQuietly(register readFile *f)
{
	close(f->handle);
	return 1;
}

void far closeFiles(void)
{
	forEach(openFiles, (visitor)closeFileQuietly, 0);
}
