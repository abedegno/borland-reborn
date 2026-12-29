/* target: ovr098 */
/* opts: -mm -O -d -Y -Z */
/* DUMPCMDS.C: commands of the local menus of the CPU and the Dump window: blocks of the program's memory, and ports */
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

/* the longest block that a routine does at once, and an offset that is far enough from the end of the segment for it */
#define PIECE		0x4000
#define LAST_OFFSET	0xC000
#define NEXT_PIECE(a)	if ((a).offset > LAST_OFFSET) { (a).offset -= PIECE; (a).segment += PIECE >> 4; }

#define LAST_ADDRESS	0xFFFFFL	/* a block can have 1 MB less a byte */
#define COUNT_TOO_LARGE	26		/* errors: "Count value too large" */
#define CANNOT_READ	24		/* "Error reading block into memory" */
#define CANNOT_WRITE	25		/* "Error writing block to disk" */
#define ASK_PORT	10		/* headings: "Enter port number" */
#define ASK_PORT_VALUE	11		/* "Enter port number, value to output" */
#define ASK_CLEAR	12		/* "Enter memory address, count" */
#define ASK_MOVE	13		/* "Enter source address, destination, count" */
#define ASK_FILL	14		/* "Enter address, count, byte value" */
#define ASK_LOAD	15		/* "Enter memory address, count" */
#define ASK_STORE	16
#define ASK_READ_FILE	17		/* "Enter read file name" */
#define ASK_WRITE_FILE	18		/* "Enter write file name" */
#define PORT_HELP	0x105

/* the registers of a CGA, MDA or EGA: the program's screen has to be there while one of them is written */
#define FIRST_VIDEO_PORT 0x3B0
#define LAST_VIDEO_PORT	0x3DF

list *ports;				/* what was typed before: ports, ... */
list *portValues;			/* ... ports with values, ... */
list *oldBlocks;				/* ... addresses of blocks ... */
list *blockFiles;			/* ... and files */
char screenGiven = 0;			/* giveScreenFor() has done it */

static void near pascal giveScreenFor(register int port)
{
	screenGiven = 0;
	if (!linkOpen && port >= FIRST_VIDEO_PORT && port <= LAST_VIDEO_PORT) {
		giveScreen();
		screenGiven++;
	}
}

static void near returnScreen(void)
{
	if (screenGiven)
		takeScreenBack();
}

/* the address and the length of a block, out of *TEXT; 0 after a message. An offset alone is one of the program's DS: the
   segment that the callers have put in AT is lost */
static int far pascal blockIn(char **text, register address *at, register long *count)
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

static int far pascal askBlock(int title, address *at, long *count)
{
	char *s;
	register int answered = 0;
	register char *text;

	if ((text = askText(&headings[title], &oldBlocks)) != 0) {
		s = text;
		answered = blockIn(&s, at, count);
		dispose(text);
	}
	return answered;
}

static void near pascal fill(register address *to, unsigned long count, char c)
{
	address at;

	at = *to;
	while (count > PIECE) {
		NEXT_PIECE(at)
		target->fillMemory(at, c, PIECE);
		at.offset += PIECE;
		count -= PIECE;
	}
	target->fillMemory(at, c, count);
}

int far clearBlock(register window *w)
{
	address at;
	long count;
	register cpuData *d = CPU(w);

	at.segment = d->data.at.segment;
	if (askBlock(ASK_CLEAR, &at, &count)) {
		fill(&at, count, 0);
		d->data.segment = -1;
		programChanged();
		return 1;
	}
	return 0;
}

int far fillMemoryBlock(window *w)
{
	int done;
	address at;
	address value;
	long count;
	char *s;
	register char *text;
	register cpuData *d = CPU(w);

	done = 0;
	if ((text = askText(&headings[ASK_FILL], &oldBlocks)) != 0) {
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
	int done;
	address from, to;
	unsigned long count;
	char *s;
	register char *text;
	register cpuData *d = CPU(w);

	done = 0;
	if ((text = askText(&headings[ASK_MOVE], &oldBlocks)) != 0) {
		s = text;
		from.segment = to.segment = d->data.at.segment;
		if (parseTypedAddressOrValue(&s, &from, AN_ADDRESS, 0) && blockIn(&s, &to, (long *)&count)) {
			while (count > PIECE) {
				NEXT_PIECE(from)
				NEXT_PIECE(to)
				target->moveMemory(to, from, PIECE);
				from.offset += PIECE;
				to.offset += PIECE;
				count -= PIECE;
			}
			target->moveMemory(to, from, count);
			d->data.segment = -1;
			programChanged();
			done = 1;
		}
	}
	dispose(text);
	return done;
}

/* bugs (read, not run), here and in storeToFile(): it does not look whether the file could be opened, and leaves it open when
   no block is given */
int far loadBlock(window *w)
{
	int done;
	address at;
	long count;
	char *name;
	register cpuData *d = CPU(w);
	register int file;

	done = 0;
	if ((name = chooseFileName(&headings[ASK_READ_FILE], anyFile, FILE_EXISTS, &blockFiles)) != 0) {
		file = open(name, O_RDONLY | O_BINARY);
		at.segment = d->data.at.segment;
		if (askBlock(ASK_LOAD, &at, &count)) {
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
	register char *name;
	register int file;

	done = 0;
	if ((name = chooseFileName(&headings[ASK_WRITE_FILE], noText, FILE_NEW, &blockFiles)) != 0) {
		file = open(name, O_CREAT | O_TRUNC | O_RDWR | O_BINARY, S_IREAD | S_IWRITE);
		at.segment = d->data.at.segment;
		if (askBlock(ASK_STORE, &at, &count)) {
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

static int near pascal askPort(register int *port)
{
	address at;

	if (askAddress(&at, 0, &headings[ASK_PORT], &ports)) {
		giveScreenFor(*port = at.offset);
		return 1;
	}
	return 0;
}

static int near pascal askPortValue(register int *port, int *value)
{
	int answered;
	register char *text;

	answered = 0;
	if ((text = askText(&headings[ASK_PORT_VALUE], &portValues)) != 0) {
		if (twoNumbers(text, port, value) == 2) {
			giveScreenFor(*port);
			answered = 1;
		}
		dispose(text);
	}
	return answered;
}

static void near pascal showPort(register int port, int value, char isWord)
{
	message m;
	char text[82];
	register char *s;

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
