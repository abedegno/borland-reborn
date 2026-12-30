/* target: DEFPARSE */
/* opts: -mc -O -Z -k- */
/* opts30: -mc -O -k- */
/* DEFPARSE.C: the parser for module-definition (.DEF) files.
 *
 * This is the output of a yacc: the parser at the end of the file is the same for any grammar,
 * and the tables and the actions in yyparse()'s switch are made from the grammar. The names of
 * the parser's own variables are those of MKS yacc, whose parser this follows. The grammar file
 * itself is not in IMPLIB.EXE, but the tables hold all its rules. As a yacc source it is
 * (the numbers are the rules' numbers in the tables, which go by the action first; 3.0's are one higher from 6 on):
 *
 *	deffile	: statements				rule 3
 *		| header statements			82
 *		| header				30, 31: several headers may follow
 *		;
 *	header	: LIBRARY modname libinit		29
 *		| NAME modname apptype			28
 *		;
 *	modname	: (nothing)				10
 *		| STRING				11
 *		| NAMEWORD				12
 *		;
 *	libinit	: (nothing) | INITINSTANCE | INITGLOBAL			78, 41, 42
 *	apptype	: (nothing) | WINDOWAPI | WINDOWCOMPAT | NOTWINDOWCOMPAT	77, 43, 44, 45
 *
 *	statements : statement | statements statement	32, 33
 *	statement : DESCRIPTION string			34
 *		| EXETYPE exetype			35
 *		| STUB string				40
 *		| OLD string				37
 *		| HEAPSIZE number			36
 *		| STACKSIZE number			39
 *		| PROTMODE				38
 *		| REALMODE				27
 *		| CODE attributes			4
 *		| DATA attributes			5
 *		| SEGMENTS segments			79
 *		| IMPORTS imports			80
 *		| EXPORTS exports			81
 *		;
 *	exetype	: (nothing) | OS2 | WINDOWS | DOS4	74, 56, 57, 23
 *	attributes : (nothing) | attributes ATTRIBUTE	24, 25, 26; 50 to 55, 71
 *
 *	segments : segment | segments segment		47, 46; in 3.0 also (nothing), rule 6 there
 *	segment	: modname1 class number2 attributes	6
 *	class	: (nothing) | CLASS string1		76, 48
 *	number2	: (nothing) | number			75, 49
 *
 *	imports	: import | imports import		63, 62
 *	import	: word alias '.' source			64
 *	source	: word | number				65, 66
 *
 *	exports	: export | exports export		59, 58
 *	export	: symbol alias ordinal nodata words	22
 *	symbol	: STRING | ANYWORD | NAMEWORD		15, 16, 17
 *	alias	: (nothing) | '=' word			73, 60
 *	ordinal	: (nothing)				7
 *		| '@' count				8
 *		| '@' count RESIDENTNAME		21
 *		;
 *	nodata	: (nothing) | NODATA			72, 20
 *	words	: (nothing) | count			9, 61
 *
 *	word	: NAMEWORD				14
 *	string	: STRING				13
 *	number	: NUMBER				18
 *	count	: NUMBER				19
 *
 * Only the exports get into the library, with the module's name from LIBRARY. The other
 * statements are only checked. */
#include <stdio.h>
#include <string.h>
#include "DEFTOKEN.H"
#include "IMPLIB.H"

#define YYSSIZE		150		/* the depth of the parser's stacks */
#define YYSTART		36		/* the first state */
#ifdef BC30
#define YYDELTA		25		/* state n above the end of yypact: reduce by rule n - 25 */
#else
#define YYDELTA		26
#endif
#define YYERRCODE	256		/* the token `error' */

#define YYACCEPT	return 0
#define YYABORT		return 1

/* 3.0's grammar has one rule more, an empty `segments', which is its number 6 */
#ifdef BC30
#define RULE(n)		((n) + 1)
#else
#define RULE(n)		(n)
#endif

/* rules that yacc adds to every grammar */
#define YYRACCEPT	0
#define YYRERROR	1

/* reads the next token if there is none */
#ifdef BC30				/* match: the empty `else' leaves a jump */
#define NEEDTOKEN	if (yychar < 0) { if ((yychar = yylex()) < 0) yychar = 0; } else ;
#else
#define NEEDTOKEN	if (yychar < 0 && (yychar = yylex()) < 0) yychar = 0;
#endif

#define NSTATES(table)	(int)(sizeof(table) / sizeof(table[0]))

