/* in 3.0: 69 at 0000 */
/* cc in 3.0: BC20 */
/* opts in 3.0: -mm -2 -p -Y- -O -Z -d- -y */
/* OMF.C: reads object modules and libraries, and writes the new library. This is the file OMF.C of TLIB 3.0 (bc20/tlib/src), changed for the IDE:
   far pointers, the files of BUFFERS.C, messages by number, and the memory of the librarian's own functions.

   process() does the work: it copies the old library's modules (copymod), as the commands say, adds the new object files (addmod), and finishes the
   library with its dictionary (dictsize, writedict, dictadd) and the extended dictionary for TLINK /e (writeext and the put... functions), then
   writes the listing (listing). Every record of every module passes through readrec(); omfrec() notes what each means for the dictionaries */
#include "LIBRARY.H"

/* OMF record types, and the kind number TLIB keeps for each: (type - 0x6E) / 2, so 0x80
 * THEADR is 9 and 0xB0 COMDEF is 0x21; a library's own records (F0h and up) keep their
 * type. */
#define KIND(type)	(((type) - 0x6E) >> 1)
#define THEADR	0x80
#define LHEADR	0x82
#define COMENT	0x88
#define MODEND	0x8A
#define EXTDEF	0x8C
#define PUBDEF	0x90
#define LINNUM	0x94
#define LNAMES	0x96
#define SEGDEF	0x98
#define GRPDEF	0x9A
#define FIXUPP	0x9C
#define LEDATA	0xA0
#define LIDATA	0xA2
#define COMDEF	0xB0
#define CC_LIBRARY_MIN	0x9E	/* classes of COMENT that are not for the debugger: the default library and others */
#define CC_LIBRARY_MAX	0xA1
#define LIBHDR	0xF0	/* a library's header record */
#define LIBEND	0xF1	/* the record that pads a library's last page */

#define DICT_NAME_MAX	61	/* longer names are cut, in the dictionary */
#define NAME_MAX	61	/* and in the records read: 63 in TLIB.EXE */
#define DICT_BLOCK	512	/* bytes in a block of the dictionary: a byte for each bucket, one for
				 * the free space, then the names */
#define NBUCKETS	37
#define BLOCK_FULL	0xFF	/* in place of the free space */

/* The extended dictionary: its first word, and the numbers that seedlnames() gives to the names
 * every module uses. The last two stand for names made of the module's own. */
#define EXTDICT_MAGIC	0x2BAD
#define LN__TEXT	1
#define LN__DATA	2
#define LN__BSS		3
#define LN_CODE		5
#define LN_DATA		6
#define LN_BSS		7
#define LN_MOD_DATA	0xFFE1	/* <module>_DATA */
#define LN_MOD_TEXT	0xFFE0	/* <module>_TEXT */

/* the attribute byte of a SEGDEF */
#define SEG_ALIGN	0xE0
#define BYTE_PUBLIC	0x28
#define WORD_PUBLIC	0x48

/* A library's header record: written first with a page size, rewritten at the end with
 * the dictionary's place and size. */
struct libhdr {
	byte type;		/* LIBHDR */
	word len;		/* the page size less 3 */
	long dictoff;
	word dictsize;		/* in 512-byte blocks */
};

/* The names here are ours, and 2.0's compiler places the variables by a hash of the name, so some had to be chosen to fit */
static byte far *record_start;		/* the current record: type, length, contents */
static int abortBuf[10];		/* writeext() returns here when the extended dictionary is abandoned */
static struct grp far *grouplistend;	/* where the current module's lists end */
static struct mod far *module_chain;	/* the new library's modules, last first */
static int nameIdx;			/* LNAMES of the current module so far */
static word numBlks;			/* the dictionary's size in 512-byte blocks */
static char lidata;			/* the module's last data record was LIDATA */
static word recBytes;			/* the current record's length, header included */
static byte nullPage[16];		/* zeros, for padding pages */
static byte far *readPos;		/* the next byte of it to read */
static struct extref far *ref_tail;
static byte far *recLast;		/* the current record's checksum byte */
static char nameBuf[129];			/* demangle()'s result */
static int rec_type;			/* its KIND(), or its type for library records */
static unsigned long libSize;		/* bytes written to the new library */
static word recdatalen;		/* the current record's length field */
static farText dictStart;		/* the dictionary being built */
static char curModName[64];		/* the current module's name */
static struct pub far *public_tail;
static struct seg far *segmenttail;
static char read_string[DICT_NAME_MAX + 1];	/* omfstring()'s result */
static unsigned long src_pos;		/* bytes read from the input library or object file */
static int lname_map[64];		/* the current module's LNAMES, as lnameidx() numbers */

static word bufsize = 0x408;			/* record_start's size: grown for longer records */
static word grownTo = 0;			/* bufsize, after it has grown; nothing reads it */
static farText lebuf = NULL;			/* the module's last LEDATA or LIDATA record */
static word lebufsize = 0;
static farText zeros = nullPage;
static struct libhdr hdr = { LIBHDR };
static struct ext far *exthead = NULL;		/* every module's extended-dictionary data, in order */
static struct ext far *curext = NULL;		/* the current module's */
static int nmods = 0;
static int ngrps = 0;				/* never counted */
static int nexts = 0;				/* never counted */
static int nsegs = 0;
static int npubs = 0;
static struct name far *lnhead = NULL;		/* every LNAME of the library, once each */
static struct name far *lntail = NULL;
static int nlnames = 0;
static word lnsize = 0;
static struct name far *xnhead = NULL;		/* every external name, once each */
static struct name far *xntail = NULL;
static int nxnames = 0;
static word dataGrownTo = 0;			/* lebuf's size, after it has grown; nothing reads it */

