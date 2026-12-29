/* target: IFEXPR */
/* opts: -mc -O -Z -d -a */
/* IFEXPR.C: the expressions of !if and !elif, after macro expansion (MACRO.C): C's
 * operators on long integers, with numbers in decimal, octal (0...) and hex (0x...),
 * character constants, and names, which count as 0. ifexpr() is the only entry; expr()
 * climbs operator precedence (prectab, assoctab) and the ternary ?: works through
 * thenoperand and elseoperand, which ':' sets and '?' chooses from. */
#include <ctype.h>
#include "MAKE.H"

/* tokens; the operators' codes index prectab */
#define T_ERR		-1
#define T_END		0
#define T_PLUS		1
#define T_MINUS		2
#define T_MUL		3
#define T_DIV		4
#define T_MOD		5
#define T_AND		6
#define T_OR		7
#define T_XOR		8
#define T_SHL		9
#define T_SHR		10
#define T_QUEST		11
#define T_COLON		12
#define T_EQ		13
#define T_NE		14
#define T_LT		15
#define T_GT		16
#define T_LE		17
#define T_GE		18
#define T_ANDAND	19
#define T_OROR		20
#define T_NUM		21
#define T_NOT		22
#define T_COMPL		23
#define T_LPAREN	24
#define T_RPAREN	25

/* character classes in chclass: a character that is a token by itself has the token's code
 * there; the others have one of these */
#define C_BANG		-20		/* ! or != */
#define C_GT		-19		/* > >> >= */
#define C_EQ		-18		/* == */
#define C_LT		-17		/* < << <= */
#define C_QUOTE		-14		/* a character constant */
#define C_ALPHA		-13		/* a name */
#define C_AMP		-12		/* & && */
#define C_DIGIT		-11		/* a number */
#define C_BAR		-10		/* | || */
#define C_BLANK		-9
#define C_BAD		-8

int chclass[128] = {
	-8, -8, -8, -8, -8, -8, -8, -8, -8, -9, -9, -9, -9, -8, -8, -8,
	-8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8,
	-9, -20, -8, -8, -8, 5, -12, -14, 24, 25, 3, 1, -8, 2, -8, 4,
	-11, -11, -11, -11, -11, -11, -11, -11, -11, -11, 12, -8, -17, -18, -19, 11,
	-8, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13,
	-13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -8, -8, -8, 8, -13,
	-8, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13,
	-13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -13, -8, -10, -8, 23, -8
};

char prectab[21] = {
	0, 12, 12, 13, 13, 13, 8, 6, 7, 11, 11, 3, 3, 9, 9, 10, 10, 10, 10, 5, 4
};

char assoctab[14] = {
	0, 1, 2, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
};

long numval;			/* the value of the T_NUM token just read */
int curtoken;			/* the token just read */
char *lexptr;			/* where lex() reads */
long elseoperand;			/* the operands of ?: */
int evalerror;			/* stops the evaluation after an error */
long thenoperand;

int lex(void);
long term(void);
long pascal expr(register int prec);

int pascal ifexpr(char *s)	/* the value of an !if expression as 0 or 1: 0 after a syntax error */
{
	long v;

	lexptr = s;
	v = expr(0);
	if (curtoken > 0)
		error(syntaxmsg);
	if (curtoken > 0 || evalerror)
		return 0;
	return v != 0;
}

long term(void)	/* a unary -, ! or ~, a ( ) group, or a number, from the current token on */
{
	long x;

	switch (curtoken) {
	case T_MINUS:
		lex();
		x = -term();
		break;
	case T_NOT:
		lex();
		x = !term();
		break;
	case T_COMPL:
		lex();
		x = ~term();
		break;
	case T_LPAREN:
		x = expr(0);
		if (evalerror)
			break;
		if (curtoken == T_RPAREN)
			goto skip;	/* match: this jump, and the one after it */
		goto bad;
	case T_NUM:
		x = numval;
	skip:
		lex();
		break;
	default:
	bad:
		error(syntaxmsg);
		evalerror = 1;
	}
	return x;
}

/* an expression of operators that bind at least as tight as prec, by precedence climbing */
long pascal expr(register int prec)
{
	long x;
	long y;
	int assoc;
	int op;
	register int oprec;

	lex();
	if (evalerror)
		return 0;
	x = term();
	if (evalerror)
		return 0;
	assoc = assoctab[prec];
	for (;;) {
		if (curtoken > T_OROR || curtoken <= T_END)
			break;
		oprec = prectab[curtoken];
		op = curtoken;
		if (oprec == 0)
			break;
		if (prec > oprec)
			break;
		if (prec == oprec && assoc == 1)
			break;
		y = expr(oprec);
		if (evalerror)
			return 0;
		switch (op) {
		case T_PLUS:
			x += y;
			break;
		case T_MINUS:
			x -= y;
			break;
		case T_MUL:
			x *= y;
			break;
		case T_AND:
			x &= y;
			break;
		case T_OR:
			x |= y;
			break;
		case T_XOR:
			x ^= y;
			break;
		case T_EQ:
			x = x == y;
			break;
		case T_NE:
			x = x != y;
			break;
		case T_GT:
			x = x > y;
			break;
		case T_LT:
			x = x < y;
			break;
		case T_GE:
			x = x >= y;
			break;
		case T_LE:
			x = x <= y;
			break;
		case T_SHL:
			x <<= y;
			break;
		case T_SHR:
			x >>= y;
			break;
		case T_ANDAND:
			x = x && y;
			break;
		case T_OROR:
			x = x || y;
			break;
		case T_COLON:
			thenoperand = x;
			elseoperand = y;
			break;
		case T_QUEST:
			if (x)
				x = thenoperand;
			else {
				x = elseoperand;
			}
			break;
		case T_DIV:
			if (y == 0) {
				goto divzero;
			}
			x /= y;
			break;
		case T_MOD:
			if (y == 0) {
			divzero:
				error(divzeromsg);
				evalerror = 1;
			} else {
				x %= y;
			}
			break;
		}
	}
	return x;
}

