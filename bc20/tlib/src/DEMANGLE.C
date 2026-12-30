/* target: DEMANGLE */
/* opts: -mc -O -Z */
/* DEMANGLE.C: turning Borland C++ mangled names back into C++ for the listing file.
 *
 * A mangled name is '@' [class '@'] name ['$' type-codes]: "@foo$qi" is foo(int),
 * "@X@$bctr$qv" is X::X(), "@X@$badd$qr1X" is X::operator +(X &). The type codes:
 *   v void  c char  s short  i int  l long  f float  d double  g long double  e ...
 *   u unsigned  z signed  x const  w volatile  (up / ur: huge / _seg pointer)
 *   p near pointer  n far pointer  r near reference  m far reference
 *   q function (arguments, then '$' and the return type)  a array (dimensions)
 *   <digits><name> a class name  t<n> the nth argument type again
 * Borland C++ 3.0 adds:
 *   M<class><type> a pointer to a member of the class
 *   @ inside a class name: a class in a class
 *   %name$args% the class of a template; an argument is t<type>, or i, g or m, a type, '$' and
 *   a number, the name of something global, or a class, '$' and the name of its member
 *   @$vc1$... a thunk that calls a virtual function
 * unmangle() is the entry point; dtype() spells one type and dargs() an argument list,
 * each consuming the code as it goes. A malformed name longjmps to bad, and the result is
 * cut short with "...".
 *
 * Compiled straight to an object (no -B): the code keeps redundant ss: prefixes on stack
 * arrays reached through SI, which Turbo C writes in its own objects and every TASM drops.
 * With register variables on, Turbo C 2.01 puts int locals in SI and DI by itself, but not
 * shorts: dtype()'s two shorts are on the stack in the original too. */
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <mem.h>
#include <setjmp.h>

#ifdef BC30
/* a marker like the one in CMDLINE.C */
char unmanglerstamp[] = "$*$*$*\0\0\0\3UNMANGLER";

/* Spells a virtual-call thunk of the kind VCKIND (only 1 exists): SRC has three letters and three fields that
 * each end in '$'. */
void copythunk(char *dst, char *src, int vckind)
{
	switch (vckind) {
	case 1:
		strcpy(dst, "__vc1$thunk__[");
		dst += 14;
		*dst++ = *src++;
		*dst++ = ',';
		*dst++ = *src++;
		*dst++ = ',';
		*dst++ = *src++;
		*dst++ = ',';
		while (*src != '$')
			*dst++ = *src++;
		*dst++ = ',';
		src++;
		while (*src != '$')
			*dst++ = *src++;
		*dst++ = ',';
		src++;
		while (*src != '$')
			*dst++ = *src++;
		*dst++ = ']';
		src++;
		*dst = 0;
	}
}

#endif
/* The operator functions, by their mangled names ($b<name>) */
struct optab {
	char near *name;
	char near *op;
} optab[] = {
	{"add", "+"},
	{"adr", "&"},
	{"and", "&"},
	{"asg", "="},
	{"land", "&&"},
	{"lor", "||"},
	{"call", "()"},
	{"cmp", "~"},
#ifdef BC30
	{"fnc", "()"},
#endif
	{"dec", "--"},
	{"dele", "delete"},
	{"div", "/"},
	{"eql", "=="},
	{"geq", ">="},
	{"gtr", ">"},
	{"inc", "++"},
	{"ind", "*"},
	{"leq", "<="},
	{"lsh", "<<"},
	{"lss", "<"},
	{"mod", "%"},
	{"mul", "*"},
	{"neq", "!="},
	{"new", "new"},
	{"not", "!"},
	{"or", "|"},
	{"rand", "&="},
	{"rdiv", "/="},
	{"rlsh", "<<="},
	{"rmin", "-="},
	{"rmod", "%="},
	{"rmul", "*="},
	{"ror", "|="},
	{"rplu", "+="},
	{"rrsh", ">>="},
	{"rsh", ">>"},
	{"rxor", "^="},
	{"sub", "-"},
	{"subs", "[]"},
	{"xor", "^"},
	{"arow", "->"},
	{0, 0}
};

