/* tprof: ovr086 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr095 */
/* tprofw bc30: seg013_087A */
/* ADDRTEXT.C: reads the places in the program that the user types: a line of the source, a name, or these with a module,
   and with a file of it, before them: "module#line", "module#file#line", "module#name" and "function#name". A dot does the
   same as #.

   Turbo Debugger has whole expressions in this place. What is left of its parsers are the two tests for characters of names and
   the assembler's words, which nothing uses here */
#include "ADDRTEXT.H"
#include "CLASSES.H"
#include "MESSAGES.H"
#include "MODWIN.H"
#include "PROGRAM.H"
#include "STRINGS.H"
#include "TEXTS.H"
#include "TYPES.H"

/* what scanNextWord() finds */
#define TK_NUMBER	0		/* tokenNumber */
#define TK_NAME		1		/* spelledWord */
#define TK_OPERATOR	2		/* operatorNumber: its place in operators[] */
#define TK_END		3
#define TK_UNKNOWN	4

#define OP_LINE		0		/* # */
#define OP_DOT		1
#define OP_COLONS	2

/* placeError: errors[] has its text at FIRST_ERROR and further */
#define ERROR_NONE	-1
#define ERROR_SILENT	-2		/* CLASSES.C sets it, as an int; becomes ERROR_AMBIGUOUS */
#define ERROR_SYNTAX	0		/* "Syntax error in symbol %s" */
#define ERROR_NOT_FOUND	1		/* "Symbol not found" */
#define ERROR_AMBIGUOUS	2		/* "Ambiguous symbol name" */
#define ERROR_MODULE	3		/* "Bad module name %s". No function sets it */
#define ERROR_LINE	4		/* "Bad line number %s" */
#define ERROR_NOT_CODE	5		/* "Not a code address" */
#define ERROR_END	6		/* "Premature end of string in %s" */
#define FIRST_ERROR	30

typedef struct {
	address at;
	int unused;
	int type;			/* -1: not found; 0: only an address */
} namedPlace;
typedef int (far *tokenReader)(void);

/* FINDNAME.C has it. EXPR.H, which declares it, is of the big parser: tokenNumber and other names are something else there */
int far pascal isSubroutine(int kind);

/* the words of the assembler; nothing uses them */
char *sizeNames[] = {
	"st", byteText, wordText, dwordText, qwordText, tbyteText, "fword", pwordText, nearText, farWord, ptrWord, "$", "offset", "seg", 0
};
static char *operators[3] = { "#", ".", "::" };
char dotWillDo = 1;			/* a name may begin with a dot. Nothing changes it */

namedPlace foundPlace;
sourcePlace usualPlace;
char placeError;
char *exprText;				/* what comes next */
char *textOfToken;
int kindOfToken;
int operatorNumber;
char spelledWord[64];
int tokenNumber;

/* 1 when a name can begin with C, in the language of the chosen module */
int far pascal isNameStart(char c)
{
	int ok;

	ok = isLetter(c);
	if (!ok) {
		if (language == LANGUAGE_C || language == LANGUAGE_PASCAL)
			ok = c == '_';
		else if (language == LANGUAGE_ASM)
			ok = c == '_' || dotWillDo && c == '.' || c == '$' || c == '@' || c == '?';
	}
	return ok;
}

/* 1 when it can go on with C */
int far pascal isNameCharacter(char c)
{
	int ok;

	ok = c == '_' || isLetter(c) || isDigit(c);
	if (!ok) {
		if (language == LANGUAGE_ASM)
			ok = c == '$' || c == '@';
	}
	return ok;
}

/* changes NAME to how the symbols are written: cut, and in small letters or capitals */
static void near pascal adaptCase(char *name)
{
	if (nameLength && strlen(name) > nameLength)
		name[nameLength] = 0;
	if (nameCase == CASE_SMALL)
		lowerCase(name);
	else if (nameCase == CASE_CAPITALS)
		toCapitals(name);
}

/* reads the next word, number or sign at exprText: TK_, also in kindOfToken.
   bug (read, not run): a name that is longer than spelledWord[] is written over the variables behind it */