static short yydef[] = {	/* the default action of a state: a rule, or ~index in yyex */
#ifdef BC30
	6, 75, 11, 11, 3, -1, 77, 80, -5, 81, 74, 82, 5, 4, 78, 79, 83, 76, 8, 73, 7, 9, 10
#else
	74, 10, 10, 3, -1, 76, 79, -5, 80, 73, 81, 5, 4, 77, 78, 82, 75, 7, 72, 6, 8, 9
#endif
};
static short yyex[] = {	/* pairs of token and rule for the states whose default depends on the token */
#ifdef BC30
	0, 0, -1, 1, 46, 74, -1, 1
#else
	0, 0, -1, 1, 46, 73, -1, 1
#endif
};
static short yyact[] = {	/* the shifts: a state's tokens in descending order, and before them ~new state */
#ifdef BC30
	-52, -51, -30, -31, -32, -33, -4, -3, -34, -65, -1, -35, -36, -54, -2, 287, 275, 274,
	273, 272, 271, 270, 269, 268, 267, 266, 265, 264, 263, 262, -40, 259, -45, 260, -39,
	-38, 259, 257, -41, 257, -44, -43, -42, 259, 258, 257, -83, -84, -50, 278, 277, 276,
	-52, -51, -30, -31, -32, -33, -34, -65, -1, -35, -36, -54, -2, 287, 275, 274, 273,
	272, 271, 270, 267, 266, 265, 264, 263, 262, -28, 286, -26, 61, -98, 261, -70, -71,
	-72, 283, 282, 281, -69, -68, 280, 279, -38, 259, -25, 46, -24, 64, -41, -45, 260,
	257, -46, 260, -47, 285, -48, 284, -1
#else
	-52, -51, -29, -30, -31, -32, -3, -2, -33, -65, -34, -35, -36, -54, -1, 287, 275, 274,
	273, 272, 271, 270, 269, 268, 267, 266, 265, 264, 263, 262, -40, 259, -45, 260, -39,
	-38, 259, 257, -41, 257, -44, -43, -42, 259, 258, 257, -83, -84, -50, 278, 277, 276,
	-52, -51, -29, -30, -31, -32, -33, -65, -34, -35, -36, -54, -1, 287, 275, 274, 273, 272,
	271, 270, 267, 266, 265, 264, 263, 262, -27, 286, -25, 61, -98, 261, -70, -71, -72, 283,
	282, 281, -69, -68, 280, 279, -38, 259, -24, 46, -23, 64, -41, -45, 260, 257, -46, 260,
	-47, 285, -48, 284, -1
#endif
};
static short yypact[] = {	/* where each state's tokens start in yyact */
#ifdef BC30
	36, 49, 36, 36, 65, 15, 79, 36, 81, 39, 81, 43, 83, 83, 87, 92, 65, 33, 99, 107, 83,
	109, 105, 105, 102, 39, 97, 95, 65, 31, 43, 33, 39, 31, 33, 31, 15
#else
	49, 36, 36, 65, 15, 79, 36, 81, 39, 81, 43, 83, 83, 87, 92, 65, 33, 99, 107, 83, 109,
	105, 105, 102, 39, 97, 95, 65, 31, 43, 33, 39, 31, 36, 33, 31, 15
#endif
};
static short yygo[] = {	/* the new state after a rule: like yyact, by the state below */
#ifdef BC30
	-79, -14, -81, -13, -77, -21, -80, -78, -82, 20, 13, -11, -96, -75, -97, 27, -95, -95,
	-7, 3, 2, -16, -15, 3, -94, -88, -22, 22, -49, -20, -6, -58, -57, 5, -17, -5, 28, -29,
	-56, -55, -60, -60, -59, 16, 4, -61, -64, -67, 33, 29, -62, -12, -76, -93, -63, -66,
	31, 24, 17, -10, -8, -73, -74, 7, -18, -53, -85, -86, 11, -19, -27, 10, -23, -92, -87,
	-9, 25, 24, -89, -90, 9, -91, -1
#else
	-79, -13, -81, -12, -77, -20, -80, -78, -82, 19, 12, -10, -96, -75, -97, 26, -95, -95,
	-6, 2, 1, -15, -14, 2, -94, -88, -21, 21, -49, -19, -5, -58, -57, 4, -16, -4, 27, -28,
	-56, -55, -60, -60, -59, 15, 3, -61, -64, -67, 32, 28, -62, -11, -76, -93, -63, -66, 30,
	23, 16, -9, -7, -73, -74, 6, -17, -53, -85, -86, 10, -18, -26, 9, -22, -92, -87, -8, 24,
	23, -89, -90, 8, -91, -1
#endif
};
static short yypgo[] = {	/* where each rule's part of yygo starts */
#ifdef BC30
	0, 0, 0, 32, 42, 42, 60, 62, 29, 29, 28, 24, 14, 12, 47, 75, 11, 11, 11, 55, 26, 72,
	29, 67, 50, 3, 1, 5, 42, 37, 37, 30, 30, 35, 35, 42, 42, 42, 42, 42, 42, 42, 38, 38,
	39, 39, 39, 60, 60, 64, 65, 5, 4, 1, 0, 3, 2, 50, 50, 51, 51, 70, 28, 59, 59, 79, 81,
	81, 22, 24, 18, 18, 8, 72, 70, 50, 65, 64, 39, 38, 42, 42, 42, 32, 0
#else
	0, 0, 0, 32, 42, 42, 62, 29, 29, 28, 24, 14, 12, 47, 75, 11, 11, 11, 55, 26, 72, 29, 67,
	50, 3, 1, 5, 42, 37, 37, 30, 30, 35, 35, 42, 42, 42, 42, 42, 42, 42, 38, 38, 39, 39, 39,
	60, 60, 64, 65, 5, 4, 1, 0, 3, 2, 50, 50, 51, 51, 70, 28, 59, 59, 79, 81, 81, 22, 24,
	18, 18, 8, 72, 70, 50, 65, 64, 39, 38, 42, 42, 42, 32, 0
#endif
};
static short yyrlen[] = {	/* the number of symbols of each rule */
#ifdef BC30
	0, 0, 0, 1, 2, 2, 0, 4, 0, 2, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 5, 1, 0, 0, 0, 1,
	3, 3, 1, 2, 1, 2, 2, 2, 2, 2, 1, 2, 2, 1, 1, 1, 1, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 1,
	1, 2, 1, 2, 1, 2, 1, 4, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2
#else
	0, 0, 0, 1, 2, 2, 4, 0, 2, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 3, 5, 1, 0, 0, 0, 1, 3,
	3, 1, 2, 1, 2, 2, 2, 2, 2, 1, 2, 2, 1, 1, 1, 1, 1, 2, 1, 2, 1, 2, 1, 2, 1, 2, 1, 1, 1,
	2, 1, 2, 1, 2, 1, 4, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2
#endif
};

