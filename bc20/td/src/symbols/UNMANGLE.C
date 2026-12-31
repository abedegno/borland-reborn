/* target: ovr072 */
/* tprof: ovr115 */
/* tdw: seg025_0CC6 */
/* td286: seg091 */
/* td286 bc30: seg095 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr124 */
/* tdw bc30: seg033_0000 */
/* tprofw bc30: seg027_0000 */
/* td bc30: ovr073 */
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
   Version 3.0 knows more:
	Mxxx	pointer to a member of the class xxx, which is written as a class above
	x and w	also before q, for member functions that are const or volatile
	%...%	behind the name of a template: its arguments, each with a letter and a $ before it: "$tTYPE", "$iTYPE$NUMBER",
		"$gTYPE$NAME" for an address, "$mTYPE$CLASS$MEMBER" for that of a member
	@	in the name of a class: a class in a class
	$vc1$	the code that calls a virtual function through a pointer to a member
   A name that does not have this form jumps back to readableName(), and "..." is put behind what there is. */
#include <ctype.h>
#include "CLIB.H"
#include "TASKS.H"
#include "UNMANGLE.H"

#ifdef BC30
/* TO gets the readable form of what follows on "$vc1$": three letters and three numbers, with a $ behind each */
static void near thunkName(char *to, char *from, int kind)
{
	switch (kind) {
	case 1:
		strcpy(to, "__vc1$thunk__[");
		to += 14;
		*to++ = *from++;
		*to++ = ',';
		*to++ = *from++;
		*to++ = ',';
		*to++ = *from++;
		*to++ = ',';
		while (*from != '$')
			*to++ = *from++;
		*to++ = ',';
		from++;
		while (*from != '$')
			*to++ = *from++;
		*to++ = ',';
		from++;
		while (*from != '$')
			*to++ = *from++;
		*to++ = ']';
		from++;
		*to = 0;
	}
}
#endif

/* the operators: as they are written behind "$b", and in C++ */
static struct operator {
	char *mangled;
	char *name;
} operators[] = {
#ifdef BC30				/* seven are written in another way than in 2.0 */
	{ "add", "+" }, { "adr", "&" }, { "and", "&" }, { "asg", "=" },
	{ "land", "&&" }, { "lor", "||" }, { "call", "()" }, { "cmp", "~" },
	{ "fnc", "()" }, { "dec", "--" }, { "dele", "delete" }, { "div", "/" },
	{ "eql", "==" }, { "geq", ">=" }, { "gtr", ">" }, { "inc", "++" },
#else
	{ "add", "+" }, { "addr", "&" }, { "and", "&" }, { "asgn", "=" },
	{ "band", "&&" }, { "bor", "||" }, { "call", "()" }, { "cmp", "~" },
	{ "comp", "~" }, { "decr", "--" }, { "dele", "delete" }, { "div", "/" },
	{ "eql", "==" }, { "geq", ">=" }, { "gtr", ">" }, { "incr", "++" },
#endif
	{ "ind", "*" }, { "leq", "<=" }, { "lsh", "<<" }, { "lss", "<" },
	{ "mod", "%" }, { "mul", "*" }, { "neq", "!=" }, { "new", "new" },
	{ "not", "!" }, { "or", "|" }, { "rand", "&=" }, { "rdiv", "/=" },
	{ "rlsh", "<<=" }, { "rmin", "-=" }, { "rmod", "%=" }, { "rmul", "*=" },
	{ "ror", "|=" }, { "rplu", "+=" }, { "rrsh", ">>=" }, { "rsh", ">>" },
	{ "rxor", "^=" }, { "sub", "-" }, { "subs", "[]" }, { "xor", "^" },
	{ "arow", "->" }, { 0, 0 }
};

static taskState failed;		/* where a name goes that has another form */
#ifdef BC30
static int toMember;			/* decodeType() writes a pointer to a member function: PREFIX is its class */
static int inArguments;			/* there was an argument of a template */
#endif
static char *arenaNext;			/* the next free byte in the arena, which holds the arguments for "tN" */
static unsigned arenaRoom;		/* bytes that are left there */

#define ARENA_SIZE	128
#define MOST_ARGUMENTS	35		/* "tz" */

static void near pascal decodeArguments(char **source, char **destination, unsigned *roomLeft);

