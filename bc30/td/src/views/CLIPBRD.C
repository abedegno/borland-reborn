/* td286 bc30: seg110 */
/* tdw bc30: seg040_0000 */
/* td bc30: ovr181 ovr182 */
/* CLIPBRD.C: the clipboard, a list of clips: what each kind of them says, how two are compared, where one came from, and the dialog in which
   the user picks one to paste as text, as an address or as bytes (CLIPBRD.H) */
#include "CLIPBRD.H"
#include "MENUS.H"
#include "DIALOG.H"
#include "PROGRAM.H"
#include "SYMBOLS.H"
#include "SYMTAB.H"
#include "TYPES.H"
#include "EXPR.H"
#include "VALUETXT.H"
#include "INSPECT.H"
#include "CPUWIN.H"
#include "FPUWIN.H"
#include "MODWIN.H"
#include "FILEWIN.H"
#include "WATCHES.H"
#include "LOGWIN.H"
#include "TOOLS.H"
#include "TEXTS.H"
#include "HINTTEXT.H"

#define TEXT_ROOM	81		/* for a line of text, with the 0 */
#define LOG_WIDTH	64		/* of a value in the log */
#define LEAST_BYTES	256		/* that are read from memory, however few were selected */

/* the parts of a clip that its text has, and the forms in which it can be pasted */
#define CF_TEXT		1
#define CF_BYTES	2
#define CF_ADDRESS	4

char copyToLog;
static list *clipList;

static int shownParts = CF_TEXT | CF_BYTES | CF_ADDRESS;	/* nothing changes it */
static char formsOfKind[] = {
	CF_TEXT,				/* CK_STRING */
	CF_TEXT | CF_ADDRESS,			/* CK_MODULE */
	CF_TEXT | CF_BYTES,			/* CK_FILE */
	CF_BYTES | CF_ADDRESS,			/* CK_CODE */
	CF_BYTES | CF_ADDRESS,			/* CK_DATA */
	CF_BYTES | CF_ADDRESS,			/* CK_STACK */
	CF_BYTES,				/* CK_REGISTER */
	CF_BYTES,				/* CK_FLAG. bug (read, not run): bytesOfClip() does not know it */
	CF_TEXT | CF_BYTES | CF_ADDRESS,	/* CK_VALUE */
	CF_TEXT | CF_BYTES,			/* CK_OWN_VALUE */
	CF_TEXT | CF_BYTES,			/* CK_REGISTER_VALUE */
	CF_TEXT | CF_BYTES,			/* CK_BITS */
	CF_ADDRESS,				/* CK_ADDRESS */
	CF_TEXT,				/* CK_EXPRESSION */
	CF_BYTES,				/* CK_COPROCESSOR, and for these three neither */
	CF_BYTES,				/* CK_CONTROL */
	CF_BYTES				/* CK_STATUS */
};
static char *kindNames[] = {
	"String      : ",
	"Module      : ",
	"File        : ",
	"CPU code    : ",
	"CPU data    : ",
	"CPU stack   : ",
	"CPU register: ",
	"CPU flag    : ",
	"Inspector   : ",
	"Inspector   : ",
	"Inspector   : ",
	"Inspector   : ",
	"Address     : ",
	"Expression  : ",
	"Coprocessor : ",
	"Control flag: ",
	"Status flag : "
};

/* the dialog that picks a clip */
typedef struct {
	listSource lines;
	int chosen;			/* the number of the clip, or 0 */
	int form;			/* PF_: what the user wants of it */
	int pasteAs;			/* PASTE_ */
	int *enters;			/* gets 1 for the button "Paste"; or 0 */
	char *prompt;			/* what the clip is for, or 0; then the dialog's title */
} pickData;
#define PF_TEXT		0
#define PF_ADDRESS	1
#define PF_BYTES	2
#define CLIP_LIST	0		/* items */
#define TEXT_BUTTON	2
#define ADDRESS_BUTTON	3
#define BYTES_BUTTON	4
#define OK_BUTTON	5
#define PASTE_BUTTON	6

