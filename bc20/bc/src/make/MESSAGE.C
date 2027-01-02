/* target: ovr191 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* in 3.0: 185 at 0000 */
/* cc in 3.0: BC30 */
/* opts in 3.0: -K -d -b- */
/* MESSAGE.C: the messages of the Message window: storing, finding, showing and removing them.

   All messages lie one behind another in the pool "messages".  A record begins with a byte or a word:
	7, text		the file that the next messages are about; an empty text for none
	5, text		likewise the function, or the module when the linker runs
	3, group, text	the heading of a group ("Compiling ...", "Linking ..."); text is the file
	message		word: twice the number of the text, so that the low byte is even;
			word: the line; word: the line as it is now, after changes in the editor;
			word: the column; then the arguments as text, each with a 0 at its end
   The arguments are kept and not the finished line, because the format is in an overlay.  A message
   has always two texts, empty ones when it has fewer arguments: skipMessage() relies on that.
   7 and 5 are not lines of the window and do not count as messages.

   The index has eight bytes for each line of the window: the file, the function, the record and the
   group.  It is made when a line is wanted and thrown away when a message is added.

   When a file with messages is open in an editor window, trackedLines has the lines and columns of
   its messages; the editor keeps them right while text is put in and taken out. */
/* shared with bcc/src: the capitals and small letters matter for the place in _BSS, not for the public name */
#define CURRENT_FILE_POOL	current_file_poOl
#define ERROR_TOTAL	error_total
#define FUNCTION_NAME_TEXT	Function_name_teXt
#define CURRENT_FILE_NAME	Current_file_name
#define LOGICAL_COLUMN	logical_column
#include <dos.h>
#include "NAMES30.H"
#ifdef BC30
#include "MESSAGE.H"			/* first: the order in which it declares the variables is their order in _BSS */
#endif
#include "VERSION.H"
#include "RTL.H"
#include "DATA.H"
#include "MSG.H"
#include "IDEMAIN.H"
#include "IDE.H"
#include "HEAPPOOL.H"
#include "CATCH.H"
#include "FILENAME.H"
#include "LINKER.H"
#include "EVALUATE.H"
#include "MESSAGE.H"
#include "OPTIONS.H"
#include "SHOWVAL.H"
#ifdef BC30
#include "SHORTNAM.H"
#define messageFileName(name)	makeRelative(name)
#else
#define messageFileName(name)	fullPath(name, name)
#endif

#define TEXT(at)	((char far *)MK_FP(allMessages.segment, at))
#ifdef BC30
#define HUGE_TEXT(at)	TEXT(at)
#else
/* match: the same address; with (char huge *) the offset is worked out before the segment is pushed */
#define HUGE_TEXT(at)	((char far *)(char huge *)MK_FP(allMessages.segment, at))
#endif
#define BYTE(at)	(*(unsigned char far *)MK_FP(allMessages.segment, at))
#define WORD(at, field)	(*(unsigned far *)MK_FP(allMessages.segment, (at) + (field)))
#define INDEX(at, field)	(*(unsigned far *)MK_FP(messageIndex, (at) + (field)))
#define TRACK(at, field)	(*(unsigned far *)MK_FP(trackedLines, (at) + (field)))

#ifdef BC30
/* the file that a message is about: for the compiler a pointer, and the place of its segment, because the pool moves */
#define NO_FILE()	(MESSAGE_FILE = 0, MESSAGE_FILE_SEGMENT = 0)
#define FILE_AT(at)	(MESSAGE_FILE = TEXT(at), MESSAGE_FILE_SEGMENT = &allMessages.segment)
#define NUMBER_TEXT_10(value, to)	RTL_ITOA(value, to, 10)
#define NEAR_30		near
#else
#define NO_FILE()	(CURRENT_FILE_NAME = 0, CURRENT_FILE_POOL = 0)
#define FILE_AT(at)	(CURRENT_FILE_NAME = at, CURRENT_FILE_POOL = &allMessages.segment)
#define NUMBER_TEXT_10(value, to)	RTL_ITOA10(value, to)
#define NEAR_30		far
#endif