/* Sets all of this file's variables as they are when the program starts, because the IDE makes more than one library */
void resetLibrary(void)
{
	int i;

	bufsize = 0x408;
	grownTo = 0;
	record_start = NULL;
	recLast = NULL;
	lebuf = NULL;
	lebufsize = 0;
	rec_type = 0;
	recBytes = 0;
	readPos = NULL;
	grouplistend = NULL;
	ref_tail = NULL;
	segmenttail = NULL;
	public_tail = NULL;
	exthead = NULL;
	curext = NULL;
	nmods = 0;
	nexts = 0;
	ngrps = 0;
	nsegs = 0;
	npubs = 0;
	lnhead = NULL;
	lntail = NULL;
	nlnames = 0;
	lnsize = 0;
	nameIdx = 0;
	xnhead = NULL;
	xntail = NULL;
	nxnames = 0;
	lidata = 0;
	for (i = 0; i < sizeof nameBuf; i++)
		nameBuf[i] = 0;
	for (i = 0; i < sizeof read_string; i++)
		read_string[i] = 0;
	for (i = 0; i < 64; i++)
		lname_map[i] = 0;
	recdatalen = 0;
}

/* A C++ name as the programmer wrote it, or NAME */
farText demangle(farText name)
{
	UNMANGLE(name, nameBuf, 0x80, NULL, NULL, 1);
	return nameBuf;
}

/* Leaves the extended dictionary half made: back to writeext().
   bug: many of the callers work before writeext() has called SET_JUMP() */
void giveup(void)
{
	LONG_JUMP(abortBuf, 1);
}

/* Gives up the extended dictionary for this library, saying why. */
void noextdict(char far *why)
{
	edict = 0;
	libraryMessage(WARNING, LM_NO_EXTENDED, why);
}

/* Frees a list of names and empties it. */
void freelist(struct name far * far *head)
{
	struct name far *p;
	struct name far *next;

	p = *head;
	if (p != NULL) {
		do {
			next = p->next;
			freeMemory(p);
			p = next;
		} while (p != NULL);
		*head = NULL;
	}
}

/* Appends a copy of S to the list of names *HEAD .. *TAIL. */
struct name far *addname(struct name far * far *head, struct name far * far *tail, char far *s)
{
	struct name far *p;

	if ((p = getMemory(STRING_LENGTH(s) + 11, ZEROED)) == NULL) {
		libraryMessage(WARNING, LM_NO_MEMORY_FOR_NAME);
		giveup();
	}
	STRING_COPY(p->text, s);
	p->next = NULL;
	if (*tail == NULL)
		*head = p;
	else
		(*tail)->next = p;
	*tail = p;
	return p;
}

/* Reads an OMF index (one byte, or two when the first has bit 7 set). */
word getindex(void)
{
	word i;

	if ((i = *readPos++) & 0x80)
		return ((0x7F & i) << 8) + *readPos++;
	return i;
}

/* Reads a length-prefixed OMF string; returns it NUL-terminated in read_string (cut to 61
 * characters). */
char far *omfstring(void)
{
	word n;
	word m;

	n = *readPos;
	readPos++;
	RTL_MEMCPY(read_string, readPos, m = n < NAME_MAX ? n : NAME_MAX);
	read_string[m] = 0;
	readPos += n;
	return read_string;
}

/* Writes the current record to FILE, when it is not NO_FILE. A short write is an error: "device
 * full" when DOS gave no error. */
void putrec(int file)
{
	if (file != NO_FILE) {
		RTL_ERRNO = 0;
		if (writeBuffered(file, record_start, recBytes) < recBytes)
			if (RTL_ERRNO)
				libraryMessage(DOS_ERROR, LM_COULD_NOT_WRITE);
			else
				libraryMessage(ERROR, LM_DEVICE_FULL);
	}
}

/* Pads the new library with zeros to the next page boundary. */
void padpage(void)
{
	word k;
	word n;

	n = libSize & (pagesize - 1);
	if (n != 0) {
		n = pagesize - n;
		while (n != 0) {
			k = n > 16 ? 16 : n;
			writeBuffered(outfile, zeros, k);
			libSize += k;
			n -= k;
		}
	}
}

/* Reads the next record of FP into record_start, growing it when needed, and sets rec_type,
 * recBytes and recLast. Under /0 (zeroflag) it skips line numbers and debugging
 * comments; under /E it notes that there were some (edict 2), for a warning at the end. */
void readrec(int fp, struct cmd far *c)
{
	register word type;

again:
	readPos = record_start;
	rec_type = ((*readPos = type = readByte(fp)) - 0x6E) >> 1;
	readPos++;
	if (rec_type >= KIND(0xB8))
		if ((type & 0xFE) == 0xF0)
			rec_type = type;
		else {
			STRING_COPY(curModName, c->path);
			libraryMessage(ERROR, LM_BAD_RECORD_TYPE, type, (farText)curModName);
		}
	recBytes = (*(word far *)readPos = recdatalen = readWord(fp)) + 3;
	readPos += 2;
	if (recBytes > bufsize) {
		bufsize = recBytes;
		if ((record_start = growMemory(record_start, bufsize)) == NULL)
		{
			STRING_COPY(curModName, c->path);
			libraryMessage(ERROR, LM_RECORD_TOO_LONG, recBytes, (farText)curModName);
		}
		grownTo = bufsize;
		readPos = record_start + 3;
	}
	readBuffered(fp, readPos, recdatalen);
	src_pos += recBytes;
	if (rec_type == KIND(LINNUM) || rec_type == KIND(COMENT) && (record_start[4] < CC_LIBRARY_MIN || record_start[4] > CC_LIBRARY_MAX)) {
		if (zeroflag)
			goto again;
		if (edict && (rec_type == KIND(LINNUM) || rec_type == KIND(COMENT) && (record_start[4] > 0xE0 || record_start[4] <= 0xF8)))
			edict = 2;
	}
	recLast = record_start + recBytes - 1;
}

