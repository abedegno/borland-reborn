/* target: DEFLEX */
/* opts: -mc -O -k- */
/* opts30: -mc -O -k- */
/* DEFLEX.C: the scanner for module-definition (.DEF) files.
 *
 * This is the output of a lex: the scanner is the same for any set of rules, and the tables
 * (DEFLEXT.H) and the actions in yylex()'s switch are made from the rules. The names of the
 * scanner's own variables are mostly those of MKS lex, whose scanner this follows. The rules
 * themselves are not in IMPLIB.EXE, but the tables are a state machine for them:
 *
 *	[ \t\f]+		nothing
 *	0[xX][0-9a-fA-F]+	NUMBER, hexadecimal		rule 1
 *	0[0-9]+			NUMBER, octal			2
 *	[0-9]+			NUMBER, decimal			3
 *	;			a comment to the end of the line	4
 *	CLASS ... WINDOWS and so on	the keywords, in upper or lower case	5 to 53
 *	@  =  .  \  /		the character itself		54 to 58
 *	[!-~]+ without ' . ; =, and starting with neither a digit nor @
 *				NAMEWORD, a name		59; also ANYWORD, 60
 *	'[^']*'			STRING, a text in quotes	61
 *	any other character	error				62
 *
 * The longest match counts, and of two rules with the same match the first. So rules 57, 58
 * and 59 make a name such as A/B one token.
 * The rules have no '\n' and no character above 7Fh.
 * bug: lex's action for a character without a rule is to copy it to yyout, so IMPLIB prints
 * an empty line for every line of a .DEF file, and takes a letter such as e with an accent out
 * of a name. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "DEFTOKEN.H"
#include "IMPLIB.H"
#include "DEFLEXT.H"

/* match: STDIO.H's getc() and putc() with the count changed by an assignment. The headers write
 * --level and ++level, which BCC turns into one instruction where the original has three. */
#ifndef BC30				/* 3.0 has the macros of the header */
#undef getc
#undef putc
#define getc(f) \
	((((f)->level = (f)->level - 1) >= 0) ? (unsigned char)(*(f)->curp++) : _fgetc(f))
#define putc(c, f) \
	((((f)->level = (f)->level + 1) < 0) ? (unsigned char)(*(f)->curp++ = (c)) : _fputc((c), f))
#endif

#define YYLMAX		100		/* the longest token */
#define YYNEWLINE	'\n'

/* after a token yytext has a zero byte behind it; these put back the character that was
 * there, and take it out again */
#define YY_RESTORE	yytext[yyleng] = yy_nextc
#define YY_TERMINATE	(yy_nextc = yytext[yyleng], yytext[yyleng] = '\0')

FILE *yyin = stdin;
FILE *yyout = stdout;
int yylineno = 1;
int yyleng = 0;				/* the length of the token in yytext */
int yy_end = 0;				/* the number of characters in yytext, with those read ahead */
int yy_start = 0;			/* which start state */
int yy_lastc = YYNEWLINE;		/* the character before the token */

unsigned char yytext[YYLMAX + 1];
int yy_state[YYLMAX + 1];		/* the state before each character of yytext */
unsigned char yy_nextc;			/* the character after the token */

extern YYSTYPE yylval;
int input(void);