/* the records in the pool */
#define FILE_NAME	7
#define FUNCTION_NAME	5
#define HEADING		3

/* a message's record */
#define NUMBER_TWICE	0
#define LINE_AT_FIRST	2
#define LINE		4
#define COLUMN		6
#define ARGUMENTS	8

/* an entry of the index */
#define IN_FILE		0
#define IN_FUNCTION	2
#define RECORD_AT		4
#define GROUP		6
#define ENTRY_SIZE	8

/* an entry of trackedLines, which begins with a word, the number of entries */
#define NOW_COLUMN	0
#define NOW_LINE	2
#define OF_MESSAGE	4
#define TRACK_SIZE	6

#ifdef BC30
extern void RTL_ITOA(int value, char far *text, int base);
#else
extern void RTL_ITOA10(int value, char far *text);
#endif
#ifndef BC30
extern int ERROR_COUNT;
#endif

#ifdef BC30
#define TOO_MANY_MESSAGES	0xB6	/* the compiler's "Too many error or warning messages" */
#define FIRST_WARNING	0x142
extern unsigned char WARNING_ENABLED[];
extern char near *TEXT_POINTER;
extern int NESTED_BODIES;
extern char CPLUSPLUS, NESTED_BODY;
#elif defined(TC101)
#define TOO_MANY_MESSAGES	60	/* the compiler's "Too many error or warning messages" */
#else
#define TOO_MANY_MESSAGES	61	/* the compiler's "Too many error or warning messages" */
#endif

#ifdef BC30
unsigned far *MESSAGE_FILE_SEGMENT;
int countedLines;
unsigned WARNING_COUNT, ERROR_COUNT;	/* of the file that is compiled: the compiler's own */
int WARNINGS_OFF;
unsigned MESSAGE_LINE, MESSAGE_COLUMN;
char far *MESSAGE_FILE;
char far *MAIN_FILE;
char near *TEXT_AFTER_MESSAGE;	/* the compiler reads on there once a message is out, when not 0 */
unsigned linkLimitNumber;
pool allMessages;
unsigned messageIndex;
unsigned trackedLines;
int messagesFull;
char far *FUNCTION_NAME_TEXT;
char far *linkModule;
unsigned messageFile;
unsigned messageFunction;
unsigned messageGroup;
unsigned messageNumber;
unsigned messagePosition;
unsigned ERROR_TOTAL;
int DIAGNOSTIC_COUNT;
#else
/* ---- the variables, in the order in which they lie in _BSS: MESSAGE.H has what they are for */
unsigned messageIndex;
unsigned LOGICAL_LINE;
unsigned messageGroup;
unsigned trackedLines;
unsigned far *CURRENT_FILE_POOL;
unsigned messageNumber;
unsigned linkLimitNumber;
int messagesFull;
int DIAGNOSTIC_COUNT;
unsigned ERROR_TOTAL;
char far *FUNCTION_NAME_TEXT;
unsigned CURRENT_FILE_NAME;
unsigned unusedWordPlace;	/* not used */
int countedLines;
char far *linkModule;
unsigned messageFile;
unsigned messageFunction;
unsigned messagePosition;
pool allMessages;
unsigned LOGICAL_COLUMN;

#endif

#ifdef TC101
int firstWarning = 310, firstError = 9;
#elif defined(BC30)
int firstWarning = 322, firstError = 11;
#else
int firstWarning = 333, firstError = 10;
#endif

static void near skipText(void);
static void near skipMessage(void);

void far prepareMessageText(void)
{
	allMessages.next = allMessages.size = 0;
	allMessages.freed = 0;
	POOL_INIT(&allMessages.segment, 0);
}

/* reads the file and function names in front of the next message */
static void near skipNames(void)
{
	register int kind;

	for (;;) {
		if (messagePosition >= allMessages.next) break;
		kind = BYTE(messagePosition);
		if (kind == FILE_NAME) {
			++messagePosition;
			if (BYTE(messagePosition)) messageFile = messagePosition;
			else messageFile = 0;
			skipText();
		} else if (kind == FUNCTION_NAME) {
			++messagePosition;
			if (BYTE(messagePosition)) messageFunction = messagePosition;
			else messageFunction = 0;
			skipText();
		} else break;
	}
}

