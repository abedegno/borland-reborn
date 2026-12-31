/* target: ovr098 */
/* tdw: seg039_1438 */
/* td286: seg051 */
/* td286 bc30: seg054 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg051_146A */
/* td bc30: ovr101 */
/* DUMPCMDS.C: commands of the local menus of the CPU and the Dump window: blocks of the program's memory, and ports */
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "ASK.H"
#include "FILES.H"
#include "TARGET.H"
#include "EXPR.H"
#include "REMOTE.H"
#include "CPUWIN.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef BC30
#include "MOUSE.H"
#include "CPUPARTS.H"
#endif

/* the longest block that a routine does at once, and an offset that is far enough from the end of the segment for it */
#define PIECE		0x4000
#define LAST_OFFSET	0xC000
#define NEXT_PIECE(a)	if ((a).offset > LAST_OFFSET) { (a).offset -= PIECE; (a).segment += PIECE >> 4; }

#define LAST_ADDRESS	0xFFFFFL	/* a block can have 1 MB less a byte */
#define COUNT_TOO_LARGE	BY_VERSION(26, 23)		/* errors: "Count value too large" */
#define CANNOT_READ	BY_VERSION(24, 21)		/* "Error reading block into memory" */
#define CANNOT_WRITE	BY_VERSION(25, 22)		/* "Error writing block to disk" */
#define ASK_PORT	10		/* headings: "Enter port number" */
#define ASK_PORT_VALUE	11		/* "Enter port number, value to output" */
#define ASK_CLEAR	12		/* "Enter memory address, count" */
#define ASK_MOVE	13		/* "Enter source address, destination, count" */
#define ASK_FILL	14		/* "Enter address, count, byte value" */
#define ASK_LOAD	15		/* "Enter memory address, count" */
#define ASK_STORE	16
#define ASK_READ_FILE	17		/* "Enter read file name" */
#define ASK_WRITE_FILE	18		/* "Enter write file name" */
#define PORT_HELP	BY_VERSION(0x105, 0x107)
#ifdef BC30				/* while a block is selected in the pane, only the rest is asked for */
#ifdef TD286				/* it does not ask for selectors */
#define ASK_FILL_SELECTION 41		/* the byte */
#define ASK_MOVE_SELECTION 42		/* where it goes */
#define FAR_POINTER(a)	(*(void far **)&(a))	/* an address */
#else
#define ASK_FILL_SELECTION 43
#define ASK_MOVE_SELECTION 44
#endif
#endif

/* the registers of a CGA, MDA or EGA: the program's screen has to be there while one of them is written */
#define FIRST_VIDEO_PORT 0x3B0
#define LAST_VIDEO_PORT	0x3DF

static list *oldBlocks;			/* what was typed before: addresses of blocks, ... */
static list *blockFiles;			/* ... files, ... */
static list *portsOut;				/* ... ports with the values to put out ... */
static list *ports;				/* ... and ports */
char screenGiven = 0;			/* giveScreenFor() has done it */