/* Moves to the next module of FP, whose modules start on PAGE boundaries, and reads its
 * THEADR or LHEADR, setting curModName. Returns 0 at the library's end record. */
byte nextmod(int fp, word page, struct cmd far *c)
{
	register word skip;
	char far *p;

	if ((skip = (page - src_pos) & (page - 1)) != 0) {
		readBuffered(fp, record_start, skip);
		src_pos += skip;
	}
	readrec(fp, c);
	if (rec_type == KIND(LHEADR) || rec_type == KIND(THEADR)) {
		RTL_STRNCPY(curModName, omfstring(), 63);
		if ((p = RTL_STRRCHR(curModName, '.')) != NULL)
			*p = 0;
		upperCaseFar(curModName);
	} else if ((rec_type & 0xFE) == 0xF0)
		return 0;
	else {
		STRING_COPY(curModName, c->path);
		libraryMessage(ERROR, LM_NO_HEADER, (farText)curModName);
	}
	return 1;
}

/* Starts a module of the new library: enters its name with a '!' appended in the symbol
 * table, and notes the page it starts on. */
void newmod(void)
{
	struct mod far *m;

	if ((m = getMemory(sizeof(struct mod), ZEROED)) == NULL)
		libraryMessage(ERROR, LM_NO_MEMORY);
	m->next = module_chain;
	module_chain = m;
	m->page = libSize >> pageshift;
	STRING_APPEND(curModName, "!");
	lookup(1, publics_table, curModName, hash(curModName), &m->sym);
	curModName[STRING_LENGTH(curModName) - 1] = 0;
	*(struct mod far * far *)m->sym = m;
}

/* A PUBDEF record: enters each public in the symbol table, which must not already have it,
 * and for the extended dictionary notes its group, segment and offset. */
void pubdef(void)
{
	char far *name;
	char far *data;
	word offset;
	int type;
	word frame;
	struct pub far *p;
	unsigned grp;
	unsigned seg;

	grp = getindex();
	seg = getindex();
	frame = (grp | seg) == 0 ? *((word far *)readPos)++ : 0;
	while (readPos - record_start + 2 < recBytes) {
		name = omfstring();
		if (!lookup(1, publics_table, name, hash(name), &data))
			libraryMessage(ERROR, LM_CLASH, demangle(name), (farText)curModName, STRING_LENGTH((*(struct mod far * far *)data)->sym + 6) - 1);
			/* bug: the message gets the length of the other module's name, but not the name */
		*(struct mod far * far *)data = module_chain;
		offset = *(word far *)readPos;
		readPos += 2;
		type = getindex();
		if (edict) {
			p = getMemory(sizeof(struct pub), ZEROED);
			if (curext->pubs == NULL)
				curext->pubs = p;
			else
				public_tail->next = p;
			public_tail = p;
			p->sym = data;
			p->grp = grp;
			p->seg = seg;
			p->frame = frame;
			p->offset = offset;
			curext->npubs++;
			npubs++;
		}
	}
}

/* For the extended dictionary: LN_MOD_DATA for a segment named
 * <module>_DATA, LN_MOD_TEXT for <module>_TEXT, else 0 (lnameidx() gives those names no LNAME of their own). */
int groupseg(char far *s)
{
	unsigned n;

	if ((n = STRING_LENGTH(s)) > 5 && STRING_LENGTH(curModName) == n - 5)
		if (STRING_COMPARE("_DATA", s + n - 5) == 0) {
			if (COMPARELETTERS(s, curModName, n - 5) == 0)
				return LN_MOD_DATA;
		} else if (STRING_COMPARE("_TEXT", s + n - 5) == 0 && COMPARELETTERS(s, curModName, n - 5) == 0)
			return LN_MOD_TEXT;
	return 0;
}

/* A SEGDEF record: adds the segment's length to the module's size, and notes the segment for
 * the extended dictionary. */
void segdef(void)
{
	byte attr;
	byte align;
	byte big;
	long len;
	byte nameidx;
	byte classidx;
	struct seg far *p;
	word frame;

	attr = *readPos;
	readPos++;
	align = attr >> 5;
	big = attr & 2;
	if (align == 0) {
		frame = *(word far *)readPos;
		readPos += 2;
		*readPos++;
	}
	len = *(word far *)readPos;
	readPos += 2;
	if (big)
		len = 0x10000L;
	nameidx = *readPos;
	readPos++;
	classidx = *readPos;
	readPos++;
	*readPos++;
	module_chain->size += len;
	if (edict) {
		p = getMemory(sizeof(struct seg), ZEROED);
		if (curext->segs == NULL)
			curext->segs = p;
		else
			segmenttail->next = p;
		segmenttail = p;
		p->len = len;
		p->attr = attr;
		p->name = lname_map[nameidx - 1];
		p->class = lname_map[classidx - 1];
		p->frame = frame;
		curext->nsegs++;
	}
	nsegs++;
}

/* A GRPDEF record, for the extended dictionary: the group's name and segments. */
void grpdef(void)
{
	struct grp far *g;
	struct gitem far *it;
	int n;

	n = 0;
	g = getMemory(sizeof(struct grp), ZEROED);
	if (curext->grps == NULL)
		curext->grps = g;
	else
		grouplistend->next = g;
	grouplistend = g;
	g->next = NULL;
	readPos = record_start + 3;
	g->name = lname_map[getindex() - 1];
	while (readPos < recLast) {
		if (*readPos++ != 0xFF) {
			libraryMessage(WARNING, LM_BAD_GROUP);
			giveup();
		}
		it = getMemory(sizeof(struct gitem), ZEROED);
		if (g->last == NULL)
			g->first = it;
		else
			g->last->next = it;
		g->last = it;
		it->seg = getindex();
		n++;
	}
	g->count = n;
	curext->ngrps++;
}