static list *unusedHistory = 0;		/* nothing uses it */
static char usualPrompt[] = "Pick an item from the clipboard";
extern dialogItem pickClipItems[];
static dialog pickClipDialog = { { 0, 0 }, { 56, 10 }, 1, 0, 0, 0, 0, pickClipItems };
static dialogItem pickClipItems[] = {
	{ DI_LIST, { 1, 1 }, { 36, 5 }, DF_STOP | DF_GROUP, clipboardText, 'C', { 0 }, 678, HT_CLIP_PICK },
	{ DI_TEXT, { 40, 1 }, { 14, 3 }, BOX, noText, 0 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "String", 'S', { 0 }, 679, HT_CLIP_FORMAT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Location", 'L', { 0 }, 679, HT_CLIP_FORMAT },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Contents", 'o', { 0 }, 679, HT_CLIP_FORMAT },
	{ DI_BUTTON, { 1, 8 }, { 0, 0 }, DF_AT_START | DF_STOP | DF_GROUP | DF_DEFAULT, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 9, 8 }, { 0, 0 }, DF_STOP | DF_GROUP | DF_DEFAULT, pasteWord, 'P', { 0 }, HELP_PASTE, HT_CLIP_PASTE_AND_ACCEPT },
	{ DI_BUTTON, { 20, 8 }, { 0, 0 }, DF_STOP | DF_GROUP | DF_CANCEL, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 32, 8 }, { 0, 0 }, DF_STOP | DF_GROUP | DF_HELP, helpTitle, 0, { 0 }, 680, HT_HELP },
	{ DI_END }
};

/* ---- the list */
int far disposeClip(clip *c)
{
	if (c) {
		switch (c->kind) {
#ifndef TD286
		case CK_STRING:
		case CK_EXPRESSION:
			dispose(c->of.text);
			break;
		case CK_MODULE:
			dispose(c->of.module.text);
			break;
#else
		case CK_STRING:
		case CK_MODULE:
		case CK_EXPRESSION:
			dispose(c->of.text);
			break;
#endif
		case CK_FILE:
			dispose(c->of.file.name);
			dispose(c->of.file.bytes);
			break;
		case CK_OWN_VALUE:
			dispose((void *)c->of.value.at.offset);
		case CK_VALUE:
		case CK_REGISTER_VALUE:
		case CK_BITS:
			dispose(c->of.value.name);
			break;
#ifndef TD286
		default:
			break;
#endif
		}
		dispose(c->frozen);
		dispose(c);
	}
	return 1;
}

/* for forEach(): 0 when both clips are the same. bug (read, not run): of two pieces of files only the bytes are compared, so the second
   of two equal ones from different places is given up */
#ifdef TD286
static
#endif
int far clipsDiffer(clip *a, clip *b)
{
	if (a->kind == b->kind)
		switch (a->kind) {
#ifndef TD286
		case CK_STRING:
		case CK_EXPRESSION:
			return strcmp(a->of.text, b->of.text);
		case CK_MODULE:
			if (compareAddresses(&a->of.module.at, &b->of.module.at) == 0)
				return strcmp(a->of.module.text, b->of.module.text);
			break;
		case CK_FILE:
			if (a->of.file.count == b->of.file.count)
				return memcmp(a->of.file.bytes, b->of.file.bytes, a->of.file.count);
			break;
		case CK_CODE:
		case CK_DATA:
		case CK_STACK:
			if (a->of.memory.count == b->of.memory.count)
				return compareAddresses(&a->of.memory.at, &b->of.memory.at);
			break;
#else
		case CK_MODULE:
			if (compareAddresses(&a->of.module.at, &b->of.module.at))
				break;
		case CK_STRING:
		case CK_EXPRESSION:
			return strcmp(a->of.text, b->of.text);
		case CK_FILE:
			if (a->of.file.count != b->of.file.count)
				break;
			return memcmp(a->of.file.bytes, b->of.file.bytes, a->of.file.count);
		case CK_CODE:
		case CK_DATA:
		case CK_STACK:
			if (a->of.memory.count != b->of.memory.count)
				break;
			return compareAddresses(&a->of.memory.at, &b->of.memory.at);
#endif
		case CK_VALUE:
		case CK_OWN_VALUE:
		case CK_REGISTER_VALUE:
		case CK_BITS:
#ifndef TD286
			if (a->of.value.where == b->of.value.where && a->of.value.type == b->of.value.type && a->of.value.mask == b->of.value.mask
#else
			if (a->of.value.where != b->of.value.where)
				break;
			if (a->of.value.type == b->of.value.type && a->of.value.mask == b->of.value.mask
#endif
			&& compareAddresses(&a->of.value.at, &b->of.value.at) == 0) {
				if (a->of.value.name && b->of.value.name)
					return strcmp(a->of.value.name, b->of.value.name);
				return 0;
			}
			break;
		case CK_ADDRESS:
			return compareAddresses(&a->of.place.at, &b->of.place.at);
		case CK_REGISTER:
		case CK_COPROCESSOR:
			if (a->of.line.number == b->of.line.number && a->of.line.wide == b->of.line.wide)
				return 0;
			break;
		case CK_FLAG:
		case CK_CONTROL:
		case CK_STATUS:
			if (a->of.line.number == b->of.line.number)
				return 0;
			break;
#ifndef TD286
		default:
			break;
#endif
		}
	return 1;
}

void far addToClipboard(clip *c)
{
	if (copyToLog) {
		describeClip(scratch, c);
		recordLine(scratch);
#ifndef TD286
		disposeClip(c);
	} else {
		if (!clipList)
			clipList = newList(1);
		if (forEach(clipList, (visitor)clipsDiffer, c)) {
			if (!addItem(clipList, c))
				disposeClip(c);
			else
				changedKind(W_CLIPBOARD);
		} else
			disposeClip(c);
	}
}
#else
	} else {
		if (!clipList)
			clipList = newList(1);
		if (forEach(clipList, (visitor)clipsDiffer, c) && addItem(clipList, c)) {
			changedKind(W_CLIPBOARD);
			return;
		}
	}
	disposeClip(c);
}
#endif

