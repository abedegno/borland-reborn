/* opts: -mc -p -zCDEMANGLER_TEXT (Borland C++ 2.0's BCC, not 3.0's) */
/* in 3.0: 184 at 0000 */
/* cc in 3.0: BC30 */
/* opts in 3.0: -ml -2 -p -Y -O -Z -d -G -K -b- */
/* UNMANGLE.C: turns a Borland C++ 2.0 mangled name ("@class@member$qi") back
   into C++ ("class::member(int)").

   The mangled form: '@', the class name (absent for a plain function), '@',
   the member name, then '$q' and the argument types.  A member name that
   starts with "$b" is an operator or a constructor ("$bctr") or destructor
   ("$bdtr"); one that starts with "$o" is a conversion operator, whose
   target type follows.  Types: v void, c char, s short, i int, l long,
   f float, d double, g long double, e "..."; prefixes u unsigned, z signed
   (printed as nothing), x const, w volatile, up huge, ur _seg; p/r near
   pointer/reference, m/n far pointer/reference; a<dim>$ array; q<args>$<ret>
   function; a decimal length then that many characters: a class name;
   t<digit> repeats an earlier argument type (1-9, then a-z for 10-35).
   Borland C++ 3.0 adds: M<class><type> a pointer to a member of the class;
   '@' inside a class name, for a class in a class; "%name$args%" the class of
   a template, where an argument is t<type>, or i, g or m, a type, '$' and a
   number, the name of something global, or a class, '$' and its member's
   name; and "@$vc1$..." for a thunk that calls a virtual function.

   TLINK 4.0 has the source without 3.0's additions (../../../bc20/tlink/src/UNMANGLE.C).
   A malformed name jumps back to unmangle() with LONGJMP(), which ends the
   text with "...". */

#ifdef IDE	/* the IDE has these under other names */
#define LOWER_CASE	TOLOWER
#define SETJMP	SET_JUMP
#define LONGJMP	LONG_JUMP
#define STRING_COMPARE_N	COMPARELETTERS
#endif

/* the run-time library's string and memory routines (far pascal) */
extern int far pascal STRING_COMPARE(char far *a, char far *b);
extern int far pascal STRING_COMPARE_N(char far *a, char far *b, unsigned n);
extern unsigned far pascal STRING_LENGTH(char far *string);
extern char far * far pascal STRING_COPY(char far *destination, char far *source);
extern char far * far pascal RTL_STRNCPY(char far *destination, char far *source,
	unsigned n);
extern void far pascal RTL_MEMMOVE(void far *destination, void far *source,
	unsigned count);
extern char far * far pascal STRING_APPEND(char far *destination, char far *source);
extern int far pascal LOWER_CASE(int c);	/* CHARCASE.C */

/* SETJMP.ASM: a jump buffer holds 10 words */
typedef unsigned JUMP_BUFFER[10];
extern int far pascal SETJMP(JUMP_BUFFER far *buffer);
extern void far pascal LONGJMP(JUMP_BUFFER far *buffer, int value);

extern char cdecl _ctype[];	/* the character table (CTYPE.ASM) */
#define isdigit(c)	(_ctype[(c) + 1] & 2)
#define islower(c)	(_ctype[(c) + 1] & 8)
#define isalnum(c)	(_ctype[(c) + 1] & (2 | 4 | 8))

/* a mark like the one in TDUMP.C. Nothing reads it. */
char unmangler_stamp[] = "$*$*$*\0\0\0\3UNMANGLER";

/* Spells a virtual-call thunk of the only kind there is, 1: `code' has three
   letters, and then three fields that each end with '$'. */
static void near spell_thunk(char *to, char *code, int thunk_kind)
{
	switch (thunk_kind) {
	case 1:
		STRING_COPY(to, "__vc1$thunk__[");
		to += 14;
		*to++ = *code++;
		*to++ = ',';
		*to++ = *code++;
		*to++ = ',';
		*to++ = *code++;
		*to++ = ',';
		while (*code != '$')
			*to++ = *code++;
		*to++ = ',';
		code++;
		while (*code != '$')
			*to++ = *code++;
		*to++ = ',';
		code++;
		while (*code != '$')
			*to++ = *code++;
		*to++ = ']';
		code++;
		*to = 0;
		break;
	}
}