static jmp_buf bad;		/* where a malformed name ends up */
static unsigned poolfree;	/* room left in poolptr */
static char _ss *poolptr;	/* the next free byte of unmangle()'s buffer of argument types */
#ifdef BC30
static int memberof;		/* dtype()'s QUAL is the class of a pointer to a member function */
static int templseen;		/* copyname() has got as far as a template's arguments */
#endif

void dargs(char **src, char **dst, unsigned *roomp);
#ifdef BC30
void dtype(char **src, char **dst, unsigned *room, char *qual);
#endif

/* Appends STR (COPYN: of length len) to the output, as far as there is room. */
#define COPY(str) \
	len = strlen(str); \
	COPYN(str)

#define COPYN(str) \
	if (*room >= len) { \
		strcpy(d, str); \
		d += len; \
		*room -= len; \
	} else \
		*room = 0

/* The operator for a mangled operator name ("add" -> "+"). */
char near *opname(char *name)
{
	struct optab *p;

	for (p = optab; p->name != NULL && strcmp(p->name, name) != 0; p++)
		;
	if (p->name == NULL)
		longjmp(bad, 1);
	return p->op;
}

#ifdef BC30
/* Copies the class name SRC to DST, ROOM bytes long, with '@' as "::" and a template with its arguments in <>.
 * Returns the length. */
unsigned copyname(char *dst, char *src, unsigned room)
{
	unsigned start;
	register unsigned limit;
	register int kind;

	start = (unsigned)dst;
	limit = (unsigned)dst + room;
	for (; *src; src++) {
		if ((unsigned)dst >= limit)
			longjmp(bad, 1);
		if (*src == '@') {
			*dst++ = ':';
			*dst++ = ':';
		} else if (*src == '%') {
			src++;
			while (*src != '$') {
				if (*src == 0)
					longjmp(bad, 1);
				*dst++ = *src++;
			}
			*dst++ = '<';
			while (*src == '$') {
				templseen = 1;
				src++;
				kind = *src;
				src++;
				room = limit - (unsigned)dst;
				if (kind == 't')
					dtype(&src, &dst, &room, NULL);
				else {
					char *savedst;
					unsigned saveroom;
					savedst = dst;		/* the value's type is not shown */
					saveroom = room;
					dtype(&src, &dst, &room, NULL);
					dst = savedst;
					room = saveroom;
					if (*src != '$')
						longjmp(bad, 1);
					src++;
					switch (kind) {
						char *member;
					case 'g':
						*dst++ = '&';
					case 'i':
						while (*src != '$' && *src != '%')
							*dst++ = *src++;
						break;
					case 'm':
						*dst++ = '&';
						member = src;
						while (*src != '$') {
							if (*src == 0)
								longjmp(bad, 1);
							src++;
						}
						*src = 0;
						room = limit - (unsigned)dst;
						dst += copyname(dst, member, room);
						*dst++ = ':';
						*dst++ = ':';
						src++;
						while (*src != '$' && *src != '%') {
							if ((unsigned)dst >= limit)
								longjmp(bad, 1);
							*dst++ = *src++;
						}
						break;
					default:
						longjmp(bad, 1);
					}
				}
				if (*src == '$')
					*dst++ = ',';
			}
			*dst++ = '>';
			if (*src != '%' || src[1] != '@')
				break;
		} else
			*dst++ = *src;
	}
	*dst = 0;
	return (unsigned)dst - start;
}

/* The end of the template that starts at P, a '%': what follows the closing '%'. A length in a type argument
 * says how much to skip, for the name may have a '%' of its own. */
char *skiptempl(char *p)
{
	char *end;

	end = p + strlen(p);
	while (*++p != '%') {
		if (*p == 0)
			return p;
		if (*p == '$' && p[1] == 't') {
			unsigned n;
			n = 0;
			p += 2;
			while (isdigit(*p)) {
				n = n * 10 + *p - '0';
				p++;
			}
			p += n - 1;
		}
	}
	return p >= end ? end : p + 1;
}

#endif
/* Reads the decimal length before a class name at **PP, and leaves *PP pointing at the
 * name, NUL-terminated in place (the name is moved back over the last digit). In 3.0 *OUT counts an '@' twice,
 * since it becomes "::". */
