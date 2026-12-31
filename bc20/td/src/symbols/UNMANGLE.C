/* target: ovr072 */
/* tprof: ovr115 */
/* tdw: seg025_0CC6 */
/* td286: seg091 */
/* td286 bc30: seg095 */
/* opts: -mm -O -d -Y -Z */
/* UNMANGLE.C: turns a mangled C++ name ("@class@member$qi") into a readable one ("class::member(int)"). ../tdump and
   ../tlink have a later version of this file, and ../bcc makes the names.

   The mangled form is '@', the class (not for a plain function), '@', the member, "$q" and the types of the arguments.
   A member that begins with "$b" is an operator, a constructor ("$bctr") or a destructor ("$bdtr"); "$o" is a conversion,
   and the type it gives follows. The types:
	v void  c char  s short  i int  l long  f float  d double  g long double  e "..."
	u unsigned  z signed (nothing is shown)  x const  w volatile  up huge  ur _seg
	p, r	near pointer, reference; m reference and n pointer, both far
	aN$	array of N
	qARGUMENTS$TYPE	function
	a number and as many characters: the name of a class
	tN	the same as argument N: 1 to 9, and then a to z
   A name that does not have this form jumps back to readableName(), and "..." is put behind what there is. */
#include <ctype.h>
#include "CLIB.H"
#include "TASKS.H"
#include "UNMANGLE.H"

/* the operators: as they are written behind "$b", and in C++ */
static struct operator {
	char *mangled;
	char *name;
} operators[] = {
	{ "add", "+" }, { "addr", "&" }, { "and", "&" }, { "asgn", "=" },
	{ "band", "&&" }, { "bor", "||" }, { "call", "()" }, { "cmp", "~" },
	{ "comp", "~" }, { "decr", "--" }, { "dele", "delete" }, { "div", "/" },
	{ "eql", "==" }, { "geq", ">=" }, { "gtr", ">" }, { "incr", "++" },
	{ "ind", "*" }, { "leq", "<=" }, { "lsh", "<<" }, { "lss", "<" },
	{ "mod", "%" }, { "mul", "*" }, { "neq", "!=" }, { "new", "new" },
	{ "not", "!" }, { "or", "|" }, { "rand", "&=" }, { "rdiv", "/=" },
	{ "rlsh", "<<=" }, { "rmin", "-=" }, { "rmod", "%=" }, { "rmul", "*=" },
	{ "ror", "|=" }, { "rplu", "+=" }, { "rrsh", ">>=" }, { "rsh", ">>" },
	{ "rxor", "^=" }, { "sub", "-" }, { "subs", "[]" }, { "xor", "^" },
	{ "arow", "->" }, { 0, 0 }
};

static unsigned arenaRoom;		/* bytes that are left in the arena, which holds the arguments for "tN" */
static char *arenaNext;			/* the next free one */
static taskState failed;		/* where a name goes that has another form */

#define ARENA_SIZE	128
#define MOST_ARGUMENTS	35		/* "tz" */

static void near pascal decodeArguments(char **source, char **destination, unsigned *roomLeft);

/* the C++ form of the operator NAME, which is without its "$b" */
static char * near pascal operatorName(char *name)
{
	struct operator *o;

	for (o = operators; o->mangled && strcmp(o->mangled, name); o++)
		;
	if (o->mangled == 0)
		jumpFrame(&failed, 1);
	return o->name;
}

/* read a number at *AT, and the name of so many characters behind it. The name is moved down over the last digit to make
   room for a 0, and *AT is then its start */
static void near pascal readLength(char **at, unsigned *length)
{
	register char *p;	/* match: register */
	int n;

	p = *at;
	n = 0;
	do {
		n = n * 10 + *p - '0';
		p++;
	} while (isdigit(*p));
	if (strlen(p) < n)
		jumpFrame(&failed, 1);
	p--;
	memmove(p, p + 1, n);
	p[n] = 0;
	*at = p;
	*length = n;
}

/* put the type at *SOURCE at *DESTINATION, in at most *ROOM characters. PREFIX, " far" or 0, goes into the brackets of a
   pointer to a function */