/* operator names: the mangled spelling after "$b", and the C++ one */
static struct {
	char near *mangled;
	char near *name;
} operators[] = {
	{ "add", "+" }, { "adr", "&" }, { "and", "&" }, { "asg", "=" },
	{ "land", "&&" }, { "lor", "||" }, { "call", "()" }, { "cmp", "~" },
	{ "fnc", "()" },
	{ "dec", "--" }, { "dele", "delete" }, { "div", "/" }, { "eql", "==" },
	{ "geq", ">=" }, { "gtr", ">" }, { "inc", "++" }, { "ind", "*" },
	{ "leq", "<=" }, { "lsh", "<<" }, { "lss", "<" }, { "mod", "%" },
	{ "mul", "*" }, { "neq", "!=" }, { "new", "new" }, { "not", "!" },
	{ "or", "|" }, { "rand", "&=" }, { "rdiv", "/=" }, { "rlsh", "<<=" },
	{ "rmin", "-=" }, { "rmod", "%=" }, { "rmul", "*=" }, { "ror", "|=" },
	{ "rplu", "+=" }, { "rrsh", ">>=" }, { "rsh", ">>" }, { "rxor", "^=" },
	{ "sub", "-" }, { "subs", "[]" }, { "xor", "^" }, { "arow", "->" },
	{ 0, 0 }
};

/* In TLINK the names of these give their order, in the IDE the last one comes first. */
static JUMP_BUFFER failed;		/* where a malformed name jumps to */
static char _ss *arena_next;		/* the next free byte of the argument arena (UNMANGLE's stack) */
static unsigned arena_room;		/* free bytes in it */
static int member_of;		/* decode_type()'s `name' is the class of a pointer
				   to a member function */
static int templseen;		/* copy_name() has reached a template's arguments */

static void near decode_type(char **source, char **destination,
	unsigned *room, char *name);

/* the C++ spelling of operator `name' (the part after "$b") */
static char near * near operator_name(char *name)
{
	struct { char near *mangled; char near *name; } *p;

	for (p = (void far *)operators; p->mangled && STRING_COMPARE(p->mangled, name);
	     p++)
		;
	if (p->mangled == 0)
		LONGJMP(&failed, 1);
	return p->name;
}

/* Copies the class name `from' to `to' (room bytes), with '@' as "::" and a
   template's arguments in <>. Returns the length. */
static unsigned near copy_name(char *to, char *from, unsigned room)
{
	unsigned start;
	unsigned limit;
	int kind;

	start = (unsigned)to;
	limit = (unsigned)to + room;
	for (; *from; from++) {
		if ((unsigned)to >= limit)
			LONGJMP(&failed, 1);
		if (*from == '@') {
			*to++ = ':';
			*to++ = ':';
		} else if (*from == '%') {
			from++;
			while (*from != '$') {
				if (*from == 0)
					LONGJMP(&failed, 1);
				*to++ = *from++;
			}
			*to++ = '<';
			while (*from == '$') {
				templseen = 1;
				from++;
				kind = *from;
				from++;
				room = limit - (unsigned)to;
				if (kind == 't')
					decode_type(&from, &to, &room, 0);
				else {
					/* a value: its type is decoded, but not shown */
					char *saved_to;
					unsigned saved_room;

					saved_to = to;
					saved_room = room;
					decode_type(&from, &to, &room, 0);
					to = saved_to;
					room = saved_room;
					if (*from != '$')
						LONGJMP(&failed, 1);
					from++;
					switch (kind) {
						char *class_name;

					case 'g':
						*to++ = '&';
						/* falls through */
					case 'i':
						while (*from != '$' && *from != '%')
							*to++ = *from++;
						break;
					case 'm':
						*to++ = '&';
						class_name = from;
						while (*from != '$') {
							if (*from == 0)
								LONGJMP(&failed, 1);
							from++;
						}
						*from = 0;
						room = limit - (unsigned)to;
						to += copy_name(to, class_name, room);
						*to++ = ':';
						*to++ = ':';
						from++;
						while (*from != '$' && *from != '%') {
							if ((unsigned)to >= limit)
								LONGJMP(&failed, 1);
							*to++ = *from++;
						}
						break;
					default:
						LONGJMP(&failed, 1);
					}
				}
				if (*from == '$')
					*to++ = ',';
			}
			*to++ = '>';
			if (*from != '%' || from[1] != '@')
				break;
		} else
			*to++ = *from;
	}
	*to = 0;
	return (unsigned)to - start;
}

