/* target: ovr159 */
/* opts: -mm -p -Y -O -Z -d -B */
/* in 3.0: 30 at 14ED */
/* opts in 3.0: -B */
/* HELPREAD.C: the help file, TCHELP.TCH.

   It begins with a text (signature), 0, a stamp, and VERSION.  Then come records, each with a byte for its kind and a word
   for its size before it: the header, the table of the most frequent letters, and the table of the topics with three bytes for
   the place of each.  Behind that table is the index (HELPFILE.C).  A topic has two records: its packed text, and three words with its
   links behind them.  The three words are the topic before it and the one after it on the same page, and the number of links. */
#include "HELPPAGE.H"
#include "RTL.H"
#include "KEYS.H"
#include "FILES.H"
#include "FILENAME.H"
#include "HELPFILE.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "CATCH.H"
#include "ROOM.H"
#include "MENUCMDS.H"
#include "NOTICE.H"
#include "EDBUFFER.H"
#include "VERSION.H"


#ifdef TC101
#define VERSION		5
#elif defined BC30
#define VERSION		'4'
#else
#define VERSION		'3'
#endif
#ifdef BC30
#define HELP_FILE	helpFileNames[activeHelpFile]
#else
#define HELP_FILE	helpFileName
#endif
#define SIGNATURE_SIZE	40
#define PLACE_SIZE	3		/* a place in the file, in the table of the topics */
#define NO_PLACE	(-1L)		/* two special places */
#define NOT_WRITTEN	(-2L)
#define FROM_START	0		/* for seekFile */
#define FROM_HERE	1

struct recordHeader {
	char kind;
	unsigned size;
};
#define RECORD_HEADER	sizeof(struct recordHeader)

/* what is known of a topic.  The last four that were asked for are kept while a page is read */
struct topic {
	unsigned number;		/* 0: none */
	long at;			/* of the text, behind the record's header */
	unsigned size;
	unsigned before, after;		/* from here on as in the file */
	int links;
};
#define TOPICS_KEPT	4

/* in the packed text a nibble is one of the first 14 letters of the table, or */
#define REPEAT		0x0E		/* the next nibble, + 2, is how often the letter behind it comes */
#define WHOLE_LETTER	0x0F		/* the next two are a letter */
#define END_OF_TEXT	1		/* a letter */
#define FREQUENT	14
#define HEADER_SIZE	9

char helpStamp[] = "$*$* &&&&$*$";		/* the help file begins with it, behind a byte (inferred) */

/* ---- while a page is read */
unsigned bytesAllocated;					/* size of the block with its lines */
unsigned endOfText;				/* what is used of it */
unsigned place;					/* of the next packed byte */
unsigned linkAt;				/* the same as endOfText for the links */
unsigned far *textAt;				/* the word that has the segment of the lines */
struct topic near *topicCache;			/* on the stack of loadHelpText() */

/* ---- while the file is open */
int file;
unsigned topicsInFile;
long topicStarts;				/* where the table is */
struct {
	char unused[8];
	unsigned char margin;
	char version;			/* of the table that follows: 2, by THELP.COM; not asked for here */
	char letters[FREQUENT];
} header;

struct helpPage near *filling;			/* the page */
char near *lineEnd;					/* of the line that is being unpacked */
unsigned packedBlock;
char near *unpacked;					/* the line */

/* a message that itself has no help */
static void helpTrouble(const char far *text, char *name, int keepMenus)
{
	noHelp = 1;
	showNoticeOver(NK_ERROR | NK_CANCEL, keepMenus, text, FILE_NAME_NEXT, (char far *)name, 0L);
	noHelp = 0;
}

/* reads the head of the record at which the file stands, and returns the size of what follows */
static unsigned recordSize(void)
{
	struct recordHeader record;

	readFile(file, (char far *)&record, RECORD_HEADER);
	return record.size;
}

/* reads the index into a block and returns its handle; the caller frees it */
unsigned readIndex(void)
{
	unsigned index, size;

	seekFile(file, topicStarts + (long)topicsInFile * PLACE_SIZE, FROM_START);
	size = recordSize();
	if ((index = allocHandle(size)) == NO_HANDLE) GIVE_UP();
	readFile(file, ADDRESS(index, 0), size);
	unlockHandle(index);
	return index;
}

static void forgetTopics(void)
{
	int n;
	struct topic near *topic;

	n = TOPICS_KEPT;
	topic = topicCache;
	while (n--) {
		topic->number = 0;
		topic++;
	}
}