/* when the messages take more than LIMIT bytes: keeps the first ones that do not; 1 if any went */
int far trimMessageText(unsigned long limit)
{
	long total;
	int number, at, start;

	if (messagesFull) {
		messagesFull = 0;
		--countedLines;
	}
	number = 0;
	at = 0;
	total = 4;
	do {
		start = at;
		while (BYTE(at) == FILE_NAME || BYTE(at) == FUNCTION_NAME) {
			while (BYTE(at)) ++at;
			++at;
		}
		if (BYTE(at) == HEADING || BYTE(at) == 1) {	/* nothing here writes a record that begins with 1 */
			while (BYTE(at)) ++at;
			++at;
		} else {
			at += ARGUMENTS;
			while (BYTE(at)) ++at;
			++at;
			while (BYTE(at)) ++at;
			++at;
		}
		total += at - start + 10;
		if (total > limit) {
			allMessages.freed = 0;
			allMessages.next = start;
			countedLines = number;
			return 1;
		}
		++number;
	} while (number < countedLines);
	return 0;
}

static void near skipText(void)
{
	while (BYTE(messagePosition)) ++messagePosition;
	++messagePosition;
}

/* from one message or heading to the next */
static void near skipMessage(void)
{
	if (BYTE(messagePosition) == HEADING) {
		++messagePosition;
		++messagePosition;
		messageFile = messagePosition;
		skipText();
	} else {
		messagePosition += ARGUMENTS;
		skipText();
		skipText();
	}
	skipNames();
}

/* puts the lines and columns that the editor has changed into the messages */
void far refreshMovedLines(void)
{
	unsigned entry;
	int left, at, record;

	left = TRACK(0, 0);
	for (at = 2; left; at += TRACK_SIZE, --left) {
		entry = (TRACK(at, OF_MESSAGE) - 1) * ENTRY_SIZE;
		record = INDEX(entry, RECORD_AT);
#ifdef BC30	/* match: as an array the record is addressed anew for each of the two */
		((unsigned far *)TEXT(record))[LINE / 2] = TRACK(at, NOW_LINE);
		((unsigned far *)TEXT(record))[COLUMN / 2] = TRACK(at, NOW_COLUMN);
#else
		WORD(record, LINE) = TRACK(at, NOW_LINE);
		WORD(record, COLUMN) = TRACK(at, NOW_COLUMN);
#endif
	}
}

void far dropTracking(void)
{
	if (trackedLines) {
		refreshMovedLines();
		FREE_HANDLE_BLOCK(&trackedLines);
		trackedLines = 0;
	}
}

/* before new messages: throws away the index and, unless KEEP is set, all messages */
void far restartMessages(int keep)
{
	if (keep) {
		if (trackedLines) refreshMovedLines();
	} else {
		allMessages.next = 0;
		allMessages.freed = 0;
		countedLines = 0;
		messagesFull = 0;
	}
	if (trackedLines) FREE_HANDLE_BLOCK(&trackedLines);
	if (messageIndex) FREE_HANDLE_BLOCK(&messageIndex);
	trackedLines = 0;
	messageIndex = 0;
}

/* makes the index; returns the number of its entries */
int far indexMessageList(void)
{
	register int at;
	REGISTER_20 int entries;
	REGISTER_101 int i;
	int group, count;

	entries = 0;
	i = countedLines * ENTRY_SIZE;
	if (messageIndex) RESIZE_POOL_BLOCK(&messageIndex, i);
	else POOL_INIT(&messageIndex, i);
	at = 0;
	messageFile = 0;
	messageFunction = 0;
	messagePosition = 0;
	skipNames();
	group = 0;
	count = countedLines - messagesFull;
	for (i = 0; i < count; ++i, at += ENTRY_SIZE) {
		switch (BYTE(messagePosition)) {
		case HEADING:
			messageFile = messagePosition + 2;
			++entries;
			group = BYTE(messagePosition + 1);
		case FUNCTION_NAME:
		case FILE_NAME:
			break;
		default:
			++entries;
		}
		INDEX(at, IN_FILE) = messageFile;
		INDEX(at, IN_FUNCTION) = messageFunction;
		INDEX(at, RECORD_AT) = messagePosition;
		INDEX(at, GROUP) = group;
		skipMessage();
	}
	RESIZE_POOL_BLOCK(&messageIndex, entries * ENTRY_SIZE);
	return entries;
}