/* What follows the template that starts at p, a '%'. A type argument that
   is a class has a length, which is skipped as it is, for the name may have a
   '%' of its own. */
char * far pascal skip_template(char *p)
{
	char *end;

	end = p + STRING_LENGTH(p);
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

/* Reads a decimal length at *pp and the name of that many characters after
   it.  The name is moved down over the last digit and given a terminating
   0, so that *pp ends up pointing at it as a string.  In 3.0 *length has an
   '@' twice, since it becomes "::". */
static void near read_length(char * *pp, unsigned *length)
{
	int n = 0;
	unsigned i;
	char *p = *pp;

	do {
		n = n * 10 + *p - '0';
		p++;
	} while (isdigit(*p));
	if (STRING_LENGTH(p) < n)
		LONGJMP(&failed, 1);
	p--;
	RTL_MEMMOVE(p, p + 1, n);
	p[n] = 0;
	*pp = p;
	for (i = n; i != 0; i--) {
		if (*p == '@')
			n++;
		p++;
	}
	*length = n;
}

static void near decode_arguments(char **source,
	char **destination, unsigned *room);

/* Decodes one type at *source into *destination (at most *room characters),
   with `name' (a declarator such as " near", or 0) placed where C++ puts it:
   "int near*" for a pointer, "void (near*)(int)" for a pointer to a
   function. */
static void near decode_type(char **source,
	char **destination, unsigned *room, char *name)
{
	char *word;
	char *s;
	char *d;
	unsigned length;
	char *qualifier;

	s = *source;
	d = *destination;
	qualifier = 0;
	/* prefixes */
	for (;;) {
		switch (*s) {
		case 'u':
			if (s[1] == 'p')
				qualifier = " huge ";
			else if (s[1] == 'r')
				qualifier = " _seg ";
			else {
				word = "unsigned ";
			}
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
			length = STRING_LENGTH(word);
			if (*room >= length) {
				STRING_COPY(d, word);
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
	length = STRING_LENGTH(word);
	if (*room >= length) {
		STRING_COPY(d, word);
		d += length;
		*room -= length;
	} else
		*room = 0;
	s++;
	goto done;
compound:
	if (isdigit(*s)) {
		/* a class name */
		unsigned written;

		read_length(&s, &length);
		if (*room >= length) {
			written = copy_name(d, s, *room);
			d += written;
			*room -= written;
		} else
			*room = 0;
		s += length + 1;
	} else if (*s == 'p' || *s == 'r' || *s == 'm' || *s == 'n') {
		/* a pointer or a reference: the type pointed to, then the
		   declarator */
		int is_function;
		unsigned n;
		int is_reference;
		char is_const, is_volatile;
		char *t;

		is_reference = 0;
		if (qualifier == 0) {
			is_reference = *s == 'r' || *s == 'm';
			if (*s == 'p' || *s == 'r')
				qualifier = " near";
			else
				qualifier = " far";
		}
		s++;
		t = s;
		is_const = is_volatile = 0;
		for (;;) {
			if (*t == 'x')
				is_const = 1;
			else if (*t == 'w')
				is_volatile = 1;
			else
				break;
			t++;
		}
		is_function = 0;
		if (*t == 'q') {
			/* a pointer to a function: "(near*)", and a const or
			   volatile member function's qualifiers after it */
			is_function++;
			qualifier++;
			s = t;
		}
		decode_type(&s, &d, room, qualifier);
		if (is_function) {
			if (is_const && *room > 6) {
				STRING_COPY(d, " const");
				d += 6;
				*room -= 6;
			}
			if (is_volatile && *room > 9) {
				STRING_COPY(d, " volatile");
				d += 9;
				*room -= 9;
			}
		} else {
			if (!isalnum(d[-1]))
				qualifier++;	/* no space after a '*' or ')' */
			n = STRING_LENGTH(qualifier);
			if (*room > n) {
				STRING_COPY(d, qualifier);
				d += n;
				*d++ = is_reference ? '&' : '*';
				*room -= n + 1;
			}
		}
	} else if (*s == 'a') {
		/* an array: the element type, then the dimensions */
		char dimensions[90];
		unsigned n;

		n = 0;
		do {
			dimensions[n++] = '[';
			s++;
			if (*s == '0')
				s++;
			while (*s && *s != '$')
				dimensions[n++] = *s++;
			if (*s)
				s++;
			dimensions[n++] = ']';
		} while (*s == 'a');
		dimensions[n] = 0;
		decode_type(&s, &d, room, 0);
#ifdef IDE	/* match: written the other way round in the IDE's */
		if (n + 2 <= *room) {
#else
		if (*room >= n + 2) {
#endif
			STRING_COPY(d, dimensions);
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
		/* a function: "(name*)(arguments)", then the return type
		   moved to the front */
		char *t;
		unsigned n;

		t = d;
		s++;
		if (*room >= 3) {
			*d++ = '(';
			(*room)--;
			if (name)
			    if (member_of) {
				length = copy_name(d, name, *room);
				d += length;
				*room -= length;
				if (*room >= 2) {
					STRING_COPY(d, "::");
					d += 2;
					*room -= 2;
				}
			    } else
			    {
				n = STRING_LENGTH(name);
				if (*room >= n + 2) {
					STRING_COPY(d, name);
					d += n;
					*room -= n;
				}
			    }
			*d++ = '*';
			*d++ = ')';
			*room -= 2;
			*d = 0;
		} else
			*room = 0;
		decode_arguments(&s, &d, room);
		if (*s == '$') {
			char *start;
			char returned[64];

			s++;
			start = d;
			decode_type(&s, &d, room, 0);
			n = STRING_LENGTH(start);
			if (n < 64) {
				STRING_COPY(returned, start);
				RTL_MEMMOVE(t + n, t, start - t);
				RTL_MEMMOVE(t, returned, n);
			}
		}
	} else if (*s == 'M') {
		/* a pointer to a member: of a function the class goes with the
		   name, else it follows the type */
		char *class_name;
		unsigned class_length;
		char *function_class;
		int points_to_function;

		s++;
		class_name = s;
		read_length(&class_name, &class_length);
		s += class_length + 1;
		points_to_function = 0;
		function_class = 0;
		if (*s == 'q') {
			points_to_function++;
			function_class = class_name;
			member_of = 1;
		}
		decode_type(&s, &d, room, function_class);
		member_of = 0;
		if (!points_to_function) {
			if (*room != 0) {
				*d++ = ' ';
				*room -= 2;	/* bug: it was one */
			}
			length = copy_name(d, class_name, *room);
			d += length;
			*room -= length;
			if (*room >= 3) {
				STRING_COPY(d, "::*");
				d += 3;
				*room -= 3;
			}
		}
	} else if (*s)
		LONGJMP(&failed, 1);
done:
	*d = 0;
	*source = s;
	*destination = d;
	return;
}

/* Decodes an argument list at *source: "(int,char near*)".  Each argument
   type is also kept in the arena, so that a later "t<n>" can repeat it. */
static void near decode_arguments(char **source,
	char **destination, unsigned *roomp)
{
	unsigned k;
	unsigned count;
	char *s;
	char *d;
	unsigned room;
	unsigned length;
	unsigned saved_room;
	char _ss *saved_arena;
	char *start;
	unsigned size;
	char _ss *arguments[36];

	s = *source;
	d = *destination;
	room = *roomp;
	count = 0;
	saved_room = arena_room;
	saved_arena = arena_next;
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
					k = *s - '0';
				else if (islower(*s))
					k = *s - ('a' - 10);
				else
					LONGJMP(&failed, 1);
				if (k > count)
					LONGJMP(&failed, 1);
				if (*s)
					s++;
				if (arguments[k]) {
					length = STRING_LENGTH(arguments[k]);
					if (room >= length) {
						STRING_COPY(d, arguments[k]);
						d += length;
						room -= length;
					} else
						room = 0;
				} else
					LONGJMP(&failed, 1);
			} else {
				start = d;
				decode_type(&s, &d, &room, 0);
				size = STRING_LENGTH(start) + 1;
				if (arena_room >= size) {
					arguments[count] = arena_next;
					STRING_COPY(arena_next, start);
					arena_next += size;
					arena_room -= size;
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
	arena_room = saved_room;
	arena_next = saved_arena;
	*source = s;
	*destination = d;
	*roomp = room;
}

/* What follows the last "::" in name. */
static char * near last_name(char *name)
{
	char *p;

	for (p = name; *p; p++)
		if (*p == ':' && p[1] == ':')
			name = p + 2;
	return name;
}

/* Demangles `name' into buffer (size bytes; with a member's arguments when
   arguments is nonzero) and copies the class name to classname and the
   member name to member, either of which may be 0.  A name that does not
   start with '@' is copied as it is.  Returns 0 for a plain name, 1 for a
   member function or data, 2 a constructor, 3 a destructor, 4 an operator,
   5 a conversion operator, 6 a member without arguments, 7 (3.0) a thunk that
   calls a virtual function. */
enum name_kind { NK_PLAIN, NK_MEMBER, NK_CONSTRUCTOR, NK_DESTRUCTOR, NK_OPERATOR,
	NK_CONVERSION, NK_NO_ARGUMENTS, NK_THUNK };

enum name_kind far pascal UNMANGLE(char *name, char *buffer, int size,
	char *classname, char *member, int arguments)
{
	char *p;
	char *out;
	char *member_name;
	char *class_name;
	char *class_out;	/* where the class name went */
	unsigned length;
	int room;
	char is_const, is_volatile;
	enum name_kind kind;
	char arena_space[128];
	char copy[64];
	int thunk_kind;

	if (name == 0)
		return NK_PLAIN;
	if (*name != '@') {
		STRING_COPY(buffer, name);
		return NK_PLAIN;
	}
	if (buffer) {
		char *q;
		unsigned end;

		q = buffer;
		end = (unsigned)q + size;
		do
			*q++ = 0;
		while ((unsigned)q < end);
	}
	member_of = 0;
	RTL_STRNCPY(copy, name, 62);
	copy[62] = 0;
	/* a name in upper case only (from an object file made with /U) is
	   brought to lower case */
	for (p = copy + 1; *p; p++)
		if (*p >= 'a' && *p <= 'z')
			goto cased;
	for (p = copy + 1; *p; p++)
		*p = LOWER_CASE(*p);
cased:
	p = copy + 1;
	if (*p == '$' && (p[1] == 'b' || p[1] == 'o'))
		p += 3;
	while (*p) {
		if (*p == '@' || *p == '$')
			break;
		if (*p == '%')
			p = skip_template(p);
		else
			p++;
	}
	if (*p == 0) {
		if (*name == '@' && name[1] == '%') {
			templseen = 0;
			if (SETJMP(&failed) == 0) {
				if (buffer)
					copy_name(buffer, name + 1, size);
				if (member)
					copy_name(member, name + 1, size);
				return NK_PLAIN;
			}
			if (templseen) {
				if (buffer)
					STRING_APPEND(buffer, "...>");
				if (member)
					STRING_APPEND(member, "...>");
				return NK_PLAIN;
			}
		}
plain:
		if (buffer)
			STRING_COPY(buffer, name);
		if (member)
			STRING_COPY(member, name);
		return NK_PLAIN;
	}
	if (*p == '@') {
		char *q;

		for (q = p + 1; *q; q++)	/* the last '@' ends the class's name */
			if (*q == '@')
				p = q;
			else if (*q == '$')
				break;
			else if (*q == '%')
				q = skip_template(q);
		*p++ = 0;
		class_name = copy + 1;
		while (isdigit(*p))
			p++;
		member_name = p;
		if (*p == '$' && (p[1] == 'b' || p[1] == 'o'))
			p += 3;
		while (*p && *p != '$')
			p++;
		if (*p == 0) {
			kind = NK_NO_ARGUMENTS;
			goto named;
		}
	} else {
		class_name = 0;
		member_name = copy + 1;
		if (member_name == p) {
			if (STRING_COMPARE_N(p, "$vc1$", 5) != 0)
				goto plain;
			p += 5;
			kind = NK_THUNK;
			thunk_kind = 1;
			goto named;
		}
	}
	*p++ = 0;
	if (*member_name == '$') {
		member_name += 2;
		if (member_name[-1] == 'b') {
			if (STRING_COMPARE(member_name, "ctr") == 0)
				kind = NK_CONSTRUCTOR;
			else if (STRING_COMPARE(member_name, "dtr") == 0)
				kind = NK_DESTRUCTOR;
			else
				kind = NK_OPERATOR;
		} else
			kind = NK_CONVERSION;
	} else
		kind = NK_MEMBER;
named:
	class_out = 0;
	if (classname)
		copy_name(classname, class_name, size);
	if (member) {
		if (buffer == 0) {
			out = member;
			arguments = 0;
			room = 63;
			if (SETJMP(&failed))
				goto overflow;
			goto spell;
		}
		STRING_COPY(member, member_name);
	}
	if (buffer == 0)
		return kind;
	out = buffer;
	room = size - 5u;
	if (SETJMP(&failed)) {
overflow:
		buffer[size - 4u] = 0;	/* room for "..." (match: unsigned 4) */
		STRING_APPEND(out, "...");
		return kind;
	}
	arena_next = arena_space;
	arena_room = 128;
	if (class_name) {
		class_out = out;
		length = copy_name(out, class_name, room);
		out += length;
		*out++ = ':';
		*out++ = ':';
		room -= length + 2;
	}
spell:
	switch (kind) {
	case NK_DESTRUCTOR:
		*out++ = '~';
		/* falls through: the class name */
	case NK_CONSTRUCTOR:
		if (class_out) {	/* the class's own name, without those around it */
			char *colon;

			colon = out - 2;
			if (colon[-1] == ':')
				colon--;
			*colon = 0;
			STRING_COPY(out, last_name(class_out));
			out += STRING_LENGTH(out);
			*colon = ':';
		} else
			out += copy_name(out, class_name, room);
		break;
	case NK_OPERATOR:
		STRING_COPY(out, "operator ");
		out += 9;
		STRING_COPY(out, operator_name(member_name));
		break;
	case NK_CONVERSION:
		STRING_COPY(out, "operator ");
		out += 9;
		room -= 9;
		decode_type(&member_name, &out, &room, 0);
		kind = NK_CONVERSION;
		break;
	case NK_MEMBER:
	case NK_NO_ARGUMENTS:
		STRING_COPY(out, member_name);
		break;
	case NK_THUNK:
		spell_thunk(out, p, thunk_kind);
		break;
	}
	if (!arguments)
		return kind;
	out += STRING_LENGTH(out);
	room = buffer + size - out - 1;
	if (room < 0)
		room = 0;
	is_const = is_volatile = 0;
	for (;;) {
		if (*p == 'x')
			is_const = 1;
		else if (*p == 'w')
			is_volatile = 1;
		else
			break;
		p++;
	}
	if (*p == 'q') {
		p++;
		decode_arguments(&p, &out, &room);
	}
	if (is_const) {
		if (room < 6)
			goto overflow;
		STRING_APPEND(out, " const");
	}
	if (is_volatile) {
		if (room < 9)
			goto overflow;
		STRING_APPEND(out, " volatile");
	}
	return kind;
}