char yybuf[80];				/* not used */
char idstr[66];				/* the exported name: length, characters, and a zero byte.
					 * bug: a name can have 100 characters, and one longer
					 * than 64 runs into the variables after this */
int yychar;				/* the next token, or -1 when it is not read yet */
int yyerrflag;				/* how many tokens to shift before errors are reported again */
YYSTYPE yyval;				/* $$ */
YYSTYPE yylval;				/* the value of the token */
YYSTYPE *yypvt;				/* the value of the last symbol of the rule: $n */
int yynerrs;

extern unsigned char yytext[];

/* parses the .DEF files; 0 when they are correct */
int yyparse(void)
{
	int yyi;
	int yystate;
	short *yyp;
	short *yyps;			/* top of the state stack */
	YYSTYPE *yypv;			/* top of the value stack */
	short *yyq;
	int yyj;
	short yys[YYSSIZE + 1];
	static YYSTYPE yyv[YYSSIZE + 1];

	yynerrs = 0;
	yyerrflag = 0;
	yychar = -1;
	yyps = &yys[0];
	yypv = &yyv[0];
	yystate = YYSTART;

yyStack:
	/* push the state and the value */
	if (++yyps > &yys[YYSSIZE]) {
		yyerror("Parser stack overflow");
		YYABORT;
	}
	*yyps = yystate;
	*++yypv = yyval;

yyEncore:
	/* find the action of this state for the next token */
	if (yystate >= NSTATES(yypact))
		yyi = yystate - YYDELTA;
	else {
		if (*(yyp = &yyact[yypact[yystate]]) >= 0) {
			/* the state has shifts: look for the token */
			NEEDTOKEN
			yyq = yyp;
			yyi = yychar;
			while (yyi < *yyp++)
				;
			if (yyi == yyp[-1]) {
				yystate = ~yyq[yyq - yyp];
				yyval = yylval;
				yychar = -1;
				if (yyerrflag)
					yyerrflag--;
				goto yyStack;
			}
		}

		/* no shift: take the default action */
		if (yystate >= NSTATES(yydef))
			goto yyError;
		if ((yyi = yydef[yystate]) < 0) {
			yyp = &yyex[~yyi];
			NEEDTOKEN
			while ((yyi = *yyp) >= 0 && yyi != yychar)
				yyp += 2;
			yyi = yyp[1];
		}
	}

	/* reduce by rule yyi */
	yyj = yyrlen[yyi];
	yyps -= yyj;
	yypvt = yypv;
	yypv -= yyj;
	yyval = yypv[1];
	switch (yyi) {
	case 3:		/* deffile : statements */
		yywarning("Missing LIBRARY");
		break;
	case RULE(29):	/* header : LIBRARY modname libinit */
		if (yypvt[-1].str != NULL)
			setmodulepath(yypvt[-1].str);
		break;
	case RULE(28):	/* header : NAME modname apptype */
		yywarning("Missing LIBRARY");
		break;
	case 4:		/* statement : CODE attributes */
		if (code_attributes)
			yywarning("Duplicate CODE");
		code_attributes = yypvt[0].attrs;
		break;
	case 5:		/* statement : DATA attributes */
		if (dataattrs)
			yywarning("Duplicate DATA");
		dataattrs = yypvt[0].attrs;
		break;
	case RULE(27):	/* statement : REALMODE */
		yywarning("Invalid option");
		break;
#ifdef BC30				/* match: the rules with an empty action have a case, which leaves a jump */
	case 6:		/* segments : (nothing) */
		break;
	case RULE(6):	/* segment : modname1 class number2 attributes */
		break;
	case RULE(24):	/* attributes: 24 to 26 */
		break;
	case RULE(25):
		break;
	case RULE(26):
		break;
#endif
	case RULE(23):	/* exetype : DOS4 */
		yywarning("Illegal option");
		break;
	case RULE(22):	/* export : symbol alias ordinal nodata words */
		addimport(yypvt[-4].str, yypvt[-2].num, yypvt[0].num);
		break;
	case RULE(7):		/* ordinal : (nothing) */
		yyval.num = NOWORD;
		break;
	case RULE(8):		/* ordinal : '@' count */
		yyval.num = yypvt[0].num;
		break;
	case RULE(21):	/* ordinal : '@' count RESIDENTNAME */
		/* bug: this makes every ordinal below 8000h 0; `|' may have been meant */
		yyval.num = yypvt[-1].num & 0x8000;
		break;
	case RULE(20):	/* nodata : NODATA */
		yywarning("Windows only");
		break;
	case RULE(9):		/* words : (nothing) */
		yyval.num = NOWORD;
		break;
	case RULE(19):	/* count : NUMBER */
		yyval.num = yylval.num;
		break;
#ifdef BC30
	case RULE(18):
		break;
#endif
	case RULE(10):	/* modname : (nothing) */
		yyval.str = NULL;
		break;
	case RULE(17):	/* symbol : NAMEWORD */
		idstr[0] = strlen(yytext);
		memcpy(idstr + 1, yytext, idstr[0] + 1);
		yyval.str = idstr;
		break;
	case RULE(16):	/* symbol : ANYWORD */
		idstr[0] = strlen(yytext);
		memcpy(idstr + 1, yytext, idstr[0] + 1);
		yyval.str = idstr;
		break;
	case RULE(15):	/* symbol : STRING. bug: the quotes stay in the name */
		idstr[0] = strlen(yytext);
		memcpy(idstr + 1, yytext, idstr[0] + 1);
		yyval.str = idstr;
		break;
#ifdef BC30
	case RULE(14):
		break;
	case RULE(13):
		break;
#endif
	case RULE(12):	/* modname : NAMEWORD */
		yyval.str = strdup(yytext);
		break;
	case RULE(11):	/* modname : STRING */
		yyval.str = strdup(yytext);
		break;
	case YYRACCEPT:
		YYACCEPT;
	case YYRERROR:
		goto yyError;
	}

	/* find the new state for the symbol on the rule's left side */
	yyp = &yygo[yypgo[yyi]];
	yyq = yyp++;
	yyi = *yyps;
	while (yyi < *yyp++)
		;
	yystate = ~(yyi == *--yyp ? yyq[yyq - yyp] : *yyq);
	goto yyStack;

yyError:
	switch (yyerrflag) {
	case 0:				/* a new error */
		yynerrs++;
		yyi = yychar;
		yyerror("Syntax error");
		if (yyi != yychar) {
			/* yyerror() has changed the token: try again */
			yyerrflag++;
			goto yyEncore;
		}
	case 1:				/* fewer than three tokens since the last one */
	case 2:
		yyerrflag = 3;
		/* go back to a state that can shift `error' (no rule of this grammar has it) */
		for (; yyps > &yys[0]; yyps--, yypv--) {
			if (*yyps >= NSTATES(yypact))
				continue;
			yyp = &yyact[yypact[*yyps]];
			yyq = yyp;
			do
				;
			while (YYERRCODE < *yyp++);
			if (YYERRCODE == yyp[-1]) {
				yystate = ~yyq[yyq - yyp];
				goto yyStack;
			}
		}
		YYABORT;
	case 3:				/* no token shifted since the last error: skip this one */
		if (yychar == 0)
			break;
		yychar = -1;
		goto yyEncore;
	}
	YYABORT;
}
