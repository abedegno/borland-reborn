/* target: IFEXPR */
/* opts: -mc -O -Z -d -a -y */
/* IFEXPR.C: the expressions of !if and !elif, after macro expansion (MACRO.C): C's
 * operators on long integers, with numbers in decimal, octal (0...) and hex (0x...) and
 * character constants. The comparisons take strings, too: names, and "text" in quotes.
 * ifexpr() is the only entry; expr() climbs operator precedence (prectab, assoctab) and the
 * ternary ?: works through trueval and falseval, which ':' sets and '?' chooses from. The -a
 * switch shows in the 0 byte before escchar()'s switch table. */
#include <ctype.h>
#include <string.h>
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
#define C_STRING	-7		/* " */

int chclass[128] = {
	-8, -8, -8, -8, -8, -8, -8, -8, -8, -9, -9, -9, -9, -8, -8, -8,
	-8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8, -8,
	-9, -20, -7, -8, -8, 5, -12, -14, 24, 25, 3, 1, -8, 2, -8, 4,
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

/* a value: a number or a string, which stands in the line itself (no 0 at its end) */
struct value {
	int isstring;
	long num;
	char *str;			/* with its opening quote */
	int len;			/* with both quotes */
};

struct value numval;		/* the value of the T_NUM token just read */
int curtok;			/* the token just read */
char *lexpos;			/* where lex() reads */
long falseval;			/* the operands of ?: */
int errflag;			/* stops the evaluation after an error */
long trueval;

void lex(void);
struct value pascal term(void);
struct value pascal expr(register int prec);

int pascal ifexpr(char *s)	/* the value of an !if expression as 0 or 1: 0 after a syntax error */
{
	struct value v;

	if (debug)
		msg("#if buffer = %s\n", s);
	lexpos = s;
	v = expr(0);
	if (curtok > 0)
		error(syntaxmsg);
	if (curtok > 0 || errflag)
		return 0;
	return v.num != 0;
}

struct value pascal term(void)	/* a unary -, ! or ~, a ( ) group, or a number or string, from the current token on */
{
	struct value x;

	switch (curtok) {
	case T_MINUS:
		lex();
		x = term();
		x.num = -x.num;
		break;
	case T_NOT:
		lex();
		x = term();
		x.num = !x.num;
		break;
	case T_COMPL:
		lex();
		x = term();
		x.num = ~x.num;
		break;
	case T_LPAREN:
		x = expr(0);
		if (errflag)
			break;
		if (curtok != T_RPAREN) {
			error(syntaxmsg);
			errflag = 1;
		} else
			lex();
		break;
	case T_NUM:
		x = numval;
		lex();
		break;
	default:
		error(syntaxmsg);
		errflag = 1;
	}
	if (debug)
		msg("term = %ld Lex = %d\n", x, curtok);	/* sic: all of x, not x.num */
	return x;
}

/* compares two strings, with a 0 put after each for the time: the result, a number, in x. sic: LE and GE
 * give what GT gives */
void pascal cmpstrings(struct value *x, struct value *y, int op)
{
	char xsave;
	char ysave;

	xsave = x->str[x->len];
	ysave = y->str[y->len];
	x->str[x->len] = 0;
	y->str[y->len] = 0;
	if (y->isstring != 1)
		error(mixedmsg);
	switch (op) {
	case T_EQ:
		x->num = strcmp(x->str, y->str) == 0;
		x->isstring = 0;
		break;
	case T_NE:
		x->num = strcmp(x->str, y->str) != 0;
		x->isstring = 0;
		break;
	case T_LT:
		x->num = strcmp(x->str, y->str) < 0;
		x->isstring = 0;
		break;
	case T_GT:
		x->num = strcmp(x->str, y->str) > 0;
		x->isstring = 0;
		break;
	case T_GE:
		x->num = strcmp(x->str, y->str) > 0;
		x->isstring = 0;
		break;
	case T_LE:
		x->num = strcmp(x->str, y->str) > 0;
		x->isstring = 0;
		break;
	}
	x->str[x->len] = xsave;
	y->str[y->len] = ysave;
}

/* an expression of operators that bind at least as tight as prec, by precedence climbing */
struct value pascal expr(register int prec)
{
	struct value x;
	struct value y;
	int assoc;
	int op;
	register int oprec;

	x.isstring = 0;
	lex();
	if (errflag) {
		x.num = 0;
		return x;
	}
	x = term();
	if (errflag) {
		x.num = 0;
		return x;
	}
	assoc = assoctab[prec];
	for (;;) {
		if (debug)
			msg("expr x.x = %ld Lex = %d\n", x.num, curtok);
		if (curtok > T_OROR || curtok <= T_END)
			break;
		oprec = prectab[curtok];
		op = curtok;
		if (oprec == 0)
			break;
		if (prec > oprec)
			break;
		if (prec == oprec && assoc == 1)
			break;
		y = expr(oprec);
		if (debug)
			msg("expr y = %ld Lex = %d\n", y.num, curtok);
		if (errflag) {
			x.num = 0;
			return x;
		}
		switch (op) {
		case T_PLUS:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num += y.num;
			break;
		case T_MINUS:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num -= y.num;
			break;
		case T_MUL:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num *= y.num;
			break;
		case T_AND:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num &= y.num;
			break;
		case T_OR:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num |= y.num;
			break;
		case T_XOR:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num ^= y.num;
			break;
		case T_EQ:
			if (!x.isstring && !y.isstring)
				x.num = x.num == y.num;
			else if (x.isstring == 1)
				cmpstrings(&x, &y, T_EQ);
			break;
		case T_NE:
			if (!x.isstring && !y.isstring)
				x.num = x.num != y.num;
			else
				cmpstrings(&x, &y, T_NE);
			break;
		case T_GT:
			if (!x.isstring && !y.isstring)
				x.num = x.num > y.num;
			else {
				cmpstrings(&x, &y, T_GT);
				x.num = strcmp(x.str, y.str) > 0;	/* sic: undoes it */
			}
			break;
		case T_LT:
			if (!x.isstring && !y.isstring)
				x.num = x.num < y.num;
			else
				cmpstrings(&x, &y, T_LT);
			break;
		case T_GE:
			if (!x.isstring && !y.isstring)
				x.num = x.num >= y.num;
			else
				cmpstrings(&x, &y, T_GE);
			break;
		case T_LE:
			if (!x.isstring && !y.isstring)
				x.num = x.num <= y.num;
			else
				cmpstrings(&x, &y, T_LE);
			break;
		case T_SHL:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num <<= y.num;
			break;
		case T_SHR:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num >>= y.num;
			break;
		case T_ANDAND:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num = x.num && y.num;
			break;
		case T_OROR:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			x.num = x.num || y.num;
			break;
		case T_COLON:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			trueval = x.num;
			falseval = y.num;
			break;
		case T_QUEST:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			if (x.num)
				x.num = trueval;
			else {
				x.num = falseval;
			}
			break;
		case T_DIV:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			if (y.num == 0) {
				error(divzeromsg);
				errflag = 1;
			} else
				x.num /= y.num;
			break;
		case T_MOD:
			if (x.isstring || y.isstring)
				error(stringopmsg);
			if (y.num == 0) {
				error(divzeromsg);
				errflag = 1;
			} else {
				x.num %= y.num;
			}
			break;
		}
	}
	return x;
}

#define QUOTED		50		/* symbol()'s argument for a string */

int pascal symbol(int kind);
int number(void);
int charconst(void);

void lex(void)	/* reads the next token into curtok (numval for numbers), skipping blanks */
{
	register int c;
	register int cls;

	for (;;) {
		c = *lexpos++;
		if (c == 0) {
			curtok = T_END;
			return;
		}
		cls = chclass[c];
		switch (cls) {
		default:
			curtok = cls;
			return;
		case C_EQ:
			c = *lexpos++;
			if (c == '=') {
				curtok = T_EQ;
				return;
			}
			/* sic: a lone = starts a string */
		case C_STRING:
			curtok = symbol(QUOTED);
			return;
		case C_BAD:
			error(badcharmsg, c);
			errflag = 1;
			curtok = T_ERR;
			return;
		case C_BANG:
			c = *lexpos++;
			if (c == '=') {
				curtok = T_NE;
				return;
			}
			lexpos--;
			curtok = T_NOT;
			return;
		case C_ALPHA:
			curtok = symbol(0);
			return;
		case C_DIGIT:
			curtok = number();
			return;
		case C_QUOTE:
			curtok = charconst();
			return;
		case C_LT:
			c = *lexpos++;
			if (c == '<') {
				curtok = T_SHL;
				return;
			}
			if (c == '=') {
				curtok = T_LE;
				return;
			}
			lexpos--;
			curtok = T_LT;
			return;
		case C_AMP:
			c = *lexpos++;
			if (c == '&') {
				curtok = T_ANDAND;
				return;
			}
			lexpos--;
			curtok = T_AND;
			return;
		case C_BAR:
			c = *lexpos++;
			if (c == '|') {
				curtok = T_OROR;
				return;
			}
			lexpos--;
			curtok = T_OR;
			return;
		case C_GT:
			c = *lexpos++;
			if (c == '>') {
				curtok = T_SHR;
				return;
			}
			if (c == '=') {
				curtok = T_GE;
				return;
			}
			lexpos--;
			curtok = T_GT;
			return;
		case C_BLANK:
			continue;
		}
	}
}

/* a string, of which the opening quote has been read, or a name, of which the first letter has */
int pascal symbol(int kind)
{
	char *p;
	register int len;

	len = 1;
	p = lexpos;
	if (kind == QUOTED) {
		for (; *p && chclass[*p] != C_STRING; p++, len++)
			;
		if (*p == 0)
			error(noquotemsg);
		p++;
		len++;
	} else
		for (len = 1; chclass[*p] == C_ALPHA || chclass[*p] == C_DIGIT; p++, len++)
			;
	numval.str = lexpos - 1;
	numval.len = len;
	lexpos = p;
	numval.isstring = 1;
	numval.num = 0;
	return T_NUM;
}

/* a decimal, octal (0...) or hex (0x...) number with an optional l, into numval: it lowers hex digits
 * in place */
int number(void)
{
	int c;
	char *start;
	register int base;

	lexpos--;
	if (*lexpos == '0') {
		lexpos++;
		if (*lexpos == 'x' || *lexpos == 'X') {
			lexpos++;
			base = 16;
		} else
			base = 8;
	} else
		base = 10;
	start = lexpos;
	for (; *lexpos; lexpos++) {
		c = tolower(*lexpos);
		if (chclass[*lexpos] == C_DIGIT)
			continue;
		if (base == 16 && c >= 'a' && c <= 'f') {
			*lexpos = c;
			continue;
		}
		if (c == 'l') {
			*lexpos = c;
			lexpos++;
		}
		break;
	}
	numval.num = 0;
	for (; start < lexpos; start++) {
		if (*start == 'l')
			break;
		if (base == 8 && *start > '7') {
			error(octalmsg);
			errflag = 1;
			break;
		}
		*start = *start >= 'a' ? *start - ('a' - 10) : *start - '0';
		numval.num = numval.num * base + *start;
	}
	numval.isstring = 0;
	return T_NUM;
}

int pascal escchar(int quote);

/* a character constant of one or two characters, into numval: it stops only at the closing quote, not
 * at the end of the line */
int charconst(void)
{
	int c;
	int val;
	register int n;

	val = 0;
	n = 0;
	while ((c = escchar('\'')) != -1) {
		if (n < 2)
			((char *)&val)[n] = c;
		n++;
	}
	if (n >= 2)
		error(charlongmsg);
	numval.num = val;
	numval.isstring = 0;
	return T_NUM;
}

/* the next character of a constant, with \t \n \b \r \f and octal escapes: -1 at the quote */
int pascal escchar(int quote)
{
	register int c;
	register int v;

	c = *lexpos++;
	if (c == -1)
		return -1;
	if (c == quote)
		return -1;
	if (c == '\\') {
		c = *lexpos++;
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
			c = *lexpos++;
			if (c < '0' || c > '7')
				lexpos--;
			else {
				v = v * 8 + c - '0';
				c = *lexpos++;
				if (c < '0' || c > '7')
					lexpos--;
				else
					v = v * 8 + c - '0';
			}
			return v;
		}
		return c;
	}
	return c;
}