void getnum(char **pp, unsigned *out)
{
	char *p;
#ifdef __BORLANDC__
	register int n;
#else
	register unsigned n;
#endif
#ifdef BC30
	register unsigned i;
#endif

#ifdef BC30
	n = 0;
	p = *pp;
#else
	p = *pp;
	n = 0;
#endif
	do
		n = n * 10 + *p - '0';
	while (isdigit(*++p));
	if (strlen(p) < n)
		longjmp(bad, 1);
	p--;
	memmove(p, p + 1, n);
	p[n] = 0;
	*pp = p;
#ifdef BC30
	for (i = n; i != 0; i--) {
		if (*p == '@')
			n++;
		p++;
	}
#endif
	*out = n;
}

/* Spells the type coded at *SRC into *DST, with *ROOM bytes left there; both pointers are
 * moved past what was used. QUAL is a pointer's " near"/" far" to put inside a function
 * type's parentheses: "int (far *)(void)". */
void dtype(char **src, char **dst, unsigned *room, char *qual)
{
	char *str;
	char *s;
	char *d;
	unsigned len;
	char *ptrname;

	s = *src;
	d = *dst;
	ptrname = NULL;
	for (;;) {
		switch (*s) {
		case 'u':
			if (s[1] == 'p')
				ptrname = " huge ";
			else if (s[1] == 'r')
				ptrname = " _seg ";
			else
				str = "unsigned ";
			break;
		case 'z':
			str = "";
			break;
		case 'x':
			str = "const ";
			break;
		case 'w':
			str = "volatile ";
			break;
		default:
			goto basic;
		}
		s++;
		if (ptrname != NULL)
			continue;
		COPY(str);
		*d = 0;
	}
basic:
	switch (*s) {
	case 'v':
		str = "void";
		break;
	case 'c':
		str = "char";
		break;
	case 's':
		str = "short";
		break;
	case 'i':
		str = "int";
		break;
	case 'l':
		str = "long";
		break;
	case 'f':
		str = "float";
		break;
	case 'd':
		str = "double";
		break;
	case 'g':
		str = "long double";
		break;
	case 'e':
		str = "...";
		break;
	default:
		goto compound;
	}
	COPY(str);
	s++;
	goto done;
compound:
	if (isdigit(*s)) {
#ifdef BC30
		register unsigned n;
		getnum(&s, &len);
		if (*room >= len) {
			n = copyname(d, s, *room);
			d += n;
			*room -= n;
		} else
			*room = 0;
#else
		getnum(&s, &len);
		COPYN(s);
#endif
		s += len + 1;
	} else if (*s == 'p' || *s == 'r' || *s == 'm' || *s == 'n') {
		short qcount;
		short isref;
		char iscon;
		char isvol;
		char *p;
#ifdef __BORLANDC__
		unsigned n;
#else
		register unsigned n;
#endif
		isref = 0;
		if (ptrname == NULL) {
			isref = *s == 'r' || *s == 'm';
			if (*s == 'p' || *s == 'r')
				ptrname = " near";
			else
				ptrname = " far";
		}
		s++;
		p = s;
		iscon = isvol = 0;
		for (;; p++) {
			if (*p == 'x')
				iscon = 1;
			else if (*p == 'w')
				isvol = 1;
			else
				break;
		}
		qcount = 0;
		if (*p == 'q') {
			qcount++;
			ptrname++;
			s = p;
		}
		dtype(&s, &d, room, ptrname);
		if (qcount) {
			if (iscon && *room > 6) {
				strcpy(d, " const");
				d += 6;
				*room -= 6;
			}
			if (isvol && *room > 9) {
				strcpy(d, " volatile");
				d += 9;
				*room -= 9;
			}
		} else {
			if (!isalnum(d[-1]))
				ptrname++;
			n = strlen(ptrname);
			if (*room > n) {
				strcpy(d, ptrname);
				d += n;
				*d++ = isref ? '&' : '*';
				*room -= n + 1;
			}
		}
	} else if (*s == 'a') {
		char dims[90];
		register int n;
		n = 0;
		do {
			dims[n++] = '[';
			s++;
			if (*s == '0')
				s++;
			while (*s != 0 && *s != '$')
				dims[n++] = *s++;
			if (*s != 0)
				s++;
			dims[n++] = ']';
		} while (*s == 'a');
		dims[n] = 0;
		dtype(&s, &d, room, NULL);
		if (*room >= n + 2) {
			strcpy(d, dims);
			d += n;
			*room -= n;
		} else if (*room >= 2) {
			*d++ = '[';
			*d++ = ']';
			*d = 0;
			*room -= 2;
		} else
			*room = 0;
	} else if (*s == 'q') {
		char *start;
		register unsigned n;
		start = d;
		s++;
		if (*room >= 3) {
			*d++ = '(';
#ifdef BC30
			(*room)--;
			if (qual != NULL)
			    if (memberof) {
				len = copyname(d, qual, *room);
				d += len;
				*room -= len;
				if (*room >= 2) {
					strcpy(d, "::");
					d += 2;
					*room -= 2;
				}
			    } else {
#else
			if (qual != NULL) {
#endif
				n = strlen(qual);
				if (*room >= n + 2) {
					strcpy(d, qual);
					d += n;
					*room -= n;
				}
			}
			*d++ = '*';
			*d++ = ')';
#ifdef BC30
			*room -= 2;
#else
			*room -= 3;
#endif
			*d = 0;
		} else
			*room = 0;
		dargs(&s, &d, room);
		if (*s == '$') {
			char buf[64];
			char *mid;
			s++;
			mid = d;
			dtype(&s, &d, room, NULL);
			n = strlen(mid);
			if (n < 64) {
				strcpy(buf, mid);
				memmove(start + n, start, mid - start);
				memmove(start, buf, n);
			}
		}
#ifdef BC30
	} else if (*s == 'M') {
		char *class;
		unsigned classlen;
		char *funcclass;
		register int isfunc;
		s++;
		class = s;
		getnum(&class, &classlen);
		s += classlen + 1;
		isfunc = 0;
		funcclass = NULL;
		if (*s == 'q') {
			isfunc++;
			funcclass = class;
			memberof = 1;
		}
		dtype(&s, &d, room, funcclass);
		memberof = 0;
		if (!isfunc) {
			if (*room != 0) {
				*d++ = ' ';
				*room -= 2;	/* bug: it was one */
			}
			len = copyname(d, class, *room);
			d += len;
			*room -= len;
			if (*room >= 3) {
				strcpy(d, "::*");
				d += 3;
				*room -= 3;
			}
		}
#endif
	} else if (*s != 0)
		longjmp(bad, 1);
done:
	*d = 0;
	*src = s;
	*dst = d;
}

/* Spells an argument list "(int, char *)": the codes up to the next '$' or the end. Each
 * argument's spelling is kept in poolptr for later t<n> codes. */
void dargs(char **src, char **dst, unsigned *roomp)
{
#ifndef BC30
	char *start;
#endif
#ifdef TC101
	unsigned k;
#endif
	char *s;
	char *d;
	unsigned room;
#ifndef TC101
	unsigned len;
#endif
#ifndef BC30
	int n;
#endif
	char _ss *seen[36];
	unsigned savefree;
	char _ss *savepool;
	register int i;
#ifdef TC101
	register unsigned len;
#else
#ifdef BC30
	register unsigned n;
#else
	register unsigned k;
#endif
#endif

	s = *src;
	d = *dst;
	room = *roomp;
	n = 0;
	savefree = poolfree;
	savepool = poolptr;
	if (room > 0) {
		*d++ = '(';
		room--;
		*d = 0;
	}
	if (*s == 'v')
		s++;
	else
		for (;;) {
			seen[++n] = NULL;
			if (*s == 't') {
				s++;
				if (isdigit(*s))
					i = *s - '0';
				else if (islower(*s))
					i = *s - 'a' + 10;
				else
					longjmp(bad, 1);
#ifdef BC30
				if (i > n)
					longjmp(bad, 1);
#endif
				if (*s)
					s++;
				if (seen[i] != NULL) {
					len = strlen(seen[i]);
					if (room >= len) {
						strcpy(d, seen[i]);
						d += len;
						room -= len;
					} else
						room = 0;
				} else
					longjmp(bad, 1);
			} else {
#ifdef BC30
				char *start;
				unsigned k;
#endif
				start = d;
				dtype(&s, &d, &room, NULL);
				k = strlen(start) + 1;
				if (poolfree >= k) {
					seen[n] = poolptr;
					strcpy(poolptr, start);
					poolptr += k;
#ifndef TC101				/* bug: Turbo C++ 1.01 never counts what the pool holds */
					poolfree -= k;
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
	poolfree = savefree;
	poolptr = savepool;
	*src = s;
	*dst = d;
	*roomp = room;
}

#ifdef BC30
/* What follows the last "::" in NAME. */
char *lastname(char *name)
{
	char *p;

	for (p = name; *p; p++)
		if (*p == ':' && p[1] == ':')
			name = p + 2;
	return name;
}

#endif
/* Writes SRC as C++ to DEST (at most MAXLEN bytes), its class name to QUALP and its base
 * name to BASEP (either may be NULL), with the argument list when DOARGS. Returns the
 * kind of name: 0 not mangled (copied as it is), 1 a function, 2 a constructor, 3 a
 * destructor, 4 an operator, 5 a conversion operator, 6 a data member, 7 a virtual-call thunk. A name all in upper
 * case (from a case-insensitive link) is lower-cased first. */
#ifdef TC101
int unmangle(char *src, char *dest, unsigned maxlen, char *qualP, char *baseP, int doArgs)
#else
#ifdef __BORLANDC__
int unmangle(char *src, char *dest, unsigned maxlen, char *qualP, char *baseP, int doArgs)
#else
int unmangle(char *src, char *dest, register unsigned maxlen, char *qualP, char *baseP, int doArgs)
#endif
#endif
{
	char *p;
	char *d;
	char *name;
	char *qual;
#ifdef BC30
	char *class;		/* where the class name went */
#ifdef __BORLANDC__
	unsigned n;
#endif
	int room;
#else
	unsigned room;
#endif
	char iscon;
	char isvol;
	char pool[128];
	char buf[63];
#ifdef __BORLANDC__
	register int kind;
#else
	volatile int kind;	/* setjmp() may return a second time */
#endif
#ifdef BC30
	int vckind;
#endif
#ifdef TC101
	register unsigned n;
#endif

	if (src == NULL)
		return 0;
	if (*src != '@') {
		strcpy(dest, src);
		return 0;
	}
#ifdef BC30
	if (dest != NULL) {
		char *q;
#ifdef __BORLANDC__
		unsigned end;
#else
		unsigned short end;	/* match: a short stays on the stack */
#endif
		q = dest;
		end = (unsigned)q + maxlen;
		do
			*q++ = 0;
		while ((unsigned)q < end);
	}
	memberof = 0;
#endif
	strncpy(buf, src, 62);
	buf[62] = 0;
	for (p = buf + 1; *p; p++)
		if (*p >= 'a' && *p <= 'z')
			goto mixed;
	for (p = buf + 1; *p; p++)
		*p = tolower(*p);
mixed:
	p = buf + 1;
	if (*p == '$' && (p[1] == 'b' || p[1] == 'o'))
		p += 3;
#ifdef BC30
	while (*p) {
		if (*p == '@' || *p == '$')
			break;
		if (*p == '%')
			p = skiptempl(p);
		else
			p++;
	}
#else
	while (*p && *p != '@' && *p != '$')
		p++;
#endif
	if (*p == 0) {
#ifdef BC30
		if (*src == '@' && src[1] == '%') {
			templseen = 0;
			if (setjmp(bad) == 0) {
				if (dest != NULL)
					copyname(dest, src + 1, maxlen);
				if (baseP != NULL)
					copyname(baseP, src + 1, maxlen);
				return 0;
			}
			if (templseen) {
				if (dest != NULL)
					strcat(dest, "...>");
				if (baseP != NULL)
					strcat(baseP, "...>");
				return 0;
			}
		}
notmangled:
#endif
		if (dest != NULL)
			strcpy(dest, src);
		if (baseP != NULL)
			strcpy(baseP, src);
		return 0;
	}
	if (*p == '@') {
#ifdef BC30
		char *q;
		for (q = p + 1; *q; q++)		/* the last '@' ends the class's name */
			if (*q == '@')
				p = q;
			else if (*q == '$')
				break;
			else if (*q == '%')
				q = skiptempl(q);
#endif
		*p++ = 0;
		qual = buf + 1;
#ifndef TC101
		for (; isdigit(*p); p++)
			;
#endif
		name = p;
		if (*p == '$' && (p[1] == 'b' || p[1] == 'o'))
			p += 3;
		while (*p && *p != '$')
			p++;
		if (*p == 0) {
			kind = 6;
			goto named;
		}
	} else {
		qual = NULL;
		name = buf + 1;
#ifdef BC30
		if (name == p) {
			if (strncmp(p, "$vc1$", 5) != 0)
				goto notmangled;
			p += 5;
			kind = 7;
			vckind = 1;
			goto named;
		}
#endif
	}
	*p++ = 0;
	if (*name == '$') {
		name += 2;
		if (name[-1] == 'b') {
			if (strcmp(name, "ctr") == 0)
				kind = 2;
			else if (strcmp(name, "dtr") == 0)
				kind = 3;
			else
				kind = 4;
		} else
			kind = 5;
	} else
		kind = 1;
named:
#ifdef BC30
	class = NULL;
	if (qualP != NULL)
		copyname(qualP, qual, maxlen);
#else
	if (qualP != NULL)
		strcpy(qualP, qual);
#endif
#ifdef TC101
	if (baseP != NULL)
		strcpy(baseP, name);
#else
	if (baseP != NULL) {
		if (dest == NULL) {
			d = baseP;
			doArgs = 0;
#ifdef BC30
			room = 63;
			if (setjmp(bad))
				goto truncated;
#endif
			goto print;
		}
		strcpy(baseP, name);
	}
#endif
	if (dest == NULL)
		return kind;
	d = dest;
#ifdef BC30
	room = maxlen - 5;
#else
	room = maxlen - 1;
#endif
	if (setjmp(bad)) {
truncated:
#ifndef TC101				/* bug: Turbo C++ 1.01 adds the dots without cutting the name */
		dest[maxlen - 4] = 0;
#endif
		strcat(d, "...");
		return kind;
	}
	poolptr = pool;
	poolfree = 128;
	if (qual != NULL) {
#if !defined(TC101) && !defined(__BORLANDC__)
		register unsigned n;

#endif
#ifdef BC30
		class = d;
		n = copyname(d, qual, room);
#else
		n = strlen(qual);
		strcpy(d, qual);
#endif
		d += n;
		*d++ = ':';
		*d++ = ':';
		room -= n + 2;
	}
print:
	switch (kind) {
	case 3:
		*d++ = '~';
	case 2:
#ifdef BC30
		if (class != NULL) {		/* the class's own name again, without those around it */
			char *colon;
			colon = d - 2;
			if (colon[-1] == ':')
				colon--;
			*colon = 0;
			strcpy(d, lastname(class));
			d += strlen(d);
			*colon = ':';
		} else
			d += copyname(d, qual, room);
#else
		strcpy(d, qual);
#endif
		break;
	case 4:
		strcpy(d, "operator ");
		d += 9;
		strcpy(d, opname(name));
		break;
	case 5:
		strcpy(d, "operator ");
		d += 9;
		room -= 9;
		dtype(&name, &d, &room, NULL);
		kind = 5;
		break;
	case 1:
	case 6:
		strcpy(d, name);
		break;
#ifdef BC30
	case 7:
		copythunk(d, p, vckind);
		break;
#endif
	}
	if (!doArgs)
		return kind;
#ifdef TC101
	n = strlen(d);
	d += n;
	room = maxlen - n - 1;	/* bug: does not count the class name before d */
#else
	d += strlen(d);
	room = dest + maxlen - d - 1;
#endif
	if (room < 0)		/* never true before 3.0: room was unsigned (kept as the original has it) */
		room = 0;
	iscon = isvol = 0;
	for (;; p++) {
		if (*p == 'x')
			iscon = 1;
		else if (*p == 'w')
			isvol = 1;
		else
			break;
	}
	if (*p == 'q') {
		p++;
		dargs(&p, &d, &room);
	}
	if (iscon) {
		if (room < 6)
			goto truncated;
		strcat(d, " const");
	}
	if (isvol) {
		if (room < 9)
			goto truncated;
		strcat(d, " volatile");
	}
	return kind;
}
