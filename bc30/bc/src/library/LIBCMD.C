/* in 3.0: 68 at 021D */
/* cc in 3.0: BC20 */
/* opts in 3.0: -mm -2 -p -Y- -O -Z -d- -y */
/* LIBCMD.C: the command line and the main function of the librarian: TLIB's CMDLINE.C. BUILD.C (bc20/bc/src/make) makes the command line in a handle:
   the name of the library and +file for each file. What TLIB has for a command file and for the console is gone, or is left without a use. */
#include "LIBRARY.H"

/* nextc()'s source of characters */
#define FROM_TAIL0	0	/* not started */
#define FROM_TAIL	1	/* the command line */
#define FROM_FILE0	2	/* TLIB reads a file then; nothing sets these two here */
#define FROM_FILE	3
int mode = FROM_TAIL0;
int cont = 0;			/* the line ended in '&' */

extern char CHAR_TYPES[];	/* of ctype.h, without the one for EOF */
#define IS_SPACE	1
#define IS_DIGIT	2

extern char extendedDictionary;	/* Options|Librarian */
extern int COMPILER_USE;	/* IDEMAIN.H: what runs at the moment */
#define LIBRARIAN_RUNS	2

/* the names of these three are chosen for their order in _BSS, which BCC 2.0 makes from the names */
char heldch;			/* a character pushed back for nextc() to return again */
farText libname;		/* the library, with .LIB added */
char far *cmdText;		/* the command line: its length in a word, then the text */

void startLibrarian(void)
{
	in_file = 0;
	commandlist = NULL;
	listname = NULL;
	mode = FROM_TAIL0;
	cont = 0;
	heldch = 0;
	echoon = 0;
	edict = extendedDictionary;
	publics_table = NULL;
	startBuffers();
	resetLibrary();
	resetTable();
}

/* The next character of the command line: '\n' at its end, and the first character again after heldch is set. */
char nextc(void)
{
	static int argn;
	static char far *cmdbuf;	/* of TLIB, no use here */
	static char far *cursor;	/* this, too */
	static char far *argp;
	char c;

	if (heldch) {
		if (mode == FROM_FILE0) {
			argp--;
			*argp = heldch;
			argn++;
			heldch = 0;
		} else {
			c = heldch;
			heldch = 0;
			return c;
		}
	}
	switch (mode) {
	case FROM_TAIL0:
		((unsigned *)&argp)[0] = ((unsigned *)&cmdText)[0];	/* match: in two parts, as in TLIB */
		((unsigned *)&argp)[1] = ((unsigned *)&cmdText)[1];
		argn = *(int far *)argp;
		argp += 2;
		mode = FROM_TAIL;
	case FROM_TAIL:
		if (--argn >= 0) {
			if ((c = *argp++) == 0)
				c = ' ';
			else
				(void)0;	/* match: a statement without code. Without one the compiler leaves out a jump to a jump */
			break;
		}
		c = '\n';
		break;
	}
	return c;
}

/* A /switch, after the '/': /C case-sensitive, /0 strip debugging records, /E extended dictionary, /P<n> page size
   (a power of two from 16 to 32768). Anything else is ignored without a message. */
void option(void)
{
	unsigned n;
	byte c, uc;

	uc = ((c = nextc()) & 0x80) ? c : RTL_TOUPPER(c);
	if (uc == 'C')
		casesens = 1;
	else if (uc == '0')
		zeroflag = 1;
	else if (uc == 'E')
		edict = 1;
	else if (uc == 'P') {
		for (n = 0; CHAR_TYPES[c = nextc()] & IS_DIGIT; n = n * 10 + (c - '0'))
			;
		heldch = c;
		if (n >= 16 && n <= 0x8000) {
			unsigned shift = 3;
			unsigned v = n >> 3;

			do {
				shift++;
				v >>= 1;
			} while (!(v & 1));
			if (v == 1) {
				pageset = 1;
				pagesize = n;
				pageshift = shift;
			}
		}
	}
}