/* from message NUMBER, at which messagePosition is, to the next heading; returns its number */
static int NEAR_30 findHeading(int number)
{
	int count;

	count = countedLines - messagesFull;
	while (number < count) {
		if (BYTE(messagePosition) == HEADING) return number;
		skipMessage();
		++number;
	}
	return number;
}

/* removes the heading NUMBER, at which messagePosition is, and the messages under it */
static void NEAR_30 eraseGroup(register int number)
{
	int start, removed, count;

	count = countedLines - messagesFull;
	start = messagePosition;
	++number;
	skipMessage();
	removed = 1;
	while (number < count) {
		if (BYTE(messagePosition) == HEADING) break;
		skipMessage();
		++removed;
		++number;
	}
	if (number < count) RTL_MEMMOVE(TEXT(start), TEXT(messagePosition), allMessages.next - messagePosition);
	allMessages.freed = 0;
	allMessages.next = allMessages.next - (messagePosition - start);
	messagePosition = start;
	countedLines -= removed;
	messagesFull = 0;
}

/* removes the groups of kind GROUP about FILE, or all of the kind when FILE is 0; 1 if there were any */
int far forgetMessages(int group, char far *file)
{
	register int number, found;
#if defined(TC101) || defined(BC30)
	int count = countedLines - messagesFull;
#endif

	messagePosition = 0;
#ifdef BC30
	number = found = 0;
#else
	number = 0;
	found = 0;
#endif
	for (;; ++number, skipMessage()) {
		number = findHeading(number);
#if defined(TC101) || defined(BC30)
		if (number >= count) break;
#else
		if (countedLines - messagesFull <= number) break;
#endif
		if (BYTE(messagePosition + 1) != group) continue;
		if (!file || STRING_COMPARE(file, HUGE_TEXT(messagePosition + 2)) == 0) {
			eraseGroup(number);
			found = 1;
		}
	}
	return found;
}

/* removes line NUMBER of the window; with a heading, its messages too.  0 when there is no such line */
int far eraseMessage(REGISTER_20 int number)
{
	int entry;
	REGISTER_101 int start;

	if (messagesFull && number == countedLines) {
		messagesFull = 0;
		return 1;
	}
	if (number > countedLines) return 0;
	if (!messageIndex) indexMessageList();
	entry = (number - 1) * ENTRY_SIZE;
	messagePosition = INDEX(entry, RECORD_AT);
	if (BYTE(messagePosition) == HEADING) eraseGroup(number - 1);
	else {
		start = messagePosition;
		if (countedLines - messagesFull > number) {
			skipMessage();
			RTL_MEMMOVE(TEXT(start), TEXT(messagePosition), allMessages.next - messagePosition);
		}
		allMessages.freed = 0;
		allMessages.next = allMessages.next - (messagePosition - start);
		messagePosition = start;
		--countedLines;
	}
	return 1;
}

/* FILE comes into an editor window: collects the lines of its messages in trackedLines, so that the
   editor can keep them right.  Returns their number */