static void near pascal decodeType(char **source, char **destination, register unsigned *room, char *prefix)	/* match: register */
{
	char *word;
	char *s;
	char *d;
	unsigned length;
	char *qualifier;

	s = *source;
	d = *destination;
	qualifier = 0;
	for (;;) {
		switch (*s) {
		case 'u':
			if (s[1] == 'p')
				qualifier = " huge ";
			else if (s[1] == 'r')
				qualifier = " _seg ";
			else
				word = "unsigned ";
			break;
		case 'z':
			word = "";
			break;
		case 'x':
			word = "const ";
			break;
		case 'w':
			word = "volatile ";
			break;
		default:
			goto basic;
		}
		s++;
		if (qualifier == 0) {
			length = strlen(word);
			if (*room >= length) {
				strcpy(d, word);
				d += length;
				*room -= length;
			} else
				*room = 0;
			*d = 0;
		}
	}
basic:
	switch (*s) {
	case 'v':
		word = "void";
		break;
	case 'c':
		word = "char";
		break;
	case 's':
		word = "short";
		break;
	case 'i':
		word = "int";
		break;
	case 'l':
		word = "long";
		break;
	case 'f':
		word = "float";
		break;
	case 'd':
		word = "double";
		break;
	case 'g':
		word = "long double";
		break;
	case 'e':
		word = "...";
		break;
	default:
		goto compound;
	}
	length = strlen(word);
	if (*room >= length) {
		strcpy(d, word);
		d += length;
		*room -= length;
	} else
		*room = 0;
	s++;
	goto done;
compound:
	if (isdigit(*s)) {			/* a class */
		readLength(&s, &length);
		if (*room >= length) {
			strcpy(d, s);
			d += length;
			*room -= length;
		} else
			*room = 0;
		s += length + 1;
	} else if (*s == 'p' || *s == 'r' || *s == 'm' || *s == 'n') {
		int isFunction;
		int isReference;
		unsigned n;

		isReference = 0;
		if (qualifier == 0) {
			isReference = *s == 'r' || *s == 'm';
			if (*s != 'p' && *s != 'r')
				qualifier = " far";
		}
		s++;
		isFunction = *s == 'q';
		decodeType(&s, &d, room, qualifier);
		n = strlen(qualifier);
		if (!isFunction && *room > n) {
			strcpy(d, qualifier);
			d += n;
			*d++ = isReference ? '&' : '*';
			*room -= n + 1;
		}
	} else if (*s == 'a') {			/* the type of the elements goes before the dimensions */
		char dimensions[90];
		unsigned n;

		n = 0;
		do {
			dimensions[n] = '[';
			n++;
			s++;
			if (*s == '0')
				s++;
			while (*s && *s != '$') {
				dimensions[n] = *s;
				s++;
				n++;
			}
			if (*s)
				s++;
			dimensions[n] = ']';
			n++;
		} while (*s == 'a');
		dimensions[n] = 0;
		decodeType(&s, &d, room, 0);
		if (*room >= n + 2) {
			strcpy(d, dimensions);
			d += n;
			*room -= n;
		} else if (*room >= 2) {
			*d++ = '[';
			*d++ = ']';
			*d = 0;
			*room -= 2;
		} else
			*room = 0;
	} else if (*s == 'q') {			/* a function. The type that it returns comes last, and is moved to the front */
		register char *front;	/* match: register */

		front = d;
		s++;
		if (*room >= 3) {
			*d++ = '(';
			if (prefix) {
				unsigned n;

				n = strlen(prefix);
				if (*room >= n + 2) {
					strcpy(d, prefix);
					d += n;
					*room -= n;
				}
			}
			*d++ = '*';
			*d++ = ')';
			*room -= 3;
			*d = 0;
		} else
			*room = 0;
		decodeArguments(&s, &d, room);
		if (*s == '$') {
			char returned[64];
			unsigned n;
			char *start;

			s++;
			start = d;
			decodeType(&s, &d, room, 0);
			n = strlen(start);
			if (n < sizeof(returned)) {
				strcpy(returned, start);
				memmove(front + n, front, start - front);
				memmove(front, returned, n);
			}
		}
	} else if (*s)
		jumpFrame(&failed, 1);
done:
	*d = 0;
	*source = s;
	*destination = d;
}

/* put the arguments at *SOURCE at *DESTINATION: "(int,char*)" */
static void near pascal decodeArguments(char **source, char **destination, unsigned *roomLeft)
{
	char *s;
	char *d;
	unsigned room;
	unsigned length;
	int n;
	int count;
	char *arguments[MOST_ARGUMENTS + 1];
	unsigned savedRoom;
	char *savedNext;

	s = *source;
	d = *destination;
	room = *roomLeft;
	count = 0;
	savedRoom = arenaRoom;
	savedNext = arenaNext;
	if (room > 0) {
		*d++ = '(';
		room--;
		*d = 0;
	}
	if (*s == 'v')
		s++;
	else
		for (;;) {
			count++;
			arguments[count] = 0;
			if (*s == 't') {
				s++;
				if (isdigit(*s))
					n = *s - '0';
				else if (islower(*s))
					n = *s - ('a' - 10);
				else
					jumpFrame(&failed, 1);
				if (*s)
					s++;
				if (arguments[n]) {
					length = strlen(arguments[n]);
					if (room >= length) {
						strcpy(d, arguments[n]);
						d += length;
						room -= length;
					} else
						room = 0;
				} else
					jumpFrame(&failed, 1);
			} else {
				char *start;
				unsigned size;

				start = d;
				decodeType(&s, &d, &room, 0);
				size = strlen(start) + 1;
				/* bug (read, not run): arenaRoom never gets smaller, so more than 128 bytes of arguments run
				   over the end of the arena (the later version in ../tdump counts) */
				if (arenaRoom >= size) {
					arguments[count] = arenaNext;
					strcpy(arenaNext, start);
					arenaNext += size;
				}
			}
			if (!isalnum(*s))
				break;
			if (room > 0) {
				*d++ = ',';
				*d = 0;
				room--;
			}
		}
	if (room > 0) {
		*d++ = ')';
		room--;
	}
	*d = 0;
	arenaRoom = savedRoom;
	arenaNext = savedNext;
	*source = s;
	*destination = d;
	*roomLeft = room;
}