/* The next name (a path, a module): up to 64 characters that are not blanks or one of ()*+,-/;<=?[]{|}, in capitals. NULL when there is none. */
farText getname(void)
{
	static char namebuf[68];
	unsigned n;
	farText p;
	byte c;

	n = 0;
	p = namebuf;
	while (!((c = nextc()) & 0x80) && (c == ' ' || c == '\t'))
		;
	while (c > ' ' && FINDCHARACTER("()*+,-/;<=?[]{|}", c) == NULL && n++ < 64) {
		*p++ = (0x80 & c) ? c : RTL_TOUPPER(c);
		c = nextc();
	}
	heldch = c;
	*p = 0;
	if (n == 64)
		libraryMessage(ERROR, LM_PATH_TOO_LONG, (farText)namebuf);
	else if (n == 0)
		return NULL;
	upperCaseFar(namebuf);
	return namebuf;
}

/* The next significant character: skips blanks and line ends (while a line ends in '&'), and acts on /switches on the way.
   An '@' is skipped, too: TLIB reads a file there. */
char nextsig(void)
{
	byte c;

	cont = 0;
	while (!((c = nextc()) & 0x80) && (CHAR_TYPES[c] & IS_SPACE || c == '/' || c == '@' || c == '&')) {
		if (c == '&')
			cont = 1;
		else if (c == '\n') {
			if (cont == 1)
				continue;
			if (mode == FROM_FILE)
				mode = FROM_TAIL;
			else {
				(void)0;	/* match: as above */
				break;
			}
		} else if (c == '/')
			option();
	}
	return c;
}

/* Reads a module name and adds it to the list at *HEAD with OPS, or merges OPS into the entry already there for that module.
   Returns 0 when there is no name. */
byte addcmd(struct cmd far *far *head, int ops)
{
	farText name, path;
	struct cmd far *node, far *it;
	farText modname;

	heldch = nextsig();
	if ((name = getname()) == NULL)
		return 0;
	addext(name, ".OBJ");
	if (STRING_LENGTH(name) > 63)
		libraryMessage(WARNING, LM_PATH_TOO_LONG, name);
	else {
		path = getMemory(STRING_LENGTH(name) + 1, AS_IT_IS);
		STRING_COPY(path, name);
		if ((name = RTL_STRRCHR(path, '\\')) == NULL && (name = RTL_STRRCHR(path, ':')) == NULL)
			name = path;
		else
			name++;
		modname = basename(name, "");
		if ((it = *head) != NULL)
			for (;;) {
				if (STRING_COMPARE(it->modname, modname) == 0) {
					ops = it->ops |= ops;
					goto check;
				}
				if (it->next == NULL)
					break;
				it = it->next;
			}
		if ((node = getMemory(sizeof(struct cmd), ZEROED)) == NULL)
			libraryMessage(DOS_ERROR, LM_NO_MEMORY);
		node->path = path;
		node->modname = modname;
		node->ops = ops;
		if (it != NULL)
			it->next = node;
		else
			*head = node;
check:
		if ((ops & (OP_ADD | OP_EXTRACT)) == (OP_ADD | OP_EXTRACT))
			libraryMessage(ERROR, LM_ADD_AND_EXTRACT);
	}
	return 1;
}

/* Moves to the next part of the command line: 0 at the end of the line; with COMMA, the part must start with a comma. */
byte nextsep(byte comma)
{
	char c;

	if ((c = nextsig()) == '\n')
		return 0;
	if (!comma)
		heldch = c;
	else {
		if (c != ',')
			libraryMessage(ERROR, LM_UNEXPECTED_CHAR, c);
		heldch = nextsig();
	}
	return 1;
}