#ifdef BC30
static void near pascal decodeType(char **source, char **destination, unsigned *room, char *prefix);
#endif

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

#ifdef BC30
/* put the name FROM of a class at TO, in at most ROOM characters: "@" becomes "::", and "%$ti%" "<int>". Gives its new length */
static int near expandName(char *to, char *from, unsigned room)
{
	char *end;
	int kind;
	char *start;

	start = to;
	end = to + room;
	while (*from) {
		if (to >= end)
			jumpFrame(&failed, 1);
		if (*from == '@') {
			*to++ = ':';
			*to++ = ':';
		} else if (*from == '%') {
			from++;
			while (*from != '$') {
				if (*from == 0)
					jumpFrame(&failed, 1);
				*to++ = *from++;
			}
			*to++ = '<';
			while (*from == '$') {
				inArguments = 1;
				from++;
				kind = *from++;
				room = end - to;
				if (kind == 't')
					decodeType(&from, &to, &room, 0);
				else {
					char *savedTo;
					unsigned savedRoom;

					savedTo = to;		/* the type is only skipped */
					savedRoom = room;
					decodeType(&from, &to, &room, 0);
					to = savedTo;
					room = savedRoom;
					if (*from != '$')
						jumpFrame(&failed, 1);
					from++;
					switch (kind) {
					case 'g':
						*to++ = '&';
						/* fall through */
					case 'i':
						while (*from != '$' && *from != '%')
							*to++ = *from++;
						break;
					case 'm': {
						char *class;

						*to++ = '&';
						class = from;
						while (*from != '$') {
							if (*from == 0)
								jumpFrame(&failed, 1);
							from++;
						}
						*from = 0;
						to += expandName(to, class, room = end - to);
						*to++ = ':';
						*to++ = ':';
						from++;
						while (*from != '$' && *from != '%') {
							if (to >= end)
								jumpFrame(&failed, 1);
							*to++ = *from++;
						}
						break;
					}
					default:
						jumpFrame(&failed, 1);
					}
				}
				if (*from == '$')
					*to++ = ',';
			}
			*to++ = '>';
		} else
			*to++ = *from;
		from++;
	}
	*to = 0;
	return to - start;
}

char * far skipTemplate(char *p)
{
	char *end;

	end = p + strlen(p);
	while (*++p != '%') {
		if (*p == 0)
			return p;
		if (*p == '$' && p[1] == 't') {		/* the name of a class can have a template, too */
			unsigned n = 0;

			p += 2;
			while (isdigit(*p)) {
				n = n * 10 + *p - '0';
				p++;
			}
			p += n - 1;
		}
	}
	if (p >= end)
		return end;
	return p + 1;
}
#endif

/* read a number at *AT, and the name of so many characters behind it. The name is moved down over the last digit to make
   room for a 0, and *AT is then its start */