/* The number of an LNAME in the library's list of them, adding it when new. */
int lnameidx(farText s)
{
	struct name far *p;
	int i;

	if ((i = groupseg(s)) != 0)
		return i;
	for (p = lnhead; p != NULL; p = p->next) {
		if (STRING_COMPARE(s, p->text) == 0)
			return i;
		i++;
	}
	addname(&lnhead, &lntail, s);
	nlnames++;
	lnsize += STRING_LENGTH(s) + 3;
	return i;
}

/* An LNAMES record: numbers the module's names. */
void lnames(void)
{
	while (readPos < record_start + recBytes - 1)
		lname_map[nameIdx++] = lnameidx(omfstring());
}

/* An EXTDEF record, for the extended dictionary: notes each external, sharing one name
 * entry among all the modules that use it. */
void extdef(void)
{
	struct name far *p;
	struct name far *found;
	struct extref far *e;
	char far *name;

	while (readPos < record_start + recBytes - 1) {
		name = omfstring();
		if (name != NULL && STRING_LENGTH(name) != 0) {
			found = NULL;
			for (p = xnhead; p != NULL; p = p->next)
				if (STRING_COMPARE(p->text, name) == 0) {
					found = p;
					break;
				}
			if (found == NULL) {
				addname(&xnhead, &xntail, name);
				found = xntail;
				nxnames++;
				readPos += (*readPos & 0x80) ? 2 : 1;
			}
			e = getMemory(sizeof(struct extref), ZEROED);
			if (curext->exts == NULL)
				curext->exts = e;
			else
				ref_tail->next = e;
			ref_tail = e;
			e->name = found;
			curext->nexts++;
		}
	}
}

/* Walks one iterated-data block of an LIDATA record at *PP, setting *SIZE to the bytes it
 * expands to. Returns 0 at the end of the record. */
int iterdata(char far * far *pp, char far *end, unsigned far *size)
{
	unsigned sub;
	register unsigned blocks;
	register unsigned rep;

	rep = *(*(word far * far *)pp)++;
	blocks = *(*(word far * far *)pp)++;
	if (blocks == 0) {
		*pp += **(byte far * far *)pp + 1;
		if (*pp < end)
			return 0;
		*size = rep;
		return 1;
	}
	while (blocks > 0) {
		if (iterdata(pp, end, &sub)) {
			*size = sub * rep;
			return 1;
		}
		blocks--;
	}
	return 0;
}

/* The bytes the last LIDATA record expands to, LEN being its length. */
unsigned lidatasize(unsigned len)
{
	char far *p;
	char far *end;
	unsigned total;

	total = 0;
	p = lebuf;
	end = p + len;
	while (iterdata(&p, end, &total))
		;
	return total;
}

/* Notes what the current record means for the extended dictionary (and, for PUBDEF and
 * SEGDEF, for the dictionary and the listing). */
void omfrec(int kind)
{
	unsigned b;

	switch (kind) {
	case KIND(COMENT):
		if (!edict)
			break;
		break;
	case KIND(LNAMES):
		if (!edict)
			break;
		lnames();
		break;
	case KIND(EXTDEF):
		if (edict)
			extdef();
		break;
	case KIND(PUBDEF):
		pubdef();
		break;
	case KIND(SEGDEF):
		segdef();
		break;
	case KIND(GRPDEF):
		if (!edict)
			break;
		if (edict)
			grpdef();
		break;
	case KIND(LINNUM):
		if (!edict)
			break;
		break;
	case KIND(FIXUPP):
		if (!edict)
			break;
		while (readPos < recLast) {
			b = *readPos;
			readPos++;
			if (!(b & 0x80)) {
				b >>= 2;
				if (!(b & 0x10))
					b &= 3;
				b &= 7;
				if (b < 3)
					getindex();
				else if (b == 3)
					readPos += 2;
			} else {
				b = (b << 8) + *readPos;
				readPos++;
				if ((b & 0x1800) == 0x800)
					curext->nfix += lidata == 1 ? lidatasize(b & 0x3FF) : 1;
				b = *readPos;
				readPos++;
				if (!(b & 0x80))
					if (b < 0x30)
						getindex();
					else if (b < 0x40)
						readPos += 2;
				b = ~b;
				if (b & 8)
					if (b & 3)
						getindex();
					else
						readPos += 2;
				if (b & 4)
					readPos += 2;
			}
		}
		break;
	case KIND(LIDATA):
		if (!edict)
			break;
		lidata = 1;
		goto copy;
	case KIND(LEDATA):
		if (!edict)
			break;
		lidata = 0;
	copy:
		if (lebufsize) {
			if (lebufsize < recBytes)
				if ((lebuf = growMemory(lebuf, recBytes)) == NULL)
					libraryMessage(ERROR, LM_CANNOT_GROW);
				else
					dataGrownTo = recBytes;		/* bug: not lebufsize, so the next long record grows it again */
		} else if ((lebuf = getMemory(lebufsize = bufsize, THE_MOST)) == NULL)
			libraryMessage(ERROR, LM_NO_BUFFER);
		RTL_MEMCPY(lebuf, record_start, recBytes);
		break;
	case KIND(COMDEF):
		if (edict)
			noextdict("library contains COMDEF records");
		break;
	case KIND(MODEND): {
		char t;

		if (!edict)
			break;
		t = (record_start[3] & 0xC0) >> 6;
		curext->ismain = t == 2 || t == 3;
		break;
	}
	case KIND(THEADR): {
		struct ext far *x;

		if (!edict)
			break;
		if ((x = getMemory(sizeof(struct ext), ZEROED)) == NULL)
			libraryMessage(ERROR, LM_NO_MODULE_DATA);
		omfstring();
		exthead != NULL ? (curext->next = x) : (exthead = x);	/* match: a ?: gives the original's stores */
		curext = x;
		x->next = NULL;
		x->mod = module_chain->sym;
		nmods++;
		nameIdx = 0;
		break;
	}
	}
}

