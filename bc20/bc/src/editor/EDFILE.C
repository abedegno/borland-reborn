/* target: ovr152 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 27 at 0000 */
/* EDFILE.C: what the rest of the IDE asks the editor. Is a file open in a window, and how old is its text there? Also
   the engine's needs: a waiting key, memory for the pieces of a text, and the cursor */
#include <dos.h>
#include "RTL.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "PROJECT.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "HELPNUMS.H"
#include "EDBUFFER.H"

#define MOST_BLOCKS	824		/* all texts together have no more pieces */

int closingAll;				/* above 0 while all windows are closed */
int namesUsed;				/* how many names newNoName() has given */
#ifdef TC101
char lastBlockFile[PATH_SIZE];		/* for EDBUFFER.C: the file of the last block that was read or written */
#endif
int editBlocksLeft;


struct openFile far *findFileRecord(char *name)
{
	int at, number;
	struct openFile far *file;
	char path[PATH_SIZE];

	fullPath(path, name);
	at = 0;
	while ((number = nextUsedInPool(openFilePool, &at)) != -1) {
		file = OPEN_FILE_AT(FP_SEG(handleAddress(openFilePool)), offsetInPool(openFilePool, number));
		if (STRING_COMPARE(path, file->name) == 0) return MK_FP(openFilePool, FP_OFF(file));
	}
	return 0;
}

int inEditor(char far *name)
{
	struct openFile far *file;
	struct editorWindow far *window;
	unsigned far *text;
	char path[PATH_SIZE];

	STRING_COPY(path, name);
	if ((file = findFileRecord(path)) != 0) {
		text = FILE_RECORD(file)->text;
		for (window = FIRST_WINDOW(); window->page != LAST_RECORD; NEXT_WINDOW(window)) {
			if (window->text == text) return -2 - FP_OFF(window) / EDITOR_STATE_SIZE;
		}
	}
	return 0;
}

long editorFileTime(char far *name)
{
	struct openFile far *file;
	char path[PATH_SIZE];

	STRING_COPY(path, name);
	if ((file = findFileRecord(path)) != 0) return FILE_RECORD(file)->time;
	return UNKNOWN;
}

void setTextTime(char far *name, long time)
{
	struct openFile far *file;
	char path[PATH_SIZE];

	STRING_COPY(path, name);
	if ((file = findFileRecord(path)) != 0) FILE_RECORD(file)->time = time;
}

/* the engine leaves its painting when a key waits */
int keyIsWaiting(void)
{
	if (updating) return 0;
	helpNumber = HC_EDITOR_WINDOW;
	statusText = statusForState();
	return PEEK_KEY();
}

void initEditorFiles(void)
{
	editBlocksLeft = MOST_BLOCKS;
}

unsigned far *takeEditMemory(unsigned size)
{
	unsigned handle;

	if (editBlocksLeft) {
		handle = allocHandle(size);
		if (handle != NO_HANDLE) {
			--editBlocksLeft;
			unlockHandle(handle);
			return handleWord(handle);
		}
	}
	return 0;
}

void dropBlock(unsigned far *block)
{
	freeHandle(handleOfWord(block));
	++editBlocksLeft;
}

void placeEditCursor(int column, int line)
{
	if (column) {
		setCursor(cursorShape(textFlags & OVERWRITE_MODE ? CURSOR_BLOCK : CURSOR_LINE));
		moveCursor(column, line);
	} else setCursor(cursorShape(CURSOR_HIDDEN));
}