int far scanNextWord(void)
{
	int c;

	textOfToken = exprText = passBlanks(exprText);
	if ((c = *exprText) == 0)
		return kindOfToken = TK_END;
	if (isDigit(c)) {
		int n = 0;

		while (c) {
			if (!isDigit(c))
				break;
			n *= 10;
			n += c - '0';
			c = *++exprText;
		}
		tokenNumber = n;
		return kindOfToken = TK_NUMBER;
	}
	if (isNameStart(c)) {
		char *to = spelledWord;

#ifdef BC30
		for (;;) {
			*to++ = c;
			if (!isNameCharacter(c = *++exprText))
				break;
		}
#else
		do {
			*to++ = c;
		} while (isNameCharacter(c = *++exprText));
#endif
		*to = 0;
		adaptCase(to = spelledWord);
		return kindOfToken = TK_NAME;
	} else {
		char **op;
		char *p;
		char *s;

		for (op = operators; op < operators + 3; op++) {
			p = *op;
			for (s = exprText; *p && *p == *s++; p++)
				;
			if (!*p) {
				exprText = s;
				operatorNumber = op - operators;
				return kindOfToken = TK_OPERATOR;
			}
		}
	}
	return kindOfToken = TK_UNKNOWN;
}

/* looks for the name that was read, first in MODULE, unless that is 0 */
static void near pascal lookName(int module, namedPlace *p)
{
	int old = chosenModule;

	if (module)
		assumeModuleNumber(module);
	if ((p->type = findSymbolAnywhere(&p->at, spelledWord)) == -1)
		placeError = ERROR_NOT_FOUND;
	if (module)
		switchToModule(old);
}

/* a # or a dot, and a name behind it: looks for that. 0 when there is none */
static int near pascal nameFollows(int module, namedPlace *p, tokenReader next)
{
	if (*exprText == '#' || *exprText == '.') {
		exprText++;
		next();
		if (kindOfToken == TK_NAME)
			lookName(module, p);
		else
			placeError = ERROR_NOT_FOUND;
		return 1;
	}
	return 0;
}