static void near pascal readLength(char **at, unsigned *length)
{
	register char *p;	/* match: register */
#ifdef BC30
	int n = 0;
	int left;

	p = *at;
#else
	int n;

	p = *at;
	n = 0;
#endif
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
#ifdef BC30
	left = n;
	while (left != 0) {			/* expandName() makes two characters of an @ */
		if (*p == '@')
			n++;
		p++;
		left--;
	}
#endif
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
#ifdef BC30
		if (*room >= length) {
			int n;

			n = expandName(d, s, *room);
			d += n;
			*room -= n;
		} else
			*room = 0;
		/* bug (read, not run): readLength() has counted each @ twice, so this goes too far behind a class in a class */
#else
		if (*room >= length) {
			strcpy(d, s);
			d += length;
			*room -= length;
		} else
			*room = 0;
#endif
		s += length + 1;
	} else if (*s == 'p' || *s == 'r' || *s == 'm' || *s == 'n') {
		int isFunction;
		int isReference;
		unsigned n;
#ifdef BC30
		char isConst;
		char isVolatile;
		char *p;
#endif

		isReference = 0;
		if (qualifier == 0) {
			isReference = *s == 'r' || *s == 'm';
#ifdef BC30
			if (*s == 'p' || *s == 'r')
				qualifier = " near";
			else
				qualifier = " far";
		}
		s++;
		p = s;
		isConst = isVolatile = 0;
		for (;;) {
			if (*p == 'x')
				isConst = 1;
			else if (*p == 'w')
				isVolatile = 1;
			else
				break;
			p++;
		}
		isFunction = 0;
		if (*p == 'q') {
			isFunction++;
			qualifier++;			/* without its blank */
			s = p;
		}
		decodeType(&s, &d, room, qualifier);
		if (isFunction) {
			if (isConst && *room > 6) {
				strcpy(d, " const");
				d += 6;
				*room -= 6;
			}
			if (isVolatile && *room > 9) {
				strcpy(d, " volatile");
				d += 9;
				*room -= 9;
			}
		} else {
			if (!isalnum(d[-1]))
				qualifier++;
			n = strlen(qualifier);
			if (*room > n) {
				strcpy(d, qualifier);
				d += n;
				*d++ = isReference ? '&' : '*';
				*room -= n + 1;
			}
		}
#else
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
#endif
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
#if defined(BC30) && !defined(TD286)	/* match */
		if (n + 2 <= *room) {
#else
		if (*room >= n + 2) {
#endif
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
#ifdef BC30
		char *front;
#else
		register char *front;	/* match: register */
#endif

		front = d;
		s++;
		if (*room >= 3) {
			*d++ = '(';
#ifdef BC30
			(*room)--;
			if (prefix) {
				if (toMember) {
					length = expandName(d, prefix, *room);
					d += length;
					*room -= length;
					if (*room >= 2) {
						strcpy(d, "::");
						d += 2;
						*room -= 2;
					}
				} else {
					unsigned n;

					n = strlen(prefix);
					if (*room >= n + 2) {
						strcpy(d, prefix);
						d += n;
						*room -= n;
					}
				}
			}
			*d++ = '*';
			*d++ = ')';
			*room -= 2;
#else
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
#endif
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
#ifdef BC30
	} else if (*s == 'M') {			/* a pointer to a member */
		char *class;
		unsigned n;
		int isFunction;
		char *classOfFunction;

		s++;
		class = s;
		readLength(&class, &n);
		s += n + 1;
		isFunction = 0;
		classOfFunction = 0;
		if (*s == 'q') {
			isFunction++;
			classOfFunction = class;
			toMember = 1;
		}
		decodeType(&s, &d, room, classOfFunction);
		toMember = 0;
		if (!isFunction) {
			if (*room) {
				*d++ = ' ';
				*room -= 2;	/* bug (read, not run): with room for one this gives 65535 */
			}
			length = expandName(d, class, *room);
			d += length;
			*room -= length;
			if (*room >= 3) {
				strcpy(d, "::*");
				d += 3;
				*room -= 3;
			}
		}
#endif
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
	unsigned n;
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
#ifdef BC30
				if (n > count)
					jumpFrame(&failed, 1);
#endif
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
				/* bug (read, not run) in 2.0: arenaRoom never gets smaller, so more than 128 bytes of arguments run
				   over the end of the arena (the later version in ../tdump counts) */
				if (arenaRoom >= size) {
					arguments[count] = arenaNext;
					strcpy(arenaNext, start);
					arenaNext += size;
#ifdef BC30
					arenaRoom -= size;
#endif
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

#ifdef BC30
/* the last part of the class NAME: what comes behind its last "::" */
static char * near lastPart(char *name)
{
	char *p;
	char *last;

	last = name;
	for (p = last; *p; p++)
		if (*p == ':' && p[1] == ':')
			last = p + 2;
	return last;
}

/* put the readable form of NAME into TO, which has SIZE bytes; with the class before it and, when WITHARGUMENTS, the
   arguments behind it. CLASSNAME gets the class and MEMBER the member alone. Each of the three may be 0, but a name
   that is not mangled is always copied to TO. When WITHARGUMENTS is NAME_OF_CLASS and NAME has only one part, it is that of a class
   with template arguments. The result is one of RN_ */
int far pascal readableName(char *name, char *to, int size, char *className, char *member, int withArguments)
{
	char *p;
	char *out;
	char *text;			/* the start of the whole text */
	char *start;			/* and of the member in it */
	char *memberPart;
	char *classPart;
	char *classText;		/* the class in the text, or 0 */
	unsigned length;
	int room;
	char arena[ARENA_SIZE];
	char copy[64];
	enum nameKind kind;
	int thunkKind;

	if (name == 0)
		return RN_PLAIN;
	if (*name != '@') {
		strcpy(to, name);
		return RN_PLAIN;
	}
	if (to) {
		char *q;
		char *end;

		q = to;
		end = q + size;
		do
			*q++ = 0;
		while (q < end);
	}
	toMember = 0;
	strncpy(copy, name, sizeof(copy) - 2);
	copy[sizeof(copy) - 2] = 0;
	for (p = copy + 1; *p; p++)		/* without small letters it is one for a function that is declared pascal */
		if (*p >= 'a' && *p <= 'z')
			goto asWritten;
	for (p = copy + 1; *p; p++)
		*p = tolower(*p);
asWritten:
	p = copy + 1;
	if (*p == '$' && (p[1] == 'b' || p[1] == 'o'))
		p += 3;
	while (*p) {
		if (*p == '@' || *p == '$')
			break;
		if (*p == '%')
			p = skipTemplate(p);
		else
			p++;
	}
	if (*p == 0) {
		if (withArguments == NAME_OF_CLASS && *name == '@') {
			inArguments = 0;
			if (saveFrame(&failed) == 0) {
				if (to)
					expandName(to, name + 1, size - 1);
				if (member)
					expandName(member, name + 1, size - 1);
				return RN_PLAIN;
			} else if (inArguments) {
				if (to)
					strcat(to, "...>");
				if (member)
					strcat(member, "...>");
				return RN_PLAIN;
			}
		}
plain:
		if (to)
			strcpy(to, name);
		if (member)
			strcpy(member, name);
		return RN_PLAIN;
	}
	if (*p == '@') {
		char *q;

		for (q = p + 1; *q; q++) {	/* the class goes on to the last @ */
			if (*q == '@')
				p = q;
			else if (*q == '$')
				break;
			else if (*q == '%')
				q = skipTemplate(q);	/* bug (read, not run): this skips the @ behind the template, too */
		}
		*p++ = 0;
		classPart = copy + 1;
		while (isdigit(*p))
			p++;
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
		if (memberPart == p) {
			if (strncmp(p, "$vc1$", 5) != 0)
				goto plain;
			p += 5;
			kind = RN_THUNK;
			thunkKind = 1;
			goto named;
		}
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
	classText = 0;
	if (className)
		expandName(className, classPart, size);	/* bug (read, not run): without a class CLASSPART is 0, and the start of
							   the data segment is read */
	if (member) {
		if (!to) {
			/* bug (read, not run): ROOM and FAILED are not set on this way */
			out = member;
			withArguments = 0;
			goto writeMember;
		}
		strcpy(member, memberPart);
	}
	if (!to)
		return kind;
	text = out = to ? to : member;
	room = size - (sizeof("...") + 1);
	if (saveFrame(&failed)) {
		to[size - sizeof("...")] = 0;
		strcat(out, "...");
		return kind;
	}
	arenaNext = arena;
	arenaRoom = ARENA_SIZE;
	if (classPart && to) {
		classText = out;
		length = expandName(out, classPart, room);
		out += length;
		*out++ = ':';
		*out++ = ':';
		room -= length + 2;
	}
writeMember:
	start = out;
	switch (kind) {
	case RN_DESTRUCTOR:
		*out++ = '~';			/* and the name of the class */
	case RN_CONSTRUCTOR:
		if (classText) {
			char *end;

			end = out - 2;
			if (end[-1] == ':')
				end--;
			*end = 0;
			strcpy(out, lastPart(classText));
			out += strlen(out);
			*end = ':';
		} else
			out += expandName(out, classPart, room);
		break;
	case RN_OPERATOR:
		strcpy(out, "operator ");
		out += 9;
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
		strncat(out, memberPart, room);
		break;
	case RN_THUNK:
		thunkName(out, p, thunkKind);
	}
	if (!withArguments || !to)
		return kind;
	if (member)
		strcpy(member, start);
	length = strlen(out);
	out += length;
	room = size - (out - text) - 1;
	if (room < 0)
		room = 0;
	if (*p == 'q') {
		p++;
		decodeArguments(&p, &out, &room);
	}
	return kind;
}
#else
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
#endif