void far removeClip(int n)
{
	clip *c;

	disposeClip(c = listItem(clipList, n));
	if (c)
		removeItem(clipList, c);
}

void far emptyClipboard(void)
{
	if (clipList) {
		forEach(clipList, (visitor)disposeClip, 0);
		emptyList(clipList);
	}
}

/* ---- the text of a clip */
/* the bytes at AT in hexadecimal, as many of the COUNT as there is ROOM for */
static void near pascal hexMemory(char *to, int room, address *at, int count)
{
	address from;

	from = *at;
	while (room > 2 && count) {
		hexByte(to, readByte(&from));
		from.offset++;
		strcat(to + 2, blankText);
		to += 3;
		room -= 3;
		count--;
	}
}

void far describeClip(char *to, clip *c)
{
	char text[82];

	clipText(text, c);
	if (c->frozen)
		*to = '*';
	else
		*to = ' ';
	strcpy(to + 1, kindNames[c->kind]);
	strncat(to, text, TEXT_ROOM - strlen(to) - 1);
}

void far clipText(char *to, clip *c)
{
#ifndef TD286
	char *text;
	address at;
	int where;
	int bits;
	int n;
	int width;
	int room;
	int count;
	char *bytes;
#else
	int room;
	int count;
	char *bytes;
	char *text;
	address at;
	int where;
	int bits;
	int n;
	int width;
#endif

	*to = 0;
	if (c) {
		if (c->frozen) {
			strcpy(to, c->frozen);
			return;
		}
		width = copyToLog ? LOG_WIDTH : insideWidth(findKind(W_CLIPBOARD));
		switch (c->kind) {
		case CK_STRING:
			strcpy(to, c->of.text);
			break;
		case CK_MODULE:
			if (shownParts & CF_ADDRESS) {
				*to = '@';
				c->of.module.nameKind = symbolicAddress(&c->of.module.at, to + 1, c->of.module.nameKind);
			}
			if (shownParts & CF_TEXT) {
#ifndef TD286
				if ((n = strlen(to)) < TEXT_ROOM - 5) {
#else
				n = strlen(to);
				if (n < TEXT_ROOM - 5) {
#endif
					to[n] = ' ';
					strncpy(to + n + 1, c->of.module.text, TEXT_ROOM - n - 2);
					to[TEXT_ROOM - 1] = 0;
				}
			}
			break;
		case CK_FILE:			/* bug (read, not run): the bytes go over the name */
			strcpy(to, c->of.file.name);
			room = TEXT_ROOM - strlen(to) - 2;
			count = c->of.file.count;
			bytes = c->of.file.bytes;
			while (room > 2 && count) {
				strcat(to + 2, blankText);
				hexByte(to, *bytes++);
				to += 3;
				room -= 3;
				count--;
			}
			break;
		case CK_CODE:
		case CK_DATA:
		case CK_STACK:
			if (shownParts & CF_ADDRESS)
				c->of.memory.nameKind = symbolicAddress(&c->of.memory.at, to, c->of.memory.nameKind);
			if (shownParts & CF_BYTES) {
				strcat(to, blankText);
				n = strlen(to);
				hexMemory(to + n, TEXT_ROOM - n - 1, &c->of.memory.at, c->of.memory.count);
			}
			break;
		case CK_VALUE:
		case CK_OWN_VALUE:
		case CK_REGISTER_VALUE:
		case CK_BITS:
			if (c->of.value.mask) {
				bits = extractBitFieldValue(c->of.value.mask, readWord(&c->of.value.at), c->of.value.type);
				at.offset = (unsigned)&bits;
				at.segment = _DS;
				where = AT_CONSTANT;
			} else {
				where = c->of.value.where;
				at = c->of.value.at;
			}
			valueText(c->of.value.type, scratch, &at, where);
			strcpy(to, twoColumns(width, c->of.value.name, scratch));
			break;
		case CK_ADDRESS:
			c->of.place.nameKind = symbolicAddress(&c->of.place.at, to, c->of.place.nameKind);
			break;
		case CK_REGISTER:
			if ((text = registerWithValue(c->of.line.number, c->of.line.wide)) != 0)
				strcpy(to, c->of.line.wide ? text : text + 2);
			break;
		case CK_FLAG:
			if ((text = flagText(c->of.line.number)) != 0)
				strcpy(to, text);
			break;
		case CK_EXPRESSION:
			if (shownParts == (CF_TEXT | CF_BYTES | CF_ADDRESS))
				buildWatch(to, c->of.text, width);
			else if (shownParts & CF_TEXT)
				strcpy(to, c->of.text);
			break;
		case CK_COPROCESSOR:
			strcpy(to, registerLineText(c->of.line.number));
			break;
		case CK_STATUS:
			strcpy(to, describeStatusValue(c->of.line.number));
			break;
		case CK_CONTROL:
			strcpy(to, describeControlValue(c->of.line.number));
			break;
#ifndef TD286
		default:
			break;
#endif
		}
	}
}

#if !defined(TD286) && !defined(TDW)
#pragma codeseg CLIPPASTE_TEXT "OVRCODE"
#endif
list * far clipboardList(void)
{
	if (!clipList)
		clipList = newList(1);
	return clipList;
}

/* ---- pasting. The lines of the dialog's list */
#ifdef TD286
static
#endif
char * far clipLine(int n, void far *context)
{
	clipText(scratch, listItem(clipList, n));
	return scratch;
}

int far canPaste(void)
{
	return listCount(clipList);
}

/* COUNT bytes as numbers in the current language, words before a last byte; a new text */
static char * near pascal bytesAsNumbers(char *bytes, int count)
{
	char *to = scratch;
	int left;

	count = smaller(count, TEXT_ROOM / (language == LANGUAGE_PASCAL ? 4 : 5));
	left = count;
	while (left--) {
		switch (language) {
		case LANGUAGE_PASCAL:
			*to++ = '$';
			break;
		case LANGUAGE_C:
			*to++ = '0';
			*to++ = 'X';
			break;
		case LANGUAGE_ASM:
			if (*(unsigned char *)bytes >= 0xA0)	/* bug (read, not run): of a word this is the low byte */
				*to++ = '0';
			break;
		}
		if (left == 0) {
			hexByte(to, *bytes++);
			to += 2;
		} else {
			hexWord(to, *(unsigned *)bytes);
			bytes += 2;
			to += 4;
			left--;
			if (count == 4) {	/* what this writes, the rest of the loop writes over */
				hexWord(to, *(unsigned *)bytes);
				count = 0;
			}
		}
		if (language == LANGUAGE_ASM)
			*to++ = 'H';
		if (left)
			*to++ = ' ';
	}
	*to = 0;
	return copyText(scratch);
}

/* a new text; with NAMES the name of a register and not its value */
static char * near pascal textOfClip(clip *c, int names)
{
	char *text = 0;
	char *to;

	if (c->frozen)
		return copyText(c->frozen);
	switch (c->kind) {
#ifndef TD286
	case CK_EXPRESSION:
		text = copyText(c->of.text);
		break;
	case CK_MODULE:
		text = copyText(c->of.module.text);
		break;
	case CK_STRING:
		text = copyText(c->of.text);
		break;
	case CK_VALUE:
	case CK_OWN_VALUE:
	case CK_REGISTER_VALUE:
	case CK_BITS:
		text = copyText(c->of.value.name);
		break;
	case CK_FILE:
		text = copyText(c->of.file.name);
		break;
#else
	case CK_VALUE:
	case CK_OWN_VALUE:
	case CK_REGISTER_VALUE:
	case CK_BITS:
		text = copyText(c->of.value.name);
		break;
	case CK_STRING:
	case CK_MODULE:
	case CK_FILE:
	case CK_EXPRESSION:
		text = copyText(c->of.text);
		break;
#endif
	case CK_REGISTER:
		if (names) {
			if ((text = registerNameAt(c->of.line.number, c->of.line.wide)) != 0) {
				if (language == LANGUAGE_C) {		/* _AX */
					to = scratch;
					*to++ = '_';
					strcpy(to, text);
					toCapitals(to);
				} else
					strcpy(scratch, text);
				text = copyText(scratch);
				break;
			}
		}
	default:
		clipText(scratch, c);
		text = copyText(scratch);
		break;
	}
	return text;
}

#ifndef TD286
static
#endif
void far addressOfClip(clip *c, address *to)
{
	switch (c->kind) {
	case CK_MODULE:
		*to = c->of.module.at;
		break;
#ifndef TD286
	case CK_ADDRESS:
		*to = c->of.place.at;
		break;
	case CK_CODE:
	case CK_DATA:
	case CK_STACK:
		*to = c->of.memory.at;
#else
	case CK_CODE:
	case CK_DATA:
	case CK_STACK:
	case CK_ADDRESS:
		*to = c->of.memory.at;
#endif
		break;
	case CK_VALUE:
		*to = c->of.value.at;
		break;
#ifndef TD286
	default:
		break;
#endif
	}
}

#ifndef TD286
static
#endif
int far bytesOfClip(char **to, clip *c)
{
#ifndef TD286
	char *bytes;
	int bits;
#else
	int bits;
	char *bytes;
#endif
	int size;

	(void)c;			/* match: a use without code; with it Turbo C 2.01 gives C the register SI */
	bytes = 0;
	size = 0;
	switch (c->kind) {
	case CK_FILE:
		size = c->of.file.count;
		bytes = newBlock(size);
		movmem(c->of.file.bytes, bytes, size);
		break;
	case CK_CODE:
	case CK_DATA:
	case CK_STACK:
		size = larger(c->of.memory.count, LEAST_BYTES);
		bytes = newBlock(size);
		readBlock(bytes, &c->of.memory.at, size);
		break;
	case CK_REGISTER:
#ifndef TD286
		size = c->of.line.wide ? 4 : 2;
#else
		if (c->of.line.wide)
			size = 4;
		else
			size = 2;
#endif
		bytes = newBlock(size);
		movmem(registerPlace(c->of.line.number - 1), bytes, size);
		break;
	case CK_VALUE:
		if (isSubroutine(c->of.value.type))
			break;
	case CK_OWN_VALUE:
	case CK_REGISTER_VALUE:
	case CK_BITS:
		size = typeSize(c->of.value.type);
		bytes = newBlock(size);
		if (c->kind == CK_BITS) {	/* bug (read, not run): readMemoryOrRegisters() below reads the whole word over it */
			bits = extractBitFieldValue(c->of.value.mask, readWord(&c->of.value.at), c->of.value.type);
			if (size == 1)
				*bytes = bits;
			else
				*(int *)bytes = bits;
		}
		if (c->kind == CK_OWN_VALUE)
			movmem((void *)c->of.value.at.offset, bytes, size);
		else
			readMemoryOrRegisters(bytes, &c->of.value.at, c->of.value.where, size);
		break;
#ifndef TD286
	default:
		break;
#endif
	}
	*to = bytes;
	return size;
}

/* bug (read, not run): for a flag in a new CPU window the test is for a register again, so the line is not selected */
void far inspectClip(int n)
{
#ifndef TD286
	sourcePlace source;
	address code;
	address data;
	address at;
	unsigned sp;
	int mixed;
	int pane;
	int number;
	clip *c;
	int current;
#else
	int pane;
	int number;
	sourcePlace source;
	address code;
	address data;
	address at;
	unsigned sp;
	int mixed;
	clip *c;
	int current;
#endif

	c = listItem(clipList, n);
	if (c)
		switch (c->kind) {
		case CK_FILE:
			openFileAt(copyText(c->of.file.name), c->of.file.position);
			break;
		case CK_REGISTER:
		case CK_FLAG:
			if (findKind(W_REGISTERS)) {
				openRegistersAlone(0);
				if (c->kind == CK_REGISTER)
					selectRegisterLine(frontWindow, 1, c->of.line.number);
				else
					selectRegisterLine(frontWindow, 2, c->of.line.number);
				break;
			}
		case CK_CODE:
		case CK_DATA:
		case CK_STACK:
			if (c->kind == CK_CODE) {
				current = 1;
				code = c->of.memory.at;
			} else
				code = programCounter;
			if (c->kind == CK_DATA) {
				data = c->of.memory.at;
				current = 5;
				if (findKind(W_DUMP)) {
					makeDumpWindow(&data, 0, 0);
					break;
				}
			} else {
				data.segment = programDs;
				data.offset = 0;
			}
			if (c->kind == CK_STACK) {
				sp = c->of.memory.at.offset;
				current = 4;
			} else
				sp = programSp;
			if (c->kind == CK_REGISTER)
				current = 2;
			if (c->kind == CK_FLAG)
				current = 3;
			mixed = language == LANGUAGE_ASM ? MIX_BOTH : MIX_YES;
			makeCpuWindow(&code, &data, sp, current, 0, mixed);
			if (c->kind == CK_REGISTER)
				selectRegisterLine(frontWindow, 1, c->of.line.number);
			else if (c->kind == CK_REGISTER)
				selectRegisterLine(frontWindow, 5, c->of.line.number);
			break;
		case CK_MODULE:
		case CK_ADDRESS:
			at = c->kind == CK_MODULE ? c->of.module.at : c->of.place.at;
			if (placeOf(&at, &source, 0))
				showSourceAt(&source, 0);
			break;
		case CK_EXPRESSION:
			inspectExpression(copyText(c->of.text));
			break;
		case CK_VALUE:
		case CK_OWN_VALUE:
		case CK_REGISTER_VALUE:
		case CK_BITS:
			showInspectorWindow(&c->of.value.at, c->of.value.type, c->of.value.name, c->of.value.where, 0, c->of.value.mask);
			break;
		case CK_COPROCESSOR:
		case CK_CONTROL:
		case CK_STATUS:
			if (c->kind == CK_COPROCESSOR)
				pane = 1;
			else
				pane = c->kind == CK_CONTROL ? 2 : 3;
			number = c->of.line.number;
			openCoprocessorWindow(0);
			selectCoprocessorLine(frontWindow, pane, number);
			break;
#ifndef TD286
		default:
			break;
#endif
		}
}

/* the buttons for the address and the bytes follow the selected clip */
#ifdef TD286
static
#endif
int far pickClipHandler(dialog *d, int item, int event, pickData *p, int key)
{
	switch (event) {
	case DE_PREPARE:
		{
			dialogItem *i;

			i = &d->items[CLIP_LIST];
			i->of.choice.flags = FIND_NOTHING;
			i->of.choice.source = &p->lines;
		}
		d->title = p->prompt;
		selectRadioButton(d, TEXT_BUTTON, PF_TEXT);
		break;
	case DE_CHANGED:
		(void)0;		/* match: a statement without code was here, or the case would have no entry of its own */
		break;
#ifndef TD286				/* match: four cases that do nothing were here; which events they name does not show */
	case DE_PRESSED:
		break;
	case DE_IDLE:
		break;
	case DE_CLOSED:
		break;
	case DE_OPENED:
		break;
#endif
	case DE_ENTERED:
		if (item == CLIP_LIST) {
			clip *c;
			int forms;
			int pasteAs;

			c = listItem(clipList, chosenNumber(d, CLIP_LIST));
			forms = formsOfKind[c->kind];
			pasteAs = p->pasteAs & ~PASTE_ENTERS;
			selectRadioButton(d, TEXT_BUTTON, PF_TEXT);
			if (forms & CF_ADDRESS && !c->frozen) {
				if (pasteAs == PASTE_LOCATION)
					selectRadioButton(d, TEXT_BUTTON, PF_ADDRESS);
				refreshItem(d, ADDRESS_BUTTON);
			} else
				setItemOff(d, ADDRESS_BUTTON);
			if (forms & CF_BYTES && !c->frozen) {
				if (pasteAs == PASTE_BYTES)
					selectRadioButton(d, TEXT_BUTTON, PF_BYTES);
				refreshItem(d, BYTES_BUTTON);
			} else
				setItemOff(d, BYTES_BUTTON);
		}
		break;
	case DE_DONE:
		p->form = whichIsOn(d, TEXT_BUTTON);
		switch (item) {
		case PASTE_BUTTON:
			if (p->enters)
				*p->enters = 1;
		case CLIP_LIST:
		case OK_BUTTON:
			p->chosen = chosenNumber(d, CLIP_LIST);
			break;
		default:
			p->chosen = 0;
			break;
		}
#ifdef TD286				/* match */
		break;
#endif
	}
	return 0;
}

static void far pickClip(pickData *p)
{
	p->chosen = 0;
	if (canPaste()) {
		p->lines.text = clipLine;
		p->lines.count = (lineCounter)canPaste;
		p->lines.colour = 0;
		p->lines.key = 0;
		p->lines.context = 0;
		if (p->prompt) {		/* "Enter ..." becomes "Pick ..." */
			strcpy(scratch, "Pick");
			if (strncmp(p->prompt, "Enter", 5) == 0)
				strcat(scratch, strchr(p->prompt, ' '));
			else {
				strcat(scratch, ": ");
				strcat(scratch, p->prompt);
			}
			p->prompt = copyText(scratch);
		} else
			p->prompt = copyText(usualPrompt);
		runDialogBox(&pickClipDialog, (dialogHandler)pickClipHandler, p);
		dispose(p->prompt);
	}
}

int far bytesToPaste(char **to, int *enters, char *prompt)
{
	pickData p;

	p.pasteAs = PASTE_TEXT;
	p.prompt = prompt;
#ifndef TD286
	if ((p.enters = enters) != 0)
		*enters = 0;
#else
	if ((p.enters = enters) != 0)
		*p.enters = 0;
#endif
	pickClip(&p);
	return p.chosen ? bytesOfClip(to, listItem(clipList, p.chosen)) : 0;
}

char * far clipToPaste(int pasteAs, int *enters, char *prompt)
{
#ifndef TD286
	address at;
	int size;
	char *bytes;
	pickData p;
	char buffer[82];
#else
	char buffer[82];
	address at;
	int size;
	char *bytes;
	pickData p;
#endif
	clip *c;
	char *text = 0;

	p.pasteAs = pasteAs;
	p.prompt = prompt;
#ifndef TD286
	if ((p.enters = enters) != 0)
		*enters = 0;
#else
	p.enters = enters;
	if (enters)
		*enters = 0;
#endif
	pickClip(&p);
	if (p.chosen) {
		c = listItem(clipList, p.chosen);
		switch (pasteAs & ~PASTE_ENTERS) {
		case PASTE_LOCATION:
			at.offset = at.segment = 0;
			if (p.form == PF_ADDRESS)
				addressOfClip(c, &at);
			else if (p.form == PF_BYTES) {		/* they are the address, or less than four of them a number */
				if ((size = bytesOfClip(&bytes, c)) != 0) {
					at.offset = 0;
					if (size < 4) {
						text = bytesAsNumbers(size > 1 ? bytes + 1 : bytes, 1);
						strcpy(buffer, text);
						dispose(text);
						if (size > 1)
							hexByte(buffer + strlen(buffer), *bytes);
						text = copyText(buffer);
					} else
						at = *(address *)bytes;
					dispose(bytes);
				}
			} else if (p.form == PF_TEXT)
				text = textOfClip(c, 0);
			if (at.offset || at.segment) {
				putAddressAsText(&at, buffer);
				text = copyText(buffer);
			}
			break;
		case PASTE_BYTES:
			if ((size = bytesOfClip(&bytes, c)) != 0) {
				text = bytesAsNumbers(bytes, size);
				dispose(bytes);
			}
			break;
		case PASTE_TEXT:
			text = textOfClip(c, 0);
			break;
		default:
			if (p.form == PF_ADDRESS) {
				at.offset = at.segment = 0;
				addressOfClip(c, &at);
				if (at.offset || at.segment) {
					putAddressAsText(&at, buffer);
					text = copyText(buffer);
					break;
				}
			} else if (p.form == PF_BYTES && (size = bytesOfClip(&bytes, c)) != 0) {
				text = bytesAsNumbers(bytes, size);
				dispose(bytes);
				break;
			}
			text = textOfClip(c, 1);
			break;
		}
	}
	return text;
}

char * far anyClipToPaste(int *enters, char *prompt)
{
	return clipToPaste(PASTE_ANY, enters, prompt);
}
