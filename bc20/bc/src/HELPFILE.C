/* target: ovr160 */
/* opts: -mm -p -Y -O -Z -d -y */
/* Finds a word in the index of the help file. Each entry: a byte with the number of new letters (5 bits) and of the
   letters shared with the entry before (3 bits), the new letters, and the number of the text. */
#include "RTL.H"
#include "HANDLES.H"
#include "CATCH.H"
#include "HELPFILE.H"

extern char *indexWord;                         /* DS:9A38 */
extern int entriesLeft;                         /* DS:9A3A */
extern unsigned indexHandle;                    /* DS:9A3C */
extern unsigned indexAt;                        /* DS:9A3E */
extern int entryText;                           /* DS:9A40 */

static void openIndex(unsigned handle, char *word)
{
    indexHandle = handle;
    indexAt = 2;
    indexWord = word;
    entriesLeft = *(int far *)handleAddress(handle);
}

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
    entryText = *(int far *)(entry + letters);
    indexAt += letters + 3;
    return shared + letters;
}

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
    return n < 0 ? 0 : entryText;
}
