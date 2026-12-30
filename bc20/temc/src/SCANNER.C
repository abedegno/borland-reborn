/* SCANNER.C: splits the script into tokens. It knows more than a script needs, such as numbers
 * with a fraction and an exponent. */
/* opts: -mc -N -d -K -O -Z -G -y */
/* opts101: -mc -d -K -O -Z -G */
#include <string.h>
#include <dos.h>
#include "TEMC.H"

/* In 1.01, scan() keeps the segment of the text in ES, and stores only the offset of its p. */
#ifdef TC101
#define ENDTOKEN(p)	*(char _es **)&tokenEndPos = p
#else
#define ENDTOKEN(p)	tokenEndPos = p
#endif

/* the classes of characters; scan() compares them, so their order matters */
#define C_LETTER	0
#define C_DIGIT		1
#define C_OPERATOR	2
#define C_PUNCTUATOR	3
#define C_BLANK		4
#define C_OTHER		5
#define C_QUOTE		6
#define C_NEWLINE	7
#define C_EOF		8

char letters[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_";
char digits[] = "0123456789";
#ifdef TC101
char operators[] = "+-*/%|!^&<=>:.";
#else
char operators[] = "+-*/%|!^&<=>:.@\\";
#endif
char punctuators[] = "([{}]);,?";
char blanks[] = " \t";
char quotes[] = "'\"";
char newLine = '\n';
char endOfFile = CTRL_Z;

/* match: BCC places these by a hash of the name, so the names keep the order of the original's
 * data. configName and scriptPath are among the scanner's own, and so were defined here. */
char *tokenPos;
char *acceptedUpTo;
int unusedSetting;
int tokensAhead;
int spare;			/* not used */
char *configName;
int lineNo;
char *scriptPath;
char *tokenEndPos;
char *thisLine;
char *acceptedStart;
char charClass[256];		/* class of each character */

/* Fills charClass. */
void initScanner(void)
{
	char *p;

	memset(charClass, C_OTHER, sizeof charClass);
	for (p = letters; *p; p++)
		charClass[*p] = C_LETTER;
	for (p = digits; *p; p++)
		charClass[*p] = C_DIGIT;
	for (p = operators; *p; p++)
		charClass[*p] = C_OPERATOR;
	for (p = punctuators; *p; p++)
		charClass[*p] = C_PUNCTUATOR;
	for (p = blanks; *p; p++)
		charClass[*p] = C_BLANK;
	for (p = quotes; *p; p++)
		charClass[*p] = C_QUOTE;
	charClass[newLine] = C_NEWLINE;
	charClass[endOfFile] = C_EOF;
}

/* Reads the next token after tokenEndPos. Puts tokenPos at its start and tokenEndPos after its
 * end, and returns its kind (T_, in TEMC.H). A run of operator characters is one token; the
 * parser cuts it up (see lookupPrefix()).
 * bug: lines inside a comment are not counted, so after one that takes n more lines, all line
 * numbers in messages are n too low. */
int scan(void)
{
#ifdef TC101
	register char _es *p;
#else
	char *p;
#endif
	int c;

#ifdef TC101
	p = (char _es *)tokenEndPos;
	_ES = FP_SEG(tokenEndPos);
#else
	p = tokenEndPos;
#endif
	for (;;) {
		switch (charClass[*p]) {
		case C_LETTER:
			tokenPos = p;
			while (charClass[*++p] <= C_DIGIT)
				;
			ENDTOKEN(p);
			return T_NAME;
		case C_DIGIT:
			tokenPos = p;
			/* bug: actNumber() reads the token with atoi(), which makes 0 of "0x10" and 1 of
			 * "1.5" */
			if (*p == '0' && p[1] == 'x') {
				p++;
				goto hex;
			}
			while (charClass[*++p] == C_DIGIT)
				;
			if (*p == '.') {
fraction:
				while (charClass[*++p] == C_DIGIT)
					;
			}
			if (*p == 'E' || *p == 'e') {
				if (p[1] == '-' || p[1] == '+')
					p++;
				if (charClass[p[1]] != C_DIGIT) {
					ENDTOKEN(p);
					return T_BADNUMBER;
				}
				while (charClass[*++p] == C_DIGIT)
					;
			}
			ENDTOKEN(p);
			return T_NUMBER;
hex:
			do {
				while (charClass[*++p] == C_DIGIT)
					;
			} while ((c = *p | 0x20) >= 'a' && c <= 'f');
			if (c > 'f' && c <= 'z') {
				ENDTOKEN(p);
				return T_BADNUMBER;
			}
			ENDTOKEN(p);
			return T_NUMBER;
		case C_OPERATOR:
			tokenPos = p;
			if (*p == '/' && p[1] == '*')
				goto comment;
			if (*tokenPos == '.' && charClass[p[1]] == C_DIGIT)
				goto fraction;
			while (charClass[*++p] == C_OPERATOR)
				;
			ENDTOKEN(p);
			return T_OPERATOR;
comment:
			/* bug: when the text ends right after a '*', the step past that '*' is also a step
			 * past the Ctrl-Z, and the search goes on in the memory after the text */
			p++;
			do {
				p++;
				while (*p != '*') {
					if (*++p == CTRL_Z) {
						ENDTOKEN(p);
						return T_OPENCOMMENT;
					}
				}
			} while (p[1] != '/');
			p += 2;
			break;
		case C_PUNCTUATOR:
			tokenPos = p;
			p++;
			ENDTOKEN(p);
			return T_PUNCTUATOR;
		case C_BLANK:
			while (charClass[*++p] == C_BLANK)
				;
			break;
		case C_OTHER:
			tokenPos = p;
			while (charClass[*++p] == C_OTHER)
				;
			ENDTOKEN(p);
			return T_UNKNOWN;
		case C_QUOTE:
			tokenPos = p;
			/* bug: a quote after a backslash never closes the string, so one that ends in \\
			 * is not closed */
			do {
				while (charClass[*++p] < C_QUOTE)
					;
				if (charClass[*p] > C_QUOTE) {
					ENDTOKEN(p);
					return T_OPENSTRING;
				}
			} while (*p != *tokenPos || p[-1] == '\\');
			p++;
			ENDTOKEN(p);
			return T_STRING;
		case C_NEWLINE:
			lineNo++;
			p++;
			thisLine = p;
			break;
		case C_EOF:
			tokenPos = p;
			ENDTOKEN(p);
			return T_EOF;
		}
	}
}