/* where a topic is in the file, and its size: as kept from the last time, or read from the file */
static struct topic near *findTopic(unsigned number)
{
	unsigned wanted = number;
	int i;
	long at;

	for (i = 0; i < TOPICS_KEPT; i++)
		if (topicCache[i].number == number) return &topicCache[i];
	RTL_MEMMOVE(topicCache + 1, topicCache, (TOPICS_KEPT - 1) * sizeof(struct topic));
	wanted = number;
	for (;;) {
		if (wanted >= topicsInFile) wanted = CONTENTS_TOPIC;
		seekFile(file, topicStarts + (long)wanted * PLACE_SIZE, FROM_START);
		readFile(file, (char far *)&at, PLACE_SIZE);
		((int *)&at)[1] = ((char *)&at)[2];
		if (at == NO_PLACE) wanted = CONTENTS_TOPIC;
		else if (at == NOT_WRITTEN) wanted = CONTENTS_TOPIC;
		else break;
	}
	topicCache->at = at + RECORD_HEADER;
	seekFile(file, at, FROM_START);
	topicCache->size = recordSize();
	seekFile(file, (long)topicCache->size + RECORD_HEADER, FROM_HERE);
	readFile(file, (char far *)&topicCache->before, 3 * sizeof(int));
	topicCache->number = number;
	return topicCache;
}

/* goes to a topic in the file and returns its size */
static unsigned seekTopic(unsigned number)
{
	struct topic near *topic;

	topic = findTopic(number);
	seekFile(file, topic->at, FROM_START);
	return topic->size;
}

static void readLinks(unsigned number)
{
	struct topic near *topic;
	unsigned size;
	int links;

	topic = findTopic(number);
	if ((links = topic->links) == 0) return;
	size = linkAt + links * 2;
	if (blockSize(filling->links) < size && resizeHandle(filling->links, size)) GIVE_UP();
	seekFile(file, topic->at + topic->size + RECORD_HEADER + 3 * sizeof(int), FROM_START);
	readFile(file, ADDRESS(filling->links, linkAt), size - linkAt);
	linkAt = size;
	filling->linkCount += links;
}

/* copies the line that was unpacked into the page's block */
static void keepLine(void)
{
	unsigned length, used;

	length = lineEnd - unpacked;
	used = length + endOfText;
	while (used > bytesAllocated)
		if (resizeHandle(filling->text, bytesAllocated += 0x800)) GIVE_UP();
	RTL_MEMMOVE(ADDRESS(*textAt, endOfText), unpacked, length);
	endOfText = used;
	lineEnd = unpacked;
}

/* reads the text of a topic and adds its lines to the page */
static void unpackText(unsigned number)
{
	char upperHalf, twoNibbles, repeat;	/* TWONIBBLES: the byte that was read last */
	char line[128];
	unsigned size;

	lineEnd = unpacked = line;
	size = seekTopic(number);
	POOL_INIT(&packedBlock, size);
	if (memoryShort()) GIVE_UP();
	if (CATCH_ERROR()) {
		catchDepth--;
		FREE_HANDLE_BLOCK(&packedBlock);
		GIVE_UP();
	}
	readFile(file, ADDRESS(packedBlock, 0), size);
	place = 0;
	upperHalf = 0;
	repeat = 0;
nextLetter:
	asm xor	byte ptr upperHalf, 1
	asm je	upper
	asm mov	es, packedBlock
	asm mov	bx, place
	asm inc	word ptr place
	asm mov	al, es:[bx]
	asm mov	twoNibbles, al
	asm and	al, 0x0F
	asm jmp	haveNibble
upper:
	asm mov	al, twoNibbles
	asm mov	cl, 4
	asm shr	al, cl
haveNibble:
	asm cmp	al, REPEAT
	asm jae	special
	asm mov	bx, offset header.letters
	asm xlat
	asm jmp	short haveLetter
special:
	asm jne	wholeLetter
	asm xor	byte ptr upperHalf, 1
	asm je	upperCount
	asm mov	es, packedBlock
	asm mov	bx, place
	asm inc	word ptr place
	asm mov	al, es:[bx]
	asm mov	twoNibbles, al
	asm and	al, 0x0F
	asm jmp	haveCount
upperCount:
	asm mov	al, twoNibbles
	asm mov	cl, 4
	asm shr	al, cl
haveCount:
	asm add	al, 2
	asm mov	repeat, al
	asm jmp	nextLetter
wholeLetter:
	asm mov	es, packedBlock
	asm mov	bx, place
	asm inc	word ptr place
	asm test byte ptr upperHalf, 1
	asm jne	twoBytes
	asm mov	al, es:[bx]
	asm jmp	haveLetter
twoBytes:					/* its lower half was in the last byte */
	asm mov	al, twoNibbles
	asm mov	cl, 4
	asm shr	al, cl
	asm xchg al, ah
	asm mov	al, es:[bx]
	asm mov	twoNibbles, al
	asm shl	al, cl
	asm or	al, ah
haveLetter:
	asm cmp	al, END_OF_TEXT
	asm je	end
	asm cmp	byte ptr repeat, 0
	asm je	once
	asm and	al, al
	asm jne	fill
	asm mov	bx, filling			/* that many empty lines */
	asm mov	al, repeat
	asm cbw
	asm add	[bx].lineCount, ax
	asm sub	ax, ax
fill:
	asm push ss
	asm pop	es
	asm push di
	asm mov	dx, lineEnd
	asm mov	di, dx
	asm sub	cx, cx
	asm xchg cl, repeat
	asm add	dx, cx
	asm mov	lineEnd, dx
	asm cld
	asm rep stosb
	asm pop	di
	asm jmp	nextLetter
once:
	asm mov	bx, lineEnd
	asm inc	word ptr lineEnd
	asm mov	[bx], al
	asm and	al, al
	asm jne	inLine
	keepLine();
	filling->lineCount++;
inLine:
	asm jmp	nextLetter
end:
	keepLine();
	FREE_HANDLE_BLOCK(&packedBlock);
	catchDepth--;
}