/* Copies the current module of the input library: to its own .OBJ file with OP_EXTRACT,
 * and to the new library unless OP_REMOVE. C is the module's command, or NULL for a module
 * no command names. */
void copymod(struct cmd far *c)
{
	int out;
	word ops;
	int skip;

	out = 0;		/* bug: not NO_FILE, which putrec() looks for: it takes 0 for a file, too */
	ops = 0;
	if (c != NULL) {
		if ((ops = c->ops) & OP_EXTRACT)
			if ((out = openBuffered(c->path, 2)) == NO_FILE) {
				libraryMessage(WARNING, LM_NOT_CREATED, c->path);
				c->ops = ops = 0;
			}
		c->ops &= ~(OP_REMOVE | OP_EXTRACT);
	}
	if ((skip = ops & OP_REMOVE) == 0)
		newmod();
	for (;;) {
		putrec(out);
		if (!skip && outfile != 0) {
			putrec(outfile);
			libSize += recBytes;
			if (rec_type == KIND(MODEND))
				padpage();
		}
		if (!skip)
			omfrec(rec_type);
		if (rec_type == KIND(MODEND))
			break;
		readrec(in_file, c);
	}
	if (out != 0)
		closeBuffered(out);
}

/* Adds the object file FP, for command C, to the new library: every module of it when it
 * is itself a library, else its one module, renamed after the file. */
void addmod(int fp, struct cmd far *c)
{
	word sum;
	register word n;
	char far *p;
	byte ok;
	word page;

	if (nextmod(fp, page = 16, c)) {
		ok = 0;
		STRING_COPY(curModName, c->modname);
		if (stopSeen)
			libraryMessage(ERROR, LM_STOPPED);
		reportedCount = 0;
		ERROR_TOTAL = 0;
		showToolProgress(c->path);
		p = record_start + 4;
		STRING_COPY(p, sameText(c->modname));
		n = (record_start[1] = (record_start[3] = STRING_LENGTH(p)) + 2) + 2;
		recBytes = n + 1;
		sum = 0;
		p -= 4;
		while (n--)
			sum -= *p++;
		*p = sum;
	} else {
		if (rec_type != LIBHDR || !nextmod(fp, page = recBytes, c)) {
			libraryMessage(WARNING, LM_BAD_BEGINNING, c->path);
			return;
		}
		ok = 1;
	}
loop:
		newmod();
		for (;;) {
			if (outfile != 0) {
				putrec(outfile);
				libSize += recBytes;
			}
			if (rec_type == KIND(MODEND)) {
				if (outfile != 0)
					padpage();
				if (!(!ok || !nextmod(fp, page, c)))	/* match: with && and without ! the tests are others */
					goto loop;
				return;
			}
			omfrec(rec_type);
			readrec(fp, c);
		}
}

#define MODNAME(p) ((*(struct mod far * far *)*(p))->sym + 6)

/* qsort() order for the listing: by module, the module's own name first, then by name. */
int cmppub(char far * far *a, char far * far *b)
{
	register word r;

	if ((r = STRING_COMPARE(MODNAME(a), MODNAME(b))) != 0)
		return r;
	if (*a == (*(struct mod far * far *)*a)->sym)
		return -1;
	if (*b == (*(struct mod far * far *)*b)->sym)
		return 1;
	return STRING_COMPARE(*a + 6, *b + 6);
}

/* qsort() order for the dictionary: by name. */
int cmpsym(char far * far *a, char far * far *b)
{
	return STRING_COMPARE(*a + 6, *b + 6);
}

/* Writes the listing file: the publics of each module, two to a line. */
void listing(char far *name)
{
	char far * far *syms;
	char far * far *sp;
	word count;
	word n;
	char far *data;
	struct mod far *m;
	char col;
	word len;
	char line[1024];
	register int fp;

	if (name == NULL)
		return;
	DELETE_FILE(name);
	if ((fp = openBuffered(name, 2)) == NO_FILE)
		libraryMessage(DOS_ERROR, LM_NO_LISTING, name);
	if ((n = count = tcount(publics_table)) == 0)
		writeString("No public symbols exist.\n", fp);
	else {
		if ((sp = syms = getMemory(count * 4, ZEROED)) == NULL) {
			libraryMessage(WARNING, LM_LISTING_CUT);
			return;
		}
		data = NULL;
		while (n-- && (*sp++ = data = walk(publics_table, data)) != NULL)
			;
		if (n != -1)
			count = count - (n + 1);	/* the table had fewer */
		writeString("Publics by module\n", fp);
		RTL_QSORT(syms, count, 4, cmppub);
		sp = syms;
		n = count;
		col = 0;
		while (n--) {
			m = *(struct mod far * far *)*sp;
			if (m->sym == *sp) {
				if (col)
					writeByte('\n', fp);
				len = STRING_LENGTH(sameText(m->sym + 6));
				line[0] = '\n';
				STRING_COPY(&line[1], sameText(m->sym + 6));
				RTL_MEMSET(line + len, ' ', 15 - len);		/* the '!' goes, too. bug: a name of more than 15 letters gives nearly 64 KB */
				STRING_COPY(&line[14], "size = ");
				RTL_LTOA(m->size, &line[21], 10);
				STRING_APPEND(line, "\n");
				writeString(line, fp);
				col = 0;
			} else {
				if (col)
					formatInto(line, "  %s\n", demangle(*sp + 6));
				else {
					len = STRING_LENGTH(demangle(*sp + 6));
					if (len > 32)
						formatInto(line, "\t%s", sameText(demangle(*sp + 6)));
					else
						formatInto(line, "\t%-32s", sameText(demangle(*sp + 6)));
				}
				col ^= 1;
				writeString(line, fp);
			}
			sp++;
		}
		if (col)
			writeByte('\n', fp);
		freeMemory(syms);
	}
	closeBuffered(fp);
}

