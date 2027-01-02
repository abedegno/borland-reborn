/* in 3.0: 70 at 02A1 */
/* cc in 3.0: BC20 */
/* opts in 3.0: -mm -2 -p -Y- -O -Z -d -y */
/* BUFFERS.C: the librarian's files. TLIB uses the library's FILE; here each open file has a buffer of 8 KB, which is for reading or for writing */
#include "LIBRARY.H"

#define FILES		10

struct bufferedFile {
	farText buffer;
	unsigned at;			/* the next byte of the buffer */
	unsigned filled;		/* bytes that were read into it */
	char state;			/* BF_ */
	int handle;			/* DOS's, or -1: free */
	int atEnd;			/* nothing more to read. bug: openBuffered() does not clear it, but closeBuffered() does */
};
#define BF_OPEN		1
#define BF_CLOSED	2
#define BF_READING	3
#define BF_WRITING	4

static struct bufferedFile files[FILES];

#define SEGMENT_PLACE(p)	((unsigned far *)&(p) + 1)
#define OFFSET(p)		((unsigned)(p))

void startBuffers(void)
{
	int i;

	for (i = 0; i < FILES; i++)
		files[i].handle = NO_FILE;
}

/* number 0 is not used: it means that there is no file */
int freeFile(void)
{
	int i;

	for (i = 1; i < FILES && files[i].handle != NO_FILE; i++)
		;
	return i == FILES ? NO_FILE : i;
}

/* writes what is in the buffer, or goes back to the place up to which the buffer was used.
   bug (read, not run): that goes forward by nearly 64 KB, because the number of bytes is negated before it becomes long */
void emptyBuffer(int file)
{
	struct bufferedFile far *b;

	b = &files[file];
	if (b->state == BF_WRITING && b->at != 0) {
		IDE_WRITE(b->handle, SEGMENT_PLACE(b->buffer), OFFSET(b->buffer), b->at);
		b->at = 0;
		b->filled = 0;
	}
	if (b->state == BF_READING) {
		RTL_LSEEK(b->handle, 0 - b->at, 1);
		b->at = 0;
		b->filled = 0;
	}
}

int fillBuffer(int file)
{
	struct bufferedFile far *b;
	int count;

	b = &files[file];
	if (b->atEnd)
		return 0;
	count = IDE_READ(b->handle, SEGMENT_PLACE(b->buffer), OFFSET(b->buffer), BUFFER_SIZE);
	if (count < BUFFER_SIZE)
		b->atEnd = 1;
	b->at = 0;
	b->filled = count;
	b->state = BF_READING;
	return 1;
}

int openBuffered(farText name, int mode)
{
	int file;
	int handle;

	file = NO_FILE;
	handle = IDE_OPEN(SEGMENT_PLACE(name), OFFSET(name), mode);
	if (handle != -1)
		if ((file = freeFile()) != NO_FILE) {
			files[file].buffer = getMemory(BUFFER_SIZE, AS_IT_IS);
			if (files[file].buffer == NULL)
				return NO_FILE;
			files[file].filled = 0;
			files[file].handle = handle;
			files[file].state = BF_OPEN;
			files[file].at = 0;
		} else
			RTL_CLOSE(handle);
	return file;
}

void closeBuffered(int file)
{
	struct bufferedFile far *b;

	b = &files[file];
	emptyBuffer(file);
	if (b->buffer != NULL)
		freeMemory(b->buffer);
	RTL_CLOSE(b->handle);
	b->handle = NO_FILE;
	b->state = BF_CLOSED;
	b->at = 0;
	b->atEnd = 0;
	b->filled = 0;
}

void closeAllBuffered(void)
{
	int i;

	for (i = 0; i < FILES; i++)
		if (files[i].handle != NO_FILE)
			closeBuffered(i);
}

/* the bytes read: fewer than COUNT at the end of the file */
unsigned readBuffered(int file, farText to, unsigned count)
{
	struct bufferedFile far *b;
	unsigned left;
	unsigned have;

	left = count;
	b = &files[file];
	if (b->state == BF_WRITING)
		emptyBuffer(file);
	while (left != 0) {
		have = b->filled - b->at;
		if (left > have) {
			RTL_MEMMOVE(to, b->buffer + b->at, have);
			if (!fillBuffer(file))
				return count - left;
			to += have;
			left -= have;
		} else {
			RTL_MEMMOVE(to, b->buffer + b->at, left);
			b->at += left;
			left = 0;
		}
	}
	b->state = BF_READING;
	return count;
}

/* gives COUNT back, whatever happened to the disk */
unsigned writeBuffered(int file, farText from, unsigned count)
{
	struct bufferedFile far *b;
	unsigned room;
	unsigned all;

	all = count;
	b = &files[file];
	if (b->state == BF_READING)
		emptyBuffer(file);
	room = BUFFER_SIZE - b->at;
	if (count > room) {
		emptyBuffer(file);
		if (count > BUFFER_SIZE)
			IDE_WRITE(b->handle, SEGMENT_PLACE(from), OFFSET(from), count);
		else {
			RTL_MEMMOVE(b->buffer, from, count);
			b->at = count;
		}
	} else {
		RTL_MEMMOVE(b->buffer + b->at, from, count);
		b->at += count;
	}
	b->state = BF_WRITING;
	return all;
}

long tellBuffered(int file)
{
	emptyBuffer(file);
	return RTL_LSEEK(files[file].handle, 0L, 1);
}

long seekBuffered(int file, long at, int from)
{
	emptyBuffer(file);
	return RTL_LSEEK(files[file].handle, at, from);
}
