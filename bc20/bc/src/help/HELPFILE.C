/* target: ovr160 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 30 at 1CD2 */
/* HELPFILE.C: finds a word in the index of the help file. Each entry: a byte with the number of new letters (5 bits) and of the
   letters shared with the entry before (3 bits), the new letters, and the number of the text. */
#include "RTL.H"
#include "HANDLES.H"
#include "CATCH.H"
#include "HELPFILE.H"
#include "FILENAME.H"

static char *indexWord;         /* the entry that was read last */
static int entriesLeft;
static unsigned indexHandle;
static unsigned indexAt;        /* of the next entry */
static int textNumber;          /* what the entry leads to */

static void openIndex(unsigned handle, char *word)
{
	indexHandle = handle;
	indexAt = 2;
	indexWord = word;
	entriesLeft = *(int far *)handleAddress(handle);
}

/* Reads the next entry of the index: its word to where openIndex() was told, and textNumber. An entry begins with a byte: how many
   letters it shares with the word before (the upper 3 bits) and how many follow (the lower 5).
   Returns the length of the word, or -1 after the last */
static int nextEntry(void)
{
	char far *entry;
	unsigned char shared;
	char *to;
	int letters;

	if (entriesLeft-- == 0) return -1;
	entry = handleAddress(indexHandle) + indexAt;
	shared = *entry++;
	letters = shared & 0x1F;
	RTL_MEMMOVE(to = indexWord + (shared >>= 5), entry, letters);
	to[letters] = 0;
	textNumber = *(int far *)(entry + letters);
	indexAt += letters + 3;
	return shared + letters;
}

/* the number of the help text about WORD, or 0 */
int findInIndex(char far *word)
{
	unsigned index;
	int length, oldMode, n;
	char found[40];

	length = STRING_LENGTH(word);
	oldMode = noMemoryMode;
	noMemoryMode = 1;
	if (CATCH_ERROR()) {
		catchDepth--;
		noMemoryMode = oldMode;
		return 0;
	}
	index = readIndex();
	openIndex(index, found);
	while ((n = nextEntry()) >= 0)
		if (n == length && compareLetters(word, found, n) == 0) break;
	freeHandle(index);
	catchDepth--;
	noMemoryMode = oldMode;
	return n < 0 ? 0 : textNumber;
}