int far followLines(char far *file)
{
	int same, found;
	unsigned record, count;
	register unsigned i, at;

	count = countedLines - messagesFull;
	i = countedLines * TRACK_SIZE + 2;
	if (!trackedLines) POOL_INIT(&trackedLines, i);
	else {
		refreshMovedLines();
		RESIZE_POOL_BLOCK(&trackedLines, i);
	}
	same = 0;
	at = 2;
	found = 0;
	messagePosition = 0;
	for (i = 0; i < count; ++i) {
		skipNames();
		if (messageFile) {
			if (STRING_COMPARE(file, TEXT(messageFile)) == 0) same = 1;
			else same = 0;
		} else same = 0;
		if (BYTE(messagePosition) == HEADING) {
			++messagePosition;
			++messagePosition;
			messageFile = messagePosition;
			skipText();
		} else {
			record = messagePosition;
			messagePosition += ARGUMENTS;
			if (same) {
				TRACK(at, NOW_COLUMN) = WORD(record, COLUMN);
				TRACK(at, NOW_LINE) = WORD(record, LINE);
				TRACK(at, OF_MESSAGE) = i + 1;
				at += TRACK_SIZE;
				++found;
			}
			skipText();
			skipText();
		}
	}
	TRACK(0, 0) = found;
	return found;
}

/* writes line NUMBER of the window into TOKEN_TEXT_BUFFER, and its place into messageGroup, messageNumber,
   LOGICAL_LINE, LOGICAL_COLUMN and CURRENT_FILE_NAME.  In a format, %f is the file and %n the line;
   every other argument is a text already */
int far writeMessageAsText(unsigned number)
{
	register char near *to;
	unsigned record;
	REGISTER_20 unsigned argument;
	char far *format;
	REGISTER_101 unsigned entry;

	if (number > countedLines) return NO_MESSAGE;
	NO_FILE();
	if (messagesFull && number == countedLines) {
		STRING_COPY(TOKEN_TEXT_BUFFER, "** Too Many Messages **");
		return A_MESSAGE;
	}
	if (!messageIndex) indexMessageList();
	entry = (number - 1) * ENTRY_SIZE;
	messagePosition = INDEX(entry, RECORD_AT);
	messageFunction = INDEX(entry, IN_FUNCTION);
	messageFile = INDEX(entry, IN_FILE);
	messageGroup = INDEX(entry, GROUP);
	if (BYTE(messagePosition) == HEADING) {
		messagePosition += 2;
		STRING_COPY(TOKEN_TEXT_BUFFER, groupTitle(messageGroup));
		STRING_APPEND(TOKEN_TEXT_BUFFER, " ");
		STRING_APPEND(TOKEN_TEXT_BUFFER, TEXT(messagePosition));
		STRING_APPEND(TOKEN_TEXT_BUFFER, ":");
		if (messageGroup == COMPILING_GROUP) {
			FILE_AT(messagePosition);
		}
		return A_HEADING;
	}
	record = messagePosition;
	messageNumber = WORD(record, NUMBER_TWICE) >> 1;
	format = formatOfMessage(messageGroup, messageNumber);
	CURRENT_LINE = LOGICAL_LINE = WORD(record, LINE_AT_FIRST);
	LOGICAL_COLUMN = WORD(record, COLUMN);
	argument = record + ARGUMENTS;
	TOKEN_TEXT_BUFFER[0] = 0;
	to = TOKEN_TEXT_BUFFER;
	while (*format) {
		if (*format == '%') {
			++format;
			if (*format == 'f') {
				if (messageFile) {
					STRING_COPY(to, TEXT(messageFile));
					to += STRING_LENGTH(to);
				}
			} else if (*format == 'n') {
				if (CURRENT_LINE) {
					NUMBER_TEXT_10(CURRENT_LINE, to);
					to += STRING_LENGTH(to);
				}
			} else {
				while (BYTE(argument)) {
					*to = BYTE(argument);
					++argument;
					++to;
				}
				++argument;
#ifndef TC101
				if (*format == 'l' && format[1] == 'd') ++format;
#endif
			}
		} else *to++ = *format;
		++format;
	}
	*to = 0;
	if (messageGroup == COMPILING_GROUP) {
		if (messageFunction) {
			STRING_COPY(to, " in function ");
			STRING_APPEND(to, TEXT(messageFunction));
		}
	} else if (messageGroup == LINKING_GROUP) {
		if (messageFunction) {
			STRING_COPY(to, " in module ");
			STRING_APPEND(to, TEXT(messageFunction));
		}
	}
	if (messageFile) {
		FILE_AT(messageFile);
	}
	return A_MESSAGE;
}