/* reads all topics of the page on which page->at.topic is */
int loadHelpText(struct helpPage near *page, int near *line)
{
	int good;
	unsigned number;
	int before;
	struct topic kept[TOPICS_KEPT];

	good = 1;
	topicCache = kept;
	forgetTopics();
	if (CATCH_ERROR())
		good = 0;
	else {
		filling = page;
		for (number = filling->at.topic; (before = findTopic(number)->before) != 0; number = before)
			;
		bytesAllocated = blockSize(filling->text);
		endOfText = 0;
		textAt = handleWord(filling->text);
		filling->textSize = 0;
		filling->lineCount = 0;
		linkAt = 0;
		filling->linkCount = 0;
		while (number) {
			if (filling->at.topic == number) *line = filling->lineCount;
			unpackText(number);
			readLinks(number);
			number = findTopic(number)->after;
		}
		filling->textSize = endOfText;
		if (resizeHandle(filling->text, endOfText)) GIVE_UP();
		filling->flags |= HP_WRAPS;
	}
	catchDepth--;
	return good;
}

int sideMargin(void)
{
	return header.margin;
}

void closeHelpFile(void)
{
	CLOSE_FILE(file);
}

int openHelpFile(REGISTER_20 int keepMenus)
{
#ifdef TC101
	register unsigned left;
	char name[PATH_SIZE], text[SIGNATURE_SIZE];
	register char *next;
#else
	char *next;
	char name[PATH_SIZE], text[SIGNATURE_SIZE];
	register unsigned left;
#endif

#ifdef BC30
	if (activeHelpFile > HELP_FILES - 1) activeHelpFile = 0;
#endif
	copyText(name, HELP_FILE);
	findDefaultPath(emptyText, name, name);
	if (name[0] == 0) copyText(name, HELP_FILE);
	if ((file = OPEN_FILE(name, READ_ONLY)) <= 0) {
		helpTrouble(cannotFindFile, name, keepMenus);
		return 0;
	}
	left = SIGNATURE_SIZE;
	next = text;
	do {
		readFile(file, next, 1);
	} while (*next++ && --left);
	if ((left ? compareTexts(text, helpFileMark) : compareLetters(text, helpFileMark, SIGNATURE_SIZE)) == 0
		&& (readFile(file, text, textLength(helpStamp) + 2), compareTexts(text + 1, helpStamp)) == 0) {
		readFile(file, text, 2);
		if (text[0] != VERSION)
			helpTrouble(wrongHelpVersion, name, keepMenus);
		else {
			recordSize();
			readFile(file, (char far *)&header, HEADER_SIZE);
			recordSize();
			readFile(file, (char far *)&header.version, FREQUENT + 1);
			recordSize();
			readFile(file, (char far *)&topicsInFile, 2);
			topicStarts = seekFile(file, 0L, FROM_HERE);
			return 1;
		}
	} else
		helpTrouble(invalidHelpFile, name, keepMenus);
	CLOSE_FILE(file);
	return 0;
}