/* Allocates the dictionary: enough 512-byte blocks for every name, with EXTRA bytes of
 * slack per block, and at least one block. */
void dictsize(word extra)
{
	word a;
	word b;
	word nsyms;
	word bytes;
	char far *data;

	nsyms = 0;
	bytes = 0;
	data = NULL;
	while ((data = walk(publics_table, data)) != NULL) {
		nsyms++;
		bytes += (STRING_LENGTH(data + 6) + 4) & ~1;
	}
	a = (nsyms + NBUCKETS - 3) / (NBUCKETS - 2);
	b = (bytes + (DICT_BLOCK - NBUCKETS - 1) - extra - extra - 1) / ((DICT_BLOCK - NBUCKETS - 1) - extra);
	numBlks = a > b ? a : b;
	numBlks = numBlks > 1 ? numBlks : 1;
	if ((dictStart = getMemory(numBlks * DICT_BLOCK, ZEROED)) == NULL)
		libraryMessage(ERROR, LM_NO_MEMORY);
	a = numBlks;
	while (a--)
		dictStart[a * DICT_BLOCK + NBUCKETS] = (NBUCKETS + 1) / 2;
}

/* Enters NAME (length-prefixed, followed by its module's page) in the dictionary by the
 * library format's double hashing. Returns its position, or 0 when it found no room. */
word dictadd(byte far *name)
{
	word bucket_x;
	word bucket_d;
	word block_x;
	word block_d;
	register word bucket;
	word block;
	register word len;
	word off;
	byte far *p;
	byte far *end;

	bucket_x = 0;
	bucket_d = 0;
	block_x = 0;
	block_d = 0;
	end = name + (len = *(p = name));
	while (len--) {
		asm mov cl,2
		asm ror word ptr bucket_x,cl
		bucket_x ^= *end | 0x20;
		asm mov cl,2
		asm rol word ptr block_d,cl
		block_d ^= *end | 0x20;
		end--;
		asm mov cl,2
		asm rol word ptr block_x,cl
		block_x ^= *p | 0x20;
		asm mov cl,2
		asm ror word ptr bucket_d,cl
		bucket_d ^= *p | 0x20;
		p++;
	}
	bucket = bucket_x %= NBUCKETS;
	if ((bucket_d %= NBUCKETS) == 0)
		bucket_d = 1;
	block = block_x %= numBlks;
	if ((block_d %= numBlks) == 0)
		block_d = 1;
	do {
		p = dictStart + block * DICT_BLOCK;
		do {
			if (p[bucket] == 0) {
				off = p[NBUCKETS] * 2;
				len = (*name + 4) & ~1;
				if (DICT_BLOCK - off <= len)
					p[NBUCKETS] = BLOCK_FULL;
				else {
					p[bucket] = off >> 1;
					RTL_MEMCPY(p + off, name, len);
					p[NBUCKETS] += len >> 1;
					return off + block * DICT_BLOCK;
				}
			}
		} while ((bucket = (bucket + bucket_d) % NBUCKETS) != bucket_x);
	} while ((block = (block + block_d) % numBlks) != block_x);
	return 0;
}

/* Fills the dictionary with every name, in order. Returns 0 when it overflowed, for
 * process() to try again with more blocks. */
char writedict(void)
{
	char far *data;
	word n;
	char buf[64];
	char far * far *syms;
	char far * far *sp;
	word count;
	word left;

	left = count = tcount(publics_table);
	if (count == 0)
		return 1;
	if ((sp = syms = getMemory(count * 4, ZEROED)) == NULL)
		libraryMessage(ERROR, LM_NO_MEMORY);
	data = NULL;
	while (left-- && (*sp++ = data = walk(publics_table, data)) != NULL)
		;
	if (left != -1)
		count = count - (left + 1);	/* the table had fewer */
	RTL_QSORT(syms, count, 4, cmpsym);
	sp = syms;
	left = count;
	while (left--) {
		RTL_MEMSET(buf, 0, 64);
		data = *sp;
		sp++;
		buf[0] = n = STRING_LENGTH(data + 6) < DICT_NAME_MAX ? STRING_LENGTH(data + 6) : DICT_NAME_MAX;
		RTL_MEMCPY(buf + 1, data + 6, n);
		*(word far *)&buf[++n] = (*(struct mod far * far *)data)->page;	/* match: the increment in the index orders the code as the original's */
		if (n & 1)
			buf[n + 2] = 0;
		if ((*(word far *)(data + 4) = dictadd(buf)) == 0) {
			freeMemory(syms);
			return 0;
		}
	}
	freeMemory(syms);
	return 1;
}

/* Writes an OMF index (one or two bytes). */
word putindex(word i)
{
	byte b[2];
	int n;

	b[0] = i;
	if (i < 0x80)
		n = 1;
	else {
		n = 2;
		b[0] = (i >> 8) | 0x80;
		b[1] = i;
	}
	writeByte(b[0], outfile);	/* bug: both, whatever N is */
	writeByte(b[1], outfile);
	return i;
}