/* Reads the library commands: each is one or more of -, + and * before a module name. */
void parsecmds(struct cmd far *far *head)
{
	char c;
	unsigned ops;

	for (;;) {
		ops = 0;
		for (;;) {
			if ((c = nextsig()) == '-')
				ops |= OP_REMOVE;
			else if (c == '+')
				ops |= OP_ADD;
			else if (c == '*')
				ops |= OP_EXTRACT;
			else
				break;
		}
		heldch = c;
		if (ops == 0)
			break;
		if (!addcmd(head, ops))
			break;
	}
}

/* The whole command line: the library name, the commands, and the listing file's name. */
void getargs(void)
{
	farText name;

	heldch = nextsig();
	if ((name = getname()) == NULL)
		return;
	libname = getMemory(STRING_LENGTH(name) + 5, AS_IT_IS);
	STRING_COPY(libname, name);
	addext(libname, ".LIB");
	if (!nextsep(0))
		return;
	parsecmds(&commandlist);
	if (!nextsep(1))
		return;
	if ((name = getname()) != NULL) {
		listname = getMemory(STRING_LENGTH(name) + 5, AS_IT_IS);
		STRING_COPY(listname, name);
		addext(listname, ".LST");
	}
	if (!nextsep(1))
		return;			/* TLIB ends a line on the screen if not */
}

/* Makes or changes a library. COMMANDS is the handle of the command line. Opens the library (or notes that it is new), has process() (OMF.C)
   write the new one as TLIBTEMP.000 in the current directory, then keeps the old one as .BAK and gives the new one its name. 1: it failed.
   bugs (read, not run): without a name in the command line libname keeps its value of the last run; outfile keeps its number, and after an
   error before the new file is made, a file that has no name yet (tmpname is not set) is closed and deleted. */
int runLibrarian(unsigned commands)
{
	int fd;
	struct cmd far *p;
	farText bakname;
	farText tmpname;
	char name[10];
	char ext[6];
	char drive[16];
	char dir[66];
	int ops;

	startLibrarian();
	startMemory();
	COMPILER_USE = LIBRARIAN_RUNS;
	if (SET_JUMP(failed)) {
		if (outfile != NO_FILE) {
			closeBuffered(outfile);
			DELETE_FILE(tmpname);
		}
stop:
		closeAllBuffered();
		endMemory();
		COMPILER_USE = 0;
		return 1;
	}
	cmdText = fixHandle(commands);
	getargs();
	if (makeListing) listname = basename(libname, ".LST");
	unfixHandle(commands);
	if ((fd = openBuffered(libname, 0)) != NO_FILE) {
		new_library = 0;
		closeBuffered(fd);
	} else
		new_library = 1;
	publics_table = newtable(casesens);
	ops = 0;
	if (!new_library) {
		if ((in_file = openBuffered(libname, 0)) == NO_FILE)
			libraryMessage(DOS_ERROR, LM_NOT_OPENED, libname);
		for (p = commandlist; p != NULL; p = p->next)
			ops |= p->ops;
	}
	if (new_library || (ops & (OP_REMOVE | OP_ADD))) {
		FNSPLIT(libname, drive, dir, name, ext);
		tmpname = "TLIBTEMP.000";
		if ((outfile = openBuffered(tmpname, 3)) == NO_FILE)
			libraryMessage(DOS_ERROR, LM_NO_OUTPUT, tmpname);
	}
	process();
	if (in_file)
		closeBuffered(in_file);
	if (SET_JUMP(failed))
		goto stop;
	if (outfile) {
		closeBuffered(outfile);
		DELETE_FILE(bakname = basename(libname, ".BAK"));
		if (in_file && RTL_RENAME(libname, bakname)) {
			libraryMessage(WARNING, LM_RESULTS_ARE_IN, tmpname);
			libraryMessage(DOS_ERROR, LM_NOT_RENAMED, libname, bakname);
		}
		if (renameFile(sameText(libname), tmpname))
			libraryMessage(DOS_ERROR, LM_NOT_RENAMED, tmpname, libname);
	}
	endMemory();
	COMPILER_USE = 0;
	return 0;
}