/* put the readable form of NAME into TO, which has SIZE bytes; with the class before it and, when WITHARGUMENTS, the
   arguments behind it. CLASSNAME gets the class and MEMBER the member alone. Each of the three may be 0, but a name
   that is not mangled is always copied to TO. The result is one of RN_ */
int far pascal readableName(char *name, char *to, int size, char *className, char *member, int withArguments)
{
	char *p;
	char *out;
	char *memberPart;
	char *classPart;
	char *start;
	unsigned length;
	unsigned room;
	char arena[ARENA_SIZE];
	char copy[64];
	enum nameKind kind;

	if (name == 0)
		return RN_PLAIN;
	if (*name != '@') {
		strcpy(to, name);
		return RN_PLAIN;
	}
	strncpy(copy, name, sizeof(copy) - 2);
	copy[sizeof(copy) - 2] = 0;
	p = copy + 1;
	if (*p == '$' && (p[1] == 'b' || p[1] == 'o'))
		p += 3;
	/* bug (read, not run): P should be *P. A name that has neither '@' nor '$' is searched beyond its end, so the next test
	   finds it only by chance */
	while (p && *p != '@' && *p != '$')
		p++;
	if (*p == 0) {
		if (to)
			strcpy(to, name);
		if (member)
			strcpy(member, name);
		return RN_PLAIN;
	}
	if (*p == '@') {
		*p++ = 0;
		classPart = copy + 1;
		memberPart = p;
		if (*p == '$' && (p[1] == 'b' || p[1] == 'o'))
			p += 3;
		else if (*p == '0') {
			p++;
			memberPart++;
		}
		while (*p && *p != '$')
			p++;
		if (*p == 0) {
			kind = RN_DATA;
			goto named;
		}
	} else {
		classPart = 0;
		memberPart = copy + 1;
	}
	*p++ = 0;
	if (*memberPart == '$') {
		memberPart += 2;
		if (memberPart[-1] == 'b') {
			if (strcmp(memberPart, "ctr") == 0)
				kind = RN_CONSTRUCTOR;
			else if (strcmp(memberPart, "dtr") == 0)
				kind = RN_DESTRUCTOR;
			else
				kind = RN_OPERATOR;
		} else
			kind = RN_CONVERSION;
	} else
		kind = RN_FUNCTION;
named:
	if (className)
		strcpy(className, classPart);
	if (to == 0 && member == 0)
		return kind;
	out = to ? to : member;
	room = size - 1;
	if (saveFrame(&failed)) {
		strcat(out, "...");
		return kind;
	}
	arenaNext = arena;
	arenaRoom = ARENA_SIZE;
	if (classPart && to) {
		length = strlen(classPart);
		strcpy(out, classPart);
		out += length;
		*out++ = ':';
		*out++ = ':';
		room -= length + 2;
	}
	start = out;
	switch (kind) {
	case RN_DESTRUCTOR:
		*out++ = '~';			/* and the name of the class */
	case RN_CONSTRUCTOR:
		strcpy(out, classPart);
		break;
	case RN_OPERATOR:
		strcpy(out, "operator");
		out += 8;
		strcpy(out, operatorName(memberPart));
		break;
	case RN_CONVERSION:
		strcpy(out, "operator ");
		out += 9;
		room -= 9;
		decodeType(&memberPart, &out, &room, 0);
		kind = RN_CONVERSION;
		break;
	case RN_FUNCTION:
	case RN_DATA:
		if (*p == 'x') {
			p++;
			strcpy(out, "const ");
		} else if (*p == 'w') {
			p++;
			strcpy(out, "volatile ");
		} else
			*out = 0;
		strcat(out, memberPart);
		break;
	}
	if (!withArguments || !to)
		return kind;
	if (member)
		strcpy(member, start);
	length = strlen(out);
	out += length;
	/* bug (read, not run): the class before the name is not counted, so a long one lets the arguments run over the end of
	   TO */
	room = size - length - 1;
	if (room < 0)				/* bug (read, not run): never true, as ROOM is unsigned */
		room = 0;
	if (*p == 'q') {
		p++;
		decodeArguments(&p, &out, &room);
	}
	return kind;
}