int symbol(void);
int number(void);
int charconst(void);

int lex(void)	/* reads the next token into curtoken (numval for numbers), skipping blanks */
{
	register int c;
	register int cls;

	for (;;) {
		c = *lexptr++;
		if (c == 0) {
			return curtoken = T_END;
		}
		cls = chclass[c];
		switch (cls) {
		default:
			return curtoken = cls;
		case C_EQ:
			c = *lexptr++;
			if (c == '=') {
				return curtoken = T_EQ;
			}
			/* a lone = is as bad as an unknown character */
		case C_BAD:
			error(badcharmsg, c);
			evalerror = 1;
			return curtoken = T_ERR;
		case C_BANG:
			c = *lexptr++;
			if (c == '=') {
				return curtoken = T_NE;
			}
			lexptr--;
			return curtoken = T_NOT;
		case C_ALPHA:
			return curtoken = symbol();
		case C_DIGIT:
			return curtoken = number();
		case C_QUOTE:
			return curtoken = charconst();
		case C_LT:
			c = *lexptr++;
			if (c == '<') {
				return curtoken = T_SHL;
			}
			if (c == '=') {
				return curtoken = T_LE;
			}
			lexptr--;
			return curtoken = T_LT;
		case C_AMP:
			c = *lexptr++;
			if (c == '&') {
				return curtoken = T_ANDAND;
			}
			lexptr--;
			return curtoken = T_AND;
		case C_BAR:
			c = *lexptr++;
			if (c == '|') {
				return curtoken = T_OROR;
			}
			lexptr--;
			return curtoken = T_OR;
		case C_GT:
			c = *lexptr++;
			if (c == '>') {
				return curtoken = T_SHR;
			}
			if (c == '=') {
				return curtoken = T_GE;
			}
			lexptr--;
			return curtoken = T_GT;
		case C_BLANK:
			continue;
		}
	}
}

int symbol(void)	/* a name: skipped, and read as the number 0 */
{
	char *p;

	for (p = lexptr; chclass[*p] == C_ALPHA || chclass[*p] == C_DIGIT; p++)
		;
	lexptr = p;
	numval = 0;
	return T_NUM;
}

/* a decimal, octal (0...) or hex (0x...) number with an optional l, into numval: it lowers hex digits
 * in place */
int number(void)
{
	int c;
	char *start;
	register int base;

	lexptr--;
	if (*lexptr == '0') {
		lexptr++;
		if (*lexptr == 'x' || *lexptr == 'X') {
			lexptr++;
			base = 16;
		} else
			base = 8;
	} else
		base = 10;
	start = lexptr;
	for (; *lexptr; lexptr++) {
		c = tolower(*lexptr);
		if (chclass[*lexptr] == C_DIGIT)
			continue;
		if (base == 16 && c >= 'a' && c <= 'f') {
			*lexptr = c;
			continue;
		}
		if (c == 'l') {
			*lexptr = c;
			lexptr++;
		}
		break;
	}
	numval = 0;
	for (; start < lexptr; start++) {
		if (*start == 'l')
			break;
		if (base == 8 && *start > '7') {
			error(octalmsg);
			evalerror = 1;
			break;
		}
		if (*start >= 'a')
			*start += 10 - 'a';
		else
			*start -= '0';
		numval = numval * base + *start;
	}
	return T_NUM;
}

int pascal escchar(int quote);

/* a character constant of one or two characters, into numval: it stops only at the closing quote, not
 * at the end of the line */
int charconst(void)
{
	int val;
	register int n;
	register int c;

	val = 0;
	n = 0;
	while ((c = escchar('\'')) != -1) {
		if (n < 2)
			((char *)&val)[n] = c;
		n++;
	}
	if (n >= 2)
		error(charlongmsg);
	numval = val;
	return T_NUM;
}

/* the next character of a constant, with \t \n \b \r \f and octal escapes: -1 at the quote */
int pascal escchar(int quote)
{
	register int c;
	register int v;

	c = *lexptr++;
	if (c == -1)
		return -1;
	if (c == quote)
		return -1;
	if (c != '\\')
		goto ret;	/* match: see ret: below */
	c = *lexptr++;
	if (c == -1)
		return -1;
	switch (c) {
	case 't':
		return 9;
	case 'n':
		return 10;
	case 'b':
		return 8;
	case 'r':
		return 13;
	case 'f':
		return 12;
	}
	if (c >= '0' && c <= '7') {
		v = c - '0';
		c = *lexptr++;
		if (c < '0' || c > '7')
			lexptr--;
		else {
			v = v * 8 + c - '0';
			c = *lexptr++;
			if (c < '0' || c > '7')
				lexptr--;
			else
				v = v * 8 + c - '0';
		}
		return v;
	}
	return c;	/* match: a second return c, tail-merged into the one below as a jump the
			   original keeps */
ret:
	return c;
}