/* gives the next token, or 0 at the end of the last file */
int yylex(void)
{
	int i;
#ifdef BC30
	int c;
	int yyst;
#else
	int yyst;
	int c;
#endif
	int yybase;
	int yyfmin, yyfmax;		/* the rules of a final state */
	int yyoldi;
	int yyoleng;

	i = yyleng;
	YY_RESTORE;

yy_again:
	/* drop the last token from yytext, and count its lines */
	yyleng = i;
	if (i > 0)
		yy_lastc = yytext[i - 1];
	while (i > 0)
		if (yytext[--i] == YYNEWLINE)
			yylineno++;
	yy_end -= yyleng;
	memmove(yytext, yytext + yyleng, yy_end);
	i = 0;

yy_contin:
	yyoldi = i;

	/* run the state machine until no longer match is possible */
	yy_state[i] = yyst = yy_begin[yy_start + (yy_lastc == YYNEWLINE ? 1 : 0)];
	while (!(yyst == YY_NSTATES ||
	    yy_base[yyst] > YY_NNEXT && yy_default[yyst] == YY_NSTATES)) {
		if (i >= YYLMAX)
			yyerror("Token buffer overflow");
		if (i < yy_end)
			c = yytext[i];
		else if ((c = getc(yyin)) != EOF) {
			yy_end = i + 1;
			yytext[i] = c = (unsigned char)c;
		} else if (i == yyoldi) {
			if (yywrap())
				return 0;
			else
				goto yy_again;
		} else
			break;
		while ((yybase = yy_base[yyst] + c) > YY_NNEXT || yy_check[yybase] != yyst) {
			if (yyst == YY_NSTATES)
				goto yy_jammed;
			yyst = yy_default[yyst];
		}
		yyst = yy_next[yybase];
yy_jammed:
		yy_state[++i] = yyst;
	}
	if (yyst != YY_NSTATES)
		++i;

yy_search:
	/* go back to the last final state */
	while (--i > yyoldi) {
		yyst = yy_state[i];
		if ((yyfmin = yy_final[yyst]) < (yyfmax = yy_final[yyst + 1]))
			goto yy_found;
	}
	/* there is none: copy one character to the output */
	i = yyoldi + 1;
	putc(yytext[yyoldi], yyout);
	goto yy_again;

yy_found:
	yyoleng = i;
	/* a rule that looks ahead: go back to the end of its text */
	if ((c = (yy_la_act[yyfmin] >> 9) - 1) >= 0) {
		unsigned char *look = yy_look + c * YY_LASIZE;
		static unsigned char bits[8] = { 1, 2, 4, 8, 16, 32, 64, 128 };

		for (;;) {
			if (--i < yyoldi) {
				i = yyoleng;
				break;
			}
			yyst = yy_state[i];
			if (look[(unsigned)yyst / 8] & bits[(unsigned)yyst % 8])
				break;
		}
	}

	yyleng = i;
	YY_TERMINATE;
	switch (yy_la_act[yyfmin] & 511) {
	case 1:
		sscanf(yytext, "%lx", &yylval);
		return NUMBER;
	case 2:
		sscanf(yytext, "%lo", &yylval);
		return NUMBER;
	case 3:
		yylval.attrs = atoi(yytext);
		return NUMBER;
	case 4:
		{
			/* bug: input() counts the end of the line too, so every comment makes
			 * the line numbers after it one too high */
			int c;

			while ((c = input()) != '\n' && c != EOF)
				;
			yylineno++;
		}
		break;
	case 5:
		return CLASS;
	case 6:
		return CODE;
	case 7:
		return DATA;
	case 8:
		return DESCRIPTION;
	case 9:
		return EXETYPE;
	case 10:
		return EXPORTS;
	case 11:
		return HEAPSIZE;
	case 12:
		return IMPORTS;
	case 13:
		return INITGLOBAL;
	case 14:
		return INITINSTANCE;
	case 15:
		return LIBRARY;
	case 16:
		return NAME;
	case 17:
		return NODATA;
	case 18:
		return OLD;
	case 19:
		return PROTMODE;
	case 20:
		return REALMODE;
	case 21:
		return RESIDENT;
	case 22:
		return RESIDENTNAME;
	case 23:
		return SEGMENTS;
	case 24:
		return STACKSIZE;
	case 25:
		return STUB;
	case 26:
		return WINDOWAPI;
	case 27:
		return WINDOWCOMPAT;
	case 28:
		return NOTWINDOWCOMPAT;
	case 29:
		return OS2;
	case 30:
		return WINDOWS;
	case 31:
		return DOS4;
	case 32:		/* CONFORMING */
		return ATTRIBUTE;
	case 33:		/* NONCONFORMING */
		return ATTRIBUTE;
	case 34:		/* DISCARDABLE */
		return ATTRIBUTE;
	case 35:		/* NONDISCARDABLE */
		return ATTRIBUTE;
	case 36:		/* EXECUTEONLY */
		return ATTRIBUTE;
	case 37:		/* EXECUTEREAD */
		return ATTRIBUTE;
	case 38:		/* FIXED */
		return ATTRIBUTE;
	case 39:		/* MOVABLE */
		return ATTRIBUTE;
	case 40:		/* MOVEABLE */
		return ATTRIBUTE;
	case 41:		/* IMPURE */
		return ATTRIBUTE;
	case 42:		/* PURE */
		return ATTRIBUTE;
	case 43:		/* IOPL */
		return ATTRIBUTE;
	case 44:		/* NOIOPL */
		return ATTRIBUTE;
	case 45:		/* LOADONCALL */
		return ATTRIBUTE;
	case 46:		/* PRELOAD */
		return ATTRIBUTE;
	case 47:		/* NONE */
		return ATTRIBUTE;
	case 48:		/* SINGLE */
		return ATTRIBUTE;
	case 49:		/* MULTIPLE */
		return ATTRIBUTE;
	case 50:		/* NONSHARED */
		return ATTRIBUTE;
	case 51:		/* SHARED */
		return ATTRIBUTE;
	case 52:		/* READONLY */
		return ATTRIBUTE;
	case 53:		/* READWRITE */
		return ATTRIBUTE;
	case 54:
		return '@';
	case 55:
		return '=';
	case 56:
		return '.';
	case 57:
		return '\\';
	case 58:
		return '/';
	case 59:
		return NAMEWORD;
	case 60:
		return ANYWORD;
	case 61:
		return STRING;
	case 62:
		yyerror("Illegal val");
		break;
	}
	YY_RESTORE;
	i = yyleng;
	goto yy_again;

yy_reject:				/* REJECT goes here, for the next best match */
	goto yy_search;
yy_more:				/* and yymore(), to add to this token; no action has either */
#ifdef BC30
	YY_RESTORE;
	i = yyleng;
	if (i > 0)
		yy_lastc = yytext[i - 1];
#endif
	goto yy_contin;

	/* match: nothing reaches these lines and they leave no code. They make BCC keep the two
	 * jumps above, which are in IMPLIB.EXE although nothing goes to them. */
	i = yyoleng;
	goto yy_reject;
	i = yyleng;
	goto yy_more;
}

/* gives the next character after the token, or EOF */
int input(void)
{
	int c;

	if (yy_end > yyleng) {
		yy_end--;
		memmove(yytext + yyleng, yytext + yyleng + 1, yy_end - yyleng);
		c = yy_nextc;
		YY_TERMINATE;
	} else
		c = getc(yyin);
	yy_lastc = c;
	if (c == YYNEWLINE)
		yylineno++;
	return c;
}

/* puts a character back in front of the input; nothing calls it */
int unput(int c)
{
	if (yy_end >= YYLMAX)
		yyerror("Push-back buffer overflow");
	if (yy_end > yyleng) {
		yytext[yyleng] = yy_nextc;
		memmove(yytext + yyleng + 1, yytext + yyleng, yy_end - yyleng);
		yytext[yyleng] = '\0';
	}
	yy_end++;
	yy_nextc = c;
	if (c == YYNEWLINE)
		yylineno--;
	return c;
}