/* like writeMessageAsText(), but only the file, the group and the number */
int far lookUpMessage(unsigned number)
{
	unsigned record;
	register unsigned entry;

	if (number > countedLines) return NO_MESSAGE;
	NO_FILE();
	if (messagesFull && number == countedLines) return A_MESSAGE;
	if (!messageIndex) indexMessageList();
	entry = (number - 1) * ENTRY_SIZE;
	messagePosition = INDEX(entry, RECORD_AT);
	messageFile = INDEX(entry, IN_FILE);
	messageGroup = INDEX(entry, GROUP);
	if (BYTE(messagePosition) == HEADING) {
		messagePosition += 2;
		if (messageGroup == COMPILING_GROUP) {
			FILE_AT(messagePosition);
		}
		return A_HEADING;
	} else {
		record = messagePosition;
		messageNumber = WORD(record, NUMBER_TWICE) >> 1;
		if (messageFile) {
			FILE_AT(messageFile);
		}
		return A_MESSAGE;
	}
}

/* the room that VALUE needs as a decimal number */
static int near digits(unsigned value)
{
	if (value > 9999) return 5;
	else if (value > 999) return 4;
	else if (value > 99) return 3;
	else if (value > 9) return 2;
	else return 1;
}

/* writes VALUE as two hexadecimal digits */
static void near putTwoDigits(unsigned value, char far *to)
{
	unsigned digit;

	digit = value >> 4 & 15;
	*to = digit > 9 ? digit + 'a' - 10 : digit + '0';
	++to;
	value &= 15;
	*to = value > 9 ? value + 'a' - 10 : value + '0';
	++to;
	*to = 0;
}

/* begins a group, for example for the compilation of the file TEXT, and removes the old one for it.
   0 when there is no room */
int far addHeader(int group, char far *text)
{
	register unsigned at;
	register int length;

	if (messagesFull) return 0;
	if (!text) text = "";
	restartMessages(1);
	forgetMessages(group, text);
	length = STRING_LENGTH(text) + 3;
	if ((long)allMessages.next + length > 0xFFFFL) {
		messagesFull = 1;
		++countedLines;
		return 0;
	}
	at = POOL_ALLOC(&allMessages.segment, length);
	BYTE(at) = HEADING;
	++at;
	BYTE(at) = group;
	++at;
	messageFile = at;
	messageFunction = 0;
	messageGroup = group;
	STRING_COPY(TEXT(at), text);
	++countedLines;
	return 1;
}

/* the next argument, of the type given */
#define NEXT(type)	(*((type far *)arguments)++)

/* stores message NUMBER of the present group.  ARGUMENTS are those of a printf */
#ifdef BC30
#define LEAVE	goto leave
#else
#define LEAVE	return
#endif