/* Writes a length in one, two or three bytes (the extended dictionary's own encoding). */
word putvlen(word v)
{
	byte b[3];
	int n;

	b[0] = v;
	if (v < 0x80)
		n = 1;
	else if (v < 0x4000) {
		n = 2;
		b[0] |= 0x80;
		b[1] = v >> 7;
	} else {
		n = 3;
		b[0] |= 0x80;
		b[1] = 0x80 | (v >> 7);
		b[2] = v >> 14;
	}
	writeByte(b[0], outfile);	/* bug: all three, whatever N is */
	writeByte(b[1], outfile);
	writeByte(b[2], outfile);
	return v;
}

/* Writes a length-prefixed string. */
void putstr(char far *s)
{
	int n;

	putindex(n = STRING_LENGTH(s));
	if (n)
		writeBuffered(outfile, s, n);
}

/* Writes a byte. */
void putbyte(byte c)
{
	writeByte(c, outfile);
}

/* Writes a word. */
void putword(word w)
{
	writeWord(w, outfile);
}

/* Writes the extended dictionary's list of LNAMEs. */
void putlnames(void)
{
	struct name far *p;
	unsigned i;

	putword(nlnames);
	putword(lnsize);
	for (i = 0; i < nlnames; i++)
		putword(0xFFFF);
	for (p = lnhead; p != NULL; p = p->next)
		putstr(p->text);
}

/* Writes the extended dictionary's external names: those that are public in the library
 * become its dictionary position, the others are listed by name. */
void putexts(void)
{
	struct name far *p;
	char far *data;
	int n;
	unsigned size;
	unsigned i;

	n = size = 0;
	for (p = xnhead; p != NULL; p = p->next)
		if (!lookup(0, publics_table, p->text, hash(p->text), &data))
			p->index = *(word far *)(data + 4);
		else {
			p->index = -++n;
			size += STRING_LENGTH(p->text) + 3;
		}
	putword(n);
	putword(size);
	for (i = 0; i < n; i++)
		putword(0xFFFF);
	for (p = xnhead; n != 0 && p != NULL; p = p->next)
		if (p->index < 0) {
			putstr(p->text);
			n--;
		}
}

/* Writes a module's external references. */
void putextrefs(struct ext far *x)
{
	struct extref far *e;
	word unused;
	int idx;

	unused = 0;
	if (x->nexts > 6)
		putindex(x->nexts);
	for (e = x->exts; e != NULL; e = e->next)
		if ((idx = e->name->index) < 0)
			putindex(-idx);
		else {
			putbyte(0);
			putindex(idx);
		}
}

/* Writes a module's publics. */
void putpubs(struct pub far *p, word n)
{
	if (n > 14)
		putindex(n);
	for (; p != NULL; p = p->next) {
		putword(*(word far *)(p->sym + 4));
		putindex(p->grp);
		putindex(p->seg);
		if ((p->grp | p->seg) == 0)
			putword(p->frame);
		putword(p->offset);
	}
}

/* Writes a module's segments: the common ones as a single code byte. */
void putsegs(struct seg far *s, unsigned n)
{
	struct seg far *p;
	word name;
	word class;
	word attr;
	word code;
	unsigned i;

	if (s == NULL)
		return;
	if (n > 6)
		putindex(n);
	for (i = 0, p = s; i < n; i++, p = p->next) {
		name = p->name;
		class = p->class;
		attr = p->attr;
		code = 0;
		switch (name) {
		case LN__TEXT:
			if (class == LN_CODE && attr == BYTE_PUBLIC)
				code = 0xC0;	/* _TEXT */
			break;
		case LN__DATA:
			if (class == LN_DATA && attr == WORD_PUBLIC)
				code = 0xC1;	/* _DATA */
			break;
		case LN__BSS:
			if (class == LN_BSS && attr == WORD_PUBLIC)
				code = 0xC2;	/* _BSS */
			break;
		case LN_MOD_TEXT:
			if (class == LN_CODE && attr == BYTE_PUBLIC)
				code = 0xC4;	/* <module>_TEXT */
			break;
		case LN_MOD_DATA:
			if (class == LN_DATA && attr == WORD_PUBLIC)
				code = 0xC5;	/* <module>_DATA */
			break;
		}
		if (code)
			putbyte(code);
		else {
			if (class >= LN_MOD_TEXT)
				putbyte(class);
			else
				putindex(class);
			if (name >= LN_MOD_TEXT)
				putbyte(name);
			else
				putindex(name);
			putbyte(attr);
			if (!(attr & SEG_ALIGN))	/* 0: an absolute segment */
				putword(p->frame);
		}
		putvlen(p->len);
	}
}

/* Writes a module's groups. */
void putgrps(struct grp far *g, word n)
{
	struct gitem far *it;

	if (n > 2)
		putindex(n);
	for (; g != NULL; g = g->next) {
		if ((g->name & 0xF000) != 0 || g->count > 15) {
			libraryMessage(WARNING, LM_GROUP_TOO_LARGE);
			giveup();
		}
		putword((g->name << 4) | (g->count &= 0xF));
		for (it = g->first; it != NULL; it = it->next)
			putindex(it->seg);
	}
}

/* Writes one module's part of the extended dictionary. */
void putmodext(struct ext far *x)
{
	word nsegs;
	word ngrps;
	word unused;
	register unsigned nexts;
	register unsigned npubs;

	unused = 0;
	nexts = x->nexts;
	npubs = x->npubs;
	nsegs = x->nsegs;
	ngrps = x->ngrps;
	putword(*(word far *)(x->mod + 4));
	putindex(x->nfix);
	if (nexts > 6)
		nexts = 7;
	if (npubs > 14)
		npubs = 15;
	if (ngrps > 2)
		ngrps = 3;
	if (nsegs > 6)
		nsegs = 7;
	putword((nexts << 12) | (npubs << 8) | (ngrps << 3) | nsegs | (x->ismain << 5));
	putsegs(x->segs, x->nsegs);
	putgrps(x->grps, x->ngrps);
	putpubs(x->pubs, x->npubs);
	putextrefs(x);
}