/* the name is that of a module: P gets it, and the file, if one is named; what follows is the next token. 0 when it is none */
static int near pascal moduleFollows(sourcePlace *p, tokenReader next)
{
	unsigned n;
#ifdef BC30
	register int unused;		/* match: nothing uses it, but it keeps a register, so P stays in memory */
#endif

#ifdef BC30
	if (kindOfToken != TK_NAME)
		return 0;
	n = moduleNamed(spelledWord);
	if (n) {
#else
	if (kindOfToken == TK_NAME && (n = moduleNamed(spelledWord)) != 0) {
#endif
		p->module = n;
		p->file = 0;
		p->line = 1;
		if (*exprText == '#' || *exprText == '.') {
			n = 0;
			textOfToken = ++exprText;
			while (*exprText && *exprText != '#' && n < sizeof(spelledWord) - 1) {
				spelledWord[n] = *exprText;
				exprText++;
				n++;
			}
			spelledWord[n] = 0;
			exprText++;
			if ((n = whichFile(spelledWord, p->module)) != 0)
				p->file = n - 1;
			else
				exprText = textOfToken;		/* so it is the line or a name */
			next();
		} else
			placeError = ERROR_NOT_FOUND;
		return 1;
	}
	return 0;
}

/* P is a function, or an address: names in it may follow */
static void near pascal goInto(namedPlace *p, int module, tokenReader next)
{
	sourcePlace from;

	while (placeError == ERROR_NONE) {
		from.module = module;
		if (p->type) {
			int kind = typeKind(p->type);

			if (isLabelKind(kind)) {
				PLACE_OF(&p->at, &from);
				break;
			}
			if (isSubroutine(kind)) {
				PLACE_OF(&p->at, &from);
				if (!nameFollows(module, p, next))
					break;
				continue;
			}
		}
		placeError = ERROR_NOT_CODE;
	}
}

/* a whole place, whose first token has been read. 0 when it is wrong */
static int near pascal parsePlace(tokenReader next, namedPlace *p)
{
	sourcePlace from = usualPlace;
	int done = 0;

	if (kindOfToken != TK_OPERATOR) {
		lookName(from.module, p);
		if (placeError == ERROR_NONE) {
			done = 1;
			goInto(p, from.module, next);
		} else
			placeError = ERROR_NONE;
	} else
		next();
	if (!done) {
		if (moduleFollows(&from, next))
			p->at.segment = p->at.offset = 0;
		if (placeError == ERROR_NONE)
			switch (kindOfToken) {
			case TK_NUMBER:
				from.line = tokenNumber;
				if (!POSITION_OF(&p->at, &from))
					placeError = ERROR_LINE;
				if (nameFollows(from.module, p, next))
					break;
				return 1;
			case TK_NAME:
				lookName(from.module, p);
				goInto(p, from.module, next);
				break;
			default:
				placeError = ERROR_SYNTAX;
			}
	}
	if (placeError == ERROR_NONE)
		return 1;
	return 0;
}

/* the same, but only for lines */
static int near pascal parseLine(tokenReader next, namedPlace *p)
{
	sourcePlace from = usualPlace;

	if (kindOfToken == TK_OPERATOR)
		next();
	if (moduleFollows(&from, next))
		p->at.segment = p->at.offset = 0;
	if (placeError == ERROR_NONE)
		switch (kindOfToken) {
		case TK_NUMBER:
			from.line = tokenNumber;
			if (!POSITION_OF(&p->at, &from))
				placeError = ERROR_LINE;
			break;
		default:
			placeError = ERROR_SYNTAX;
		}
	return placeError == ERROR_NONE ? 1 : 0;
}

/* a number or a name alone belongs to MODULE, or with 0 to what the Module window shows */
static void near startIn(int module)
{
	window *w;

	if (!module && (w = findKind(W_MODULE)) != 0)
		shownPlace(w, &usualPlace);
	else {
		usualPlace.module = module;
		usualPlace.file = 0;
		usualPlace.line = 1;
	}
}

int far pascal evaluateLocation(char *text, int module, address *to, char complain)
{
	char name[82];
	namedPlace *p = &foundPlace;

	p->at.segment = p->at.offset = 0;
	placeError = ERROR_NONE;
	startIn(module);
	exprText = text;
	scanNextWord();
	switch (kindOfToken) {
	case TK_END:
		placeError = ERROR_END;
		break;
	case TK_NAME:
	case TK_OPERATOR:
		parsePlace(scanNextWord, p);
		break;
#ifdef BC30
	case TK_NUMBER:				/* a number alone is an offset in the segment that the program runs in */
		p->at.segment = regsOfDebuggee.cs;
		p->at.offset = tokenNumber;
		break;
#endif
	default:
		placeError = ERROR_SYNTAX;
	}
	if (placeError == ERROR_NONE) {
		*to = p->at;
		switch (nameAddress(to, name, NAME_ANY)) {
		case NAME_GLOBAL:
			return NAME_GLOBAL;
		case NAME_IN_MODULE:
			return NAME_IN_MODULE;
		case NAME_LINE:
			return NAME_LINE;
		default:
#ifdef BC30
			return NAME_ADDRESS;
#else
			placeError = ERROR_SYNTAX;
#endif
		}
	}
	if (complain) {
		if (placeError == ERROR_SILENT)
			placeError = ERROR_AMBIGUOUS;
		showMessage(&errors[placeError + FIRST_ERROR], text);
	}
	return 0;
}

int far pascal evaluateCodeLine(char *text, int module, address *to)
{
	namedPlace *p = &foundPlace;

	placeError = ERROR_NONE;
	startIn(module);
	exprText = text;
	scanNextWord();
	switch (kindOfToken) {
	case TK_END:
		placeError = ERROR_END;
		break;
	case TK_NAME:
	case TK_OPERATOR:
		parseLine(scanNextWord, p);
		break;
	default:
		placeError = ERROR_SYNTAX;
	}
	if (placeError == ERROR_NONE) {
		*to = p->at;
		return NAME_LINE;
	}
	return 0;
}

int far getHex(char *text)
{
	int n = 0;
	int digit;

	while (*text) {
		digit = hexValue(*text++);
		if (!isHexValue(digit))
			return 0;
		n = (n << 4) + digit;
	}
	return n;
}

/* the name of a class has been read. Without a static member of it the tokens stay as they were */
int far pascal tryQualifiedName(int class, address *to, int *flags)
{
	char *start;
	int type = 0;

	start = textOfToken;
	scanNextWord();
	if (kindOfToken == TK_OPERATOR && (language == LANGUAGE_PASCAL && operatorNumber == OP_DOT || operatorNumber == OP_COLONS)) {
		scanNextWord();
		if (kindOfToken == TK_NAME) {
			type = staticInClass(class, spelledWord, &to->offset);
			placeStaticMember(memberAt(to->offset), to);
		}
	}
	if (!type) {
		exprText = start;
		scanNextWord();
		type = -1;
	}
	return type;
}

void far foundTwoNames(void)
{
	placeError = ERROR_AMBIGUOUS;
}
