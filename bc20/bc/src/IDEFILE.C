/* target: ovr183 */
/* opts: -mm -p -Y -O -Z -d -y -DIDE */
/* IDEFILE.C: the files of the compiler and the linker, when these run in the IDE.

   A source that is open in an editor window is read from there, as it is on the screen, and not from the
   disk.  Its handle is then 1000 less a small number, so handles above FIRST_EDITOR are editor windows
   and the others are DOS's.

   Names and buffers lie in heap blocks.  The callers pass the address of the variable with the block's
   segment, and the offset; what a block's variable holds below 1000h is not a segment yet but says that
   the block is swapped out, and HEAP_MODE_SET_BIT13 brings it back. */
#include <dos.h>
#include "RTL.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "EDITOR.H"
#include "FILES.H"
#include "FILENAME.H"
#include "IDE.H"

#define FIRST_EDITOR	900
#define EDITOR_BASE	1000		/* a handle less this is what IN_EDITOR() gives: -2 for the first window, -3 ... */
#define WINDOW_OF(found)	(~(found) - 1)
#define EDITOR(number)	((windowHandle)ADDRESS(editorStates, (unsigned)((number) * EDITOR_STATE_SIZE)))

#define NEED(block)	if (*(block) <= 0x1000) HEAP_MODE_SET_BIT13(block)

extern int IN_EDITOR(char far *name);		/* 1205:0076: 0, or -2 less the window's number */
extern int fileError;				/* DS:A396: DOS's number of the last error */
#define TOO_MANY_OPEN	4

#define READ_ONLY	0
#define NEW_FILE	3

int IDE_OPEN(unsigned far *block, unsigned name, int mode)
{
	char path[80];
	windowHandle window;
	int file;

	NEED(block);
	STRING_COPY(path, ADDRESS(*block, name));
	capitalsFar(path);
	if (mode == READ_ONLY && (file = IN_EDITOR(path)) != 0) {
		window = EDITOR(WINDOW_OF(file));
		if (CallEditor(window, ED_FILE_OPEN)) {
			fileError = TOO_MANY_OPEN;
			file = -1;
		} else {
			CallEditor(window, ED_FILE_SEEK, 0L, 0);
			file += EDITOR_BASE;
		}
	} else if ((file = OPEN_FILE(path, mode)) < 0) {
		fileError = -file;
		file = -1;
	}
	return file;
}

int IDE_CREATE(unsigned far *block, unsigned name, int attributes)
{
	return IDE_OPEN(block, name, NEW_FILE);
}

int IDE_READ(int file, unsigned far *block, unsigned at, unsigned size)
{
	int got;

	if (file > FIRST_EDITOR) {
		file = WINDOW_OF((int)file - EDITOR_BASE);
		got = CallEditor(EDITOR(file), ED_FILE_READ, block, at, size);
	} else if ((got = readFile(file, ADDRESS(*block, at), size)) < 0) {
		fileError = -got;
		got = -1;
	}
	return got;
}

int IDE_WRITE(int file, unsigned far *block, unsigned at, unsigned size)
{
	int put;

	if ((put = writeFile(file, ADDRESS(*block, at), size)) < 0) {
		fileError = -put;
		put = -1;
	}
	return put;
}

void IDE_CLOSE(unsigned file)
{
	if ((int)file > FIRST_EDITOR) {
		file = WINDOW_OF((int)file - EDITOR_BASE);
		CallEditor(EDITOR(file), ED_FILE_CLOSE);
	} else if (file != -1) CLOSE_FILE(file);
}

long IDE_LSEEK(int file, long place, int from)
{
	windowHandle window;
	unsigned far *text;

	if (file > FIRST_EDITOR) {
		file = WINDOW_OF((int)file - EDITOR_BASE);
		window = EDITOR(file);
		CallEditor(window, ED_FILE_SEEK, place, from);
		text = EDITOR_RECORD(window)->text;
		NEED(text);
		return ((struct editorText far *)MK_FP(*text, 0))->position;
	}
	return seekFile(file, place, from);
}

int IDE_REMOVE(unsigned far *block, unsigned name)
{
	NEED(block);
	return deleteFile(ADDRESS(*block, name));
}

/* a second handle for the same file; not used */
int IDE_SECOND_FILE_HANDLE(int file)
{
	_BX = file;
	_AX = 0x4500;
	DOS_CALL();
	return _AX;
}