/* Gives the names every module uses the first LNAME numbers. */
void seedlnames(void)
{
	lnameidx("");
	lnameidx("_TEXT");
	lnameidx("_DATA");
	lnameidx("_BSS");
	lnameidx("DGROUP");
	lnameidx("CODE");
	lnameidx("DATA");
	lnameidx("BSS");
}

/* Writes the extended dictionary after the dictionary, from a 512-byte boundary. When
 * giveup() comes back here, the file position goes back to where it began and the file is
 * committed (by closing a duplicate of its handle). */
void writeext(void)
{
	struct ext far *x;
	int rem;
	long pos;
	int pad;

	if (outfile == 0)
		return;
	pos = seekBuffered(outfile, 0L, 2);
	if (SET_JUMP(abortBuf)) {
		seekBuffered(outfile, pos, 0);
		closeBuffered(IDE_SECOND_FILE_HANDLE(outfile));	/* bug: IDE_SECOND_FILE_HANDLE() and DOS know nothing of the numbers that BUFFERS.C gives */
		return;
	}
	if ((rem = pos % DICT_BLOCK) != 0)
		for (pad = DICT_BLOCK - rem; pad > 0; pad = pad - sizeof nullPage)
			writeBuffered(outfile, zeros, pad < 16 ? pad : 16);
	putword(EXTDICT_MAGIC);
	putword(nmods);
	putword(nsegs);
	putword(npubs);
	putlnames();
	putexts();
	for (x = exthead; x != NULL; x = x->next)
		putmodext(x);
}

/* Writes the new library: copies the old library's modules as the commands say, adds the new ones, then writes the dictionary, the
   extended dictionary and the header, and the listing */
void process(void)
{
	struct cmd far *c;
	char far *buf;
	register int fp;
	word page;
	register word extra;
	struct libhdr far *h;

	if ((record_start = getMemory(bufsize, THE_MOST)) == NULL)
		libraryMessage(ERROR, LM_NO_MEMORY);
	if (edict)
		seedlnames();
	src_pos = 0;
	if (in_file != 0) {
		readrec(in_file, c);
		if (rec_type != LIBHDR || recBytes < 16)
			libraryMessage(ERROR, LM_BAD_LIBRARY);
		page = recBytes;
		if (!pageset) {
			register word v;

			pagesize = page;
			pageshift = 3;
			v = pagesize >> 3;	/* match: pagesize (just set), not page */
			do {
				pageshift++;
				v >>= 1;
			} while (!(v & 1));
		}
	}
	if (outfile != 0) {
		writeByte(hdr.type, outfile);
		libSize += 1;
		padpage();
	}
	if (in_file != 0)
next:
		for (;;) {
			if (!nextmod(in_file, page, c))
				break;
			for (c = commandlist; c != NULL; c = c->next) {
				if (stopSeen)
					libraryMessage(ERROR, LM_STOPPED);
				if (STRING_COMPARE(curModName, c->modname) == 0) {
					if ((c->ops & OP_ADD) && !(c->ops & OP_REMOVE)) {
						libraryMessage(WARNING, LM_ALREADY_THERE, (farText)curModName);
						copymod(NULL);
						c->ops &= ~OP_ADD;
					} else
						copymod(c);
					goto next;
				}
				if (c == NULL)		/* bug: belongs behind the loop. Here it does nothing, and a module without a command is not copied */
					copymod(NULL);
			}
		}
	if ((buf = getMemory(0x4000, AS_IT_IS)) == NULL)	/* TLIB's buffer for the files; nothing uses it here */
		libraryMessage(ERROR, LM_NO_MEMORY);
	for (c = commandlist; c != NULL; c = c->next) {
		if (c->ops & (OP_REMOVE | OP_EXTRACT))
			libraryMessage(ERROR, LM_NOT_THERE, c->modname);
		if (c->ops & OP_ADD)
			if ((fp = openBuffered(c->path, 0)) == NO_FILE)
				libraryMessage(ERROR, LM_NO_FILE, c->path);
			else {
				src_pos = 0;
				addmod(fp, c);
				closeBuffered(fp);
			}
	}
	freeMemory(buf);
	if (outfile != 0) {
		hdr.len = pagesize - 3;
		hdr.dictoff = libSize;
		recBytes = DICT_BLOCK - (libSize & (DICT_BLOCK - 1));
		hdr.dictoff += recBytes;
		if (hdr.dictoff > (0x10000L << pageshift))
			libraryMessage(ERROR, LM_TOO_LARGE, pagesize * 2);
		RTL_MEMSET(record_start, 0, recBytes);
		record_start[0] = LIBEND;
		*(word far *)(record_start + 1) = recBytes - 3;
		putrec(outfile);
		for (extra = 0x80;;) {	/* match: a test-at-top loop, as the original's */
			dictsize(extra);
			if (writedict())
				break;
			freeMemory(dictStart);
			extra += 16;
		}
		hdr.dictsize = numBlks;
		writeBuffered(outfile, dictStart, numBlks * DICT_BLOCK);
		if (edict) {
			writeext();
			if (edict > 1)
				libraryMessage(WARNING, LM_USE_E);
		}
		seekBuffered(outfile, 0L, 0);
		h = &hdr;
		writeBuffered(outfile, (farText)h, 9);
	}
	listing(listname);
}