void far putMessage(char far *arguments, unsigned number, char far *function, unsigned line, unsigned column)
{
	int left, newFile, newFunction;
	char far *first;
	unsigned record;
	unsigned char far *format;
	char far *place;
	unsigned char far *start;
	char file[PATH_SIZE];
	register unsigned at;
	register int length;

	length = ARGUMENTS + 2;		/* the record and the ends of its two texts */
	newFile = 0;
	newFunction = 0;
	if (JOB == EVALUATE_JOB) expressionError(arguments, number);
	if (messagesFull) LEAVE;
#ifdef BC30
	if (MESSAGE_FILE) {
		STRING_COPY(file, MK_FP(*MESSAGE_FILE_SEGMENT, FP_OFF(MESSAGE_FILE)));
#else
	if (CURRENT_FILE_NAME) {
		STRING_COPY(file, MK_FP(*CURRENT_FILE_POOL, CURRENT_FILE_NAME));
#endif
		messageFileName(file);
	} else file[0] = 0;
	if (!messageFile || STRING_COMPARE(file, TEXT(messageFile))) {
		length = STRING_LENGTH(file) + length + 2;
		newFile = 1;
	}
	if (function) {
		place = function;
		(void)0;			/* match: without it the compiler of 1.01 joins this assignment with the next one */
	} else if (linkModule) place = linkModule;
	else place = "";
	if (!messageFunction || STRING_COMPARE(place, TEXT(messageFunction))) {
		length = STRING_LENGTH(place) + length + 2;
		newFunction = 1;
	}

	/* first only the length */
	first = arguments;
	format = formatOfMessage(messageGroup, number);
	start = format;
	while (*format) {
		if (*format != '%') {
			++format;
			continue;
		}
		++format;
		switch (*format) {
		case 's':
			length = length + STRING_LENGTH(NEXT(char far *));
			break;
		case 'c':
			if (NEXT(int)) ++length;
			break;
		case 'd':
			length += digits(NEXT(int));
			break;
		case 'l':
			if (format[1] != 'd') break;
			length += digits((unsigned)NEXT(long));
			++format;
			break;
		case 'x':
			length += 2;
		}
		++format;
	}
	arguments = first;
	format = start;
	if ((long)allMessages.next + length > 0xFFF0L) {
		messagesFull = 1;
		++countedLines;
		LEAVE;
	}

	at = POOL_ALLOC(&allMessages.segment, length);
	if (newFile) {
		BYTE(at) = FILE_NAME;
		++at;
		messageFile = at;
		STRING_COPY(TEXT(at), file);
		at += STRING_LENGTH(TEXT(at)) + 1;
	}
	if (newFunction) {
		BYTE(at) = FUNCTION_NAME;
		++at;
		messageFunction = at;
		STRING_COPY(TEXT(at), place);
		at += STRING_LENGTH(TEXT(at)) + 1;
	}
	record = at;
	WORD(record, NUMBER_TWICE) = number << 1;
	WORD(record, LINE_AT_FIRST) = line;
	WORD(record, LINE) = line;
	WORD(record, COLUMN) = column;
	at += ARGUMENTS;
	left = 2;
	while (*format) {
		if (*format != '%') {
			++format;
			continue;
		}
		++format;
		switch (*format) {
		case 's':
			STRING_COPY(TEXT(at), NEXT(char far *));
			at += STRING_LENGTH(TEXT(at)) + 1;
			--left;
			break;
		case 'c':
#ifdef BC30
			if ((_AL = NEXT(int), BYTE(at++) = _AL) != 0) {		/* match: the character is there before its place */
#else
			if ((BYTE(at++) = NEXT(int)) != 0) {
#endif
				BYTE(at) = 0;
				++at;
			}
			--left;
			break;
		case 'd':
			NUMBER_TEXT_10(NEXT(int), TEXT(at));
			at += STRING_LENGTH(TEXT(at)) + 1;
			--left;
			break;
		case 'l':
			if (format[1] != 'd') break;
			NUMBER_TEXT_10((int)NEXT(long), TEXT(at));
			++format;
			at += STRING_LENGTH(TEXT(at)) + 1;
			--left;
			break;
		case 'x':
			putTwoDigits(NEXT(int), TEXT(at));
			at += 3;
			--left;
			break;
		}
		++format;
	}
	while (left--) {
		BYTE(at) = 0;
		++at;
	}
	++countedLines;
#ifdef BC30
leave:
	if (TEXT_AFTER_MESSAGE) {
		TEXT_POINTER = TEXT_AFTER_MESSAGE;
		TEXT_AFTER_MESSAGE = 0;
	}
#endif
}

/* 1 when there are as many errors or warnings as the options allow; then a message says so */
int far checkErrors(char far *arguments)
{
	if (OPTION_ERROR_LIMIT && OPTION_ERROR_LIMIT <= (int)ERROR_TOTAL
	 || OPTION_WARNING_LIMIT && OPTION_WARNING_LIMIT <= DIAGNOSTIC_COUNT - (int)ERROR_TOTAL) {
		++ERROR_TOTAL;
		++DIAGNOSTIC_COUNT;
		putMessage(arguments, JOB == LINK_JOB ? linkLimitNumber : TOO_MANY_MESSAGES, FUNCTION_NAME_TEXT, LOGICAL_LINE, LOGICAL_COLUMN);
		return 1;
	}
	return 0;
}

/* The compiler's and the linker's error functions.  In BCC.EXE they print (../../bcc/src/diag) */

void far cdecl REPORT_FATAL(int error, ...)
{
	char far *arguments;

	arguments = (char far *)&error + sizeof(error);
	putMessage(arguments, error, FUNCTION_NAME_TEXT, LOGICAL_LINE, LOGICAL_COLUMN);
#ifdef BC30
	++ERROR_COUNT;
	++WARNING_COUNT;
#endif
	++ERROR_TOTAL;
	++DIAGNOSTIC_COUNT;
	STOP_COMPILING(0);
	LONG_JUMP(ERROR_JUMP_BUFFER, 2);
}

void far cdecl REPORT_ERROR(int error, ...)
{
	char far *arguments;

	arguments = (char far *)&error + sizeof(error);
	putMessage(arguments, error, FUNCTION_NAME_TEXT, LOGICAL_LINE, LOGICAL_COLUMN);
	++ERROR_COUNT;
#ifdef BC30
	++WARNING_COUNT;
#endif
	++ERROR_TOTAL;
	++DIAGNOSTIC_COUNT;
	STOP_COMPILING(0);
	if (checkErrors(arguments)) LONG_JUMP(ERROR_JUMP_BUFFER, 2);
#ifdef BC30
	if (NESTED_BODIES && CPLUSPLUS) NESTED_BODY = 1;
#endif
}

#ifdef BC30
/* warningsOn has three values in 3.0: 0 for none, 1 for the chosen ones, 2 for all */
#undef REPORT_WARNING
void far cdecl REPORT_WARNING(unsigned error, ...)
{
	char far *arguments;
	register int number = error;

	if (!warningsOn) return;
	if (JOB != LINK_JOB && (!WARNING_ENABLED[number - FIRST_WARNING] && warningsOn != 2 || WARNINGS_OFF)) {
		if (TEXT_AFTER_MESSAGE) {
			TEXT_POINTER = TEXT_AFTER_MESSAGE;
			TEXT_AFTER_MESSAGE = 0;
			return;
		}
		return;
	}
	arguments = (char far *)&error + sizeof(error);
	putMessage(arguments, number, FUNCTION_NAME_TEXT, LOGICAL_LINE, LOGICAL_COLUMN);
	++WARNING_COUNT;
	++DIAGNOSTIC_COUNT;
	STOP_COMPILING(0);
	if (checkErrors(arguments)) LONG_JUMP(ERROR_JUMP_BUFFER, 2);
}
#else
void far cdecl ADD_WARNING_LINE(unsigned error, ...)
{
	char far *arguments;
	register unsigned number = error;

	if (!warningsOn) return;
	if (JOB != LINK_JOB && !WARNING_ENABLED_TABLE[number]) return;
	arguments = (char far *)&error + sizeof(error);
	putMessage(arguments, number, FUNCTION_NAME_TEXT, LOGICAL_LINE, LOGICAL_COLUMN);
	++DIAGNOSTIC_COUNT;
	STOP_COMPILING(0);
	if (checkErrors(arguments)) LONG_JUMP(ERROR_JUMP_BUFFER, 2);
}
#endif

/* a file is compiled: the heading "Compiling" and its name */
void far SHOW_FILE_IN_MESSAGES(char far *file)
{
	char name[PATH_SIZE];

	STRING_COPY(name, file);
#ifndef BC30
	if (*file)
#endif
		messageFileName(name);
	addHeader(COMPILING_GROUP, name);
}

/* the linker begins with another module: for its messages and for the status window */
void far showLinkModule(char far *module, int ask)
{
	messageFunction = 0;
	linkModule = module;
	STATUS_FILE_CHANGED = 1;
	STOP_COMPILING(ask);
}

/* the linker begins: the heading "Linking" and the name of the program */
void far beginLinkerMessages(void)
{
	char name[PATH_SIZE];

	LOGICAL_LINE = 0;
	LOGICAL_COLUMN = 0;
	ERROR_TOTAL = 0;
	DIAGNOSTIC_COUNT = 0;
	linkedProgram(name);
	addHeader(LINKING_GROUP, name);
}