static void near pascal giveScreenFor(int port)
{
	screenGiven = 0;
#ifdef TDW
	if (port >= FIRST_VIDEO_PORT && port <= LAST_VIDEO_PORT) {
#else
	if (!linkOpen && port >= FIRST_VIDEO_PORT && port <= LAST_VIDEO_PORT) {
#endif
#ifdef BC30
		hideMouse();
#endif
		giveScreen();
		screenGiven++;
	}
}

static void near returnScreen(void)
{
#ifdef BC30
	if (screenGiven) {
		takeScreenBack();
		showMouse();
	}
#else
	if (screenGiven)
		takeScreenBack();
#endif
}

/* the address and the length of a block, out of *TEXT; 0 after a message. An offset alone is one of the program's DS: the
   segment that the callers have put in AT is lost */
static int far pascal blockIn(char **text, address *at, long *count)
{
	at->segment = programDs;
	if (parseTypedAddressOrValue(text, at, AN_ADDRESS, 0)) {
		*count = 0;
		if (parseTypedAddressOrValue(text, (address *)count, A_NUMBER, 0)) {
			if (*(unsigned long *)count <= LAST_ADDRESS)
				return 1;
			showMessage(&errors[COUNT_TOO_LARGE]);
		}
	}
	return 0;
}

#ifdef BC30
/* the block that is selected in the data pane of W, or else what the user types */
static int far pascal askBlock(window *w, int title, address *at, long *count)
{
	cpuData *d = CPU(w);
	int answered = 0;
	char *text;

	if (d->data.selecting) {
		int size;

		size = 0;
		selectedBlock(w, at, &size);
		*count = (unsigned)size;
		answered = 1;
	} else {
		if ((text = askText(&headings[title], &oldBlocks)) != 0) {
			char *s;

			s = text;
			answered = blockIn(&s, at, count);
			dispose(text);
		}
	}
	return answered;
}
#define ASK_BLOCK(w, title, at, count)	askBlock(w, title, at, count)
#else
#define ASK_BLOCK(w, title, at, count)	askBlock(title, at, count)
static int far pascal askBlock(int title, address *at, long *count)
{
	char *s;
	char *text;
	int answered = 0;

	text = askText(&headings[title], &oldBlocks);
	if (text) {
		s = text;
		answered = blockIn(&s, at, count);
		dispose(text);
	}
	return answered;
}
#endif

static void near pascal fill(address *to, unsigned long count, char c)
{
	address at;

	at = *to;
	while (count > PIECE) {
		NEXT_PIECE(at)
		target->fillMemory(MK_FP(at.segment, at.offset), c, PIECE);
		at.offset += PIECE;
		count -= PIECE;
	}
	target->fillMemory(MK_FP(at.segment, at.offset), c, count);
}

int far clearBlock(window *w)
{
	address at;
	long count;
	cpuData *d = CPU(w);

	at.segment = d->data.at.segment;
	if (ASK_BLOCK(w, ASK_CLEAR, &at, &count)) {
		fill(&at, count, 0);
		d->data.segment = -1;
		programChanged();
		return 1;
	}
	return 0;
}

#ifdef BC30
/* bugs (read, not run): here and in moveMemoryBlock() it does not matter whether blockIn() has failed. When it was the address that
   was wrong, COUNT was never set */
int far fillMemoryBlock(window *w)
{
	cpuData *d = CPU(w);
	int done;
	int title;
	address at;
	address value;
	long count;
	char *text;

	done = 0;
	title = d->data.selecting ? ASK_FILL_SELECTION : ASK_FILL;
	if ((text = askText(&headings[title], &oldBlocks)) != 0) {
		char *s;

		s = text;
		at.segment = d->data.at.segment;
		if (d->data.selecting) {
			count = 0;
			selectedBlock(w, &at, (int *)&count);
		} else
			blockIn(&s, &at, &count);
		if (parseTypedAddressOrValue(&s, &value, A_NUMBER, 0)) {
			fill(&at, count, value.offset);
			d->data.segment = -1;
			programChanged();
			done = 1;
		}
		dispose(text);
	}
	return done;
}

int far moveMemoryBlock(window *w)
{
	cpuData *d = CPU(w);
	int done;
	int title;
	address from, to;
	unsigned long count;
	char *text;

	done = 0;
	title = d->data.selecting ? ASK_MOVE_SELECTION : ASK_MOVE;
	if ((text = askText(&headings[title], &oldBlocks)) != 0) {
#ifndef TD286
		char *s;
		int valid;
		char fromEnd;		/* the block goes to higher addresses that are a part of it */
#else
		char fromEnd;		/* the block goes to higher addresses that are a part of it */
		char *s;
		int valid;
#endif

		s = text;
		from.segment = to.segment = d->data.at.segment;
		if (parseTypedAddressOrValue(&s, &from, AN_ADDRESS, 0)) {
			if (d->data.selecting) {	/* what was typed is the destination */
				count = 0;
				to = from;
				selectedBlock(w, &from, (int *)&count);
				valid = 1;
			} else
				valid = blockIn(&s, &to, (long *)&count);
			if (valid) {
#ifdef TD286
				fromEnd = FP_SEG(FAR_POINTER(from)) == FP_SEG(FAR_POINTER(to)) && from.offset < to.offset && to.offset - from.offset < count;
#elif defined(TDW)
				fromEnd = from.segment == to.segment && from.offset < to.offset && to.offset - from.offset < count;
#else
				/* bug (read, not run): it does not look whether both have the same segment */
				if (from.offset < to.offset && (unsigned long)to.offset - from.offset < count)
					fromEnd = 1;
				else
					fromEnd = 0;
#endif
				if (fromEnd) {
					from.offset += count;
					to.offset += count;
				}
				while (count > PIECE) {
					if (fromEnd) {
						from.offset -= PIECE;
						to.offset -= PIECE;
					}
#ifndef TD286				/* a selector of a Windows program cannot be moved on */
					if (!isWindows())
#endif
					{
						NEXT_PIECE(from)
						NEXT_PIECE(to)
					}
					target->moveMemory(MK_FP(to.segment, to.offset), MK_FP(from.segment, from.offset), PIECE);
					if (!fromEnd) {
						from.offset += PIECE;
						to.offset += PIECE;
					}
					count -= PIECE;
				}
				if (fromEnd) {
					from.offset -= count;
					to.offset -= count;
				}
			}
			target->moveMemory(MK_FP(to.segment, to.offset), MK_FP(from.segment, from.offset), count);
			d->data.segment = -1;
			programChanged();
			done = 1;
		}
	}
	dispose(text);
	return done;
}
#else
int far fillMemoryBlock(window *w)
{
	cpuData *d = CPU(w);
	int done;
	address at;
	address value;
	long count;
	char *text;

	done = 0;
	if ((text = askText(&headings[ASK_FILL], &oldBlocks)) != 0) {
		char *s;

		s = text;
		at.segment = d->data.at.segment;
		if (blockIn(&s, &at, &count) && parseTypedAddressOrValue(&s, &value, A_NUMBER, 0)) {
			fill(&at, count, value.offset);
			d->data.segment = -1;
			programChanged();
			done = 1;
		}
		dispose(text);
	}
	return done;
}

int far moveMemoryBlock(window *w)
{
	cpuData *d = CPU(w);
	int done;
	address from, to;
	unsigned long count;
	char *text;

	done = 0;
	if ((text = askText(&headings[ASK_MOVE], &oldBlocks)) != 0) {
		char *s;

		s = text;
		from.segment = to.segment = d->data.at.segment;
		if (parseTypedAddressOrValue(&s, &from, AN_ADDRESS, 0) && blockIn(&s, &to, (long *)&count)) {
			while (count > PIECE) {
				NEXT_PIECE(from)
				NEXT_PIECE(to)
				target->moveMemory(MK_FP(to.segment, to.offset), MK_FP(from.segment, from.offset), PIECE);
				from.offset += PIECE;
				to.offset += PIECE;
				count -= PIECE;
			}
			target->moveMemory(MK_FP(to.segment, to.offset), MK_FP(from.segment, from.offset), count);
			d->data.segment = -1;
			programChanged();
			done = 1;
		}
	}
	dispose(text);
	return done;
}

#endif

/* bugs (read, not run), here and in storeToFile(): it does not look whether the file could be opened, and leaves it open when
   no block is given */
int far loadBlock(window *w)
{
	cpuData *d = CPU(w);
	int done;
	address at;
	long count;
	char *name;
	int file;

	done = 0;
	if ((name = chooseFileName(&headings[ASK_READ_FILE], anyFile, FILE_EXISTS, &blockFiles)) != 0) {
		file = open(name, O_RDONLY | O_BINARY);
		at.segment = d->data.at.segment;
		if (ASK_BLOCK(w, ASK_LOAD, &at, &count)) {
			if (count == 0)
				count = bytesOfOpenFile(file);
			if (target->loadMemory(file, at, count) == -1)
				showMessage(&errors[CANNOT_READ]);
			else
				done = 1;
			d->data.segment = -1;
			programChanged();
			close(file);
		}
		dispose(name);
	}
	return done;
}

int far storeToFile(window *w)
{
	cpuData *d = CPU(w);
	int done;
	address at;
	long count;
	char *name;

	done = 0;
	if ((name = chooseFileName(&headings[ASK_WRITE_FILE], noText, FILE_NEW, &blockFiles)) != 0) {
		int file;

		file = open(name, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE);
		at.segment = d->data.at.segment;
		if (ASK_BLOCK(w, ASK_STORE, &at, &count)) {
			if (target->storeMemory(file, at, count) == -1)
				showMessage(&errors[CANNOT_WRITE]);
			else
				done = 1;
			close(file);
		}
		dispose(name);
	}
	return done;
}

static int near pascal askPort(int *port)
{
	address at;

	if (askAddress(&at, 0, &headings[ASK_PORT], &ports)) {
		giveScreenFor(*port = at.offset);
		return 1;
	}
	return 0;
}

static int near pascal askPortValue(int *port, int *value)
{
	int answered;
	char *text;

	answered = 0;
	text = askText(&headings[ASK_PORT_VALUE], &portsOut);
	if (text) {
		if (twoNumbers(text, port, value) == 2) {
			giveScreenFor(*port);
			answered = 1;
		}
		dispose(text);
	}
	return answered;
}

static void near pascal showPort(int port, int value, char isWord)
{
	char text[82];
	message m;
	char *s;

	returnScreen();
	sprintf(text, "Port: %u 0x%x, value: %d 0x", port, port, value);
	s = text + strlen(text);
	if (isWord)
		hexWord(s, value);
	else
		hexByte(s, value);
	m.text = text;
	m.help = PORT_HELP;
	showWithoutBeep(&m);
}

int far readBytePort(void)
{
	int port;

	if (askPort(&port))
		showPort(port, target->readPortByte(port), 0);
	return 0;
}

int far sendPortByte(void)
{
	int port, value;

	if (askPortValue(&port, &value))
		target->writePortByte(port, value);
	returnScreen();
	return 0;
}

int far inWord(void)
{
	int port;

	if (askPort(&port))
		showPort(port, target->readPortWord(port), 1);
	returnScreen();
	return 0;
}

int far sendPortWord(void)
{
	int port, value;

	if (askPortValue(&port, &value))
		target->writePortWord(port, value);
	returnScreen();
	return 0;
}

/* the Dump window's own functions are part of this module in Turbo Debugger 286 and Turbo Debugger for Windows */
#if defined(TD286) || defined(TDW)
#include "DUMPWIN.C"
#endif
