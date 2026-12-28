/* opts: -ml -O -Z -N -d -v */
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

   TLINK 4.0 has the same source, compiled for its own memory model (../tlink).
   A malformed name jumps back to unmangle() with longjmp(), which ends the
   text with "...". */

#include <ctype.h>
#include <mem.h>
#include <setjmp.h>
#include <string.h>

/* operator names: the mangled spelling after "$b", and the C++ one */
static struct {
	char near *mangled;
	char near *name;
} operators[] = {
	{ "add", "+" }, { "adr", "&" }, { "and", "&" }, { "asg", "=" },
	{ "land", "&&" }, { "lor", "||" }, { "call", "()" }, { "cmp", "~" },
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

static unsigned arena_room;		/* free bytes in the argument arena */
static char _ss *arena_next;		/* its next free byte (UNMANGLE's stack) */
/* the names of the three statics give the order that the original has */
static jmp_buf failed;		/* where a malformed name jumps to */

/* the C++ spelling of operator `name' (the part after "$b") */
static char near * near operator_name(char *name)
{
	struct { char near *mangled; char near *name; } *p;

	for (p = (void far *)operators; p->mangled && strcmp(p->mangled, name);
	     p++)
		;
	if (p->mangled == 0)
		longjmp(failed, 1);
	return p->name;
}

/* Reads a decimal length at *pp and the name of that many characters after
   it.  The name is moved down over the last digit and given a terminating
   0, so that *pp ends up pointing at it as a string. */
static void near read_length(char * *pp, unsigned *length)
{
	char *p = *pp;
	int n = 0;

	do {
		n = n * 10 + *p - '0';
		p++;
	} while (isdigit(*p));
	if (strlen(p) < n)
		longjmp(failed, 1);
	p--;
	memmove(p, p + 1, n);
	p[n] = 0;
	*pp = p;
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
	unsigned n;
	int is_function;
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
	if (isdigit(*s)) {
		/* a class name */
		read_length(&s, &length);
		if (*room >= length) {
			strcpy(d, s);
			d += length;
			*room -= length;
		} else
			*room = 0;
		s += length + 1;
	} else if (*s == 'p' || *s == 'r' || *s == 'm' || *s == 'n') {
		/* a pointer or a reference: the type pointed to, then the
		   declarator */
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
				strcpy(d, " const");
				d += 6;
				*room -= 6;
			}
			if (is_volatile && *room > 9) {
				strcpy(d, " volatile");
				d += 9;
				*room -= 9;
			}
		} else {
			if (!isalnum(d[-1]))
				qualifier++;	/* no space after a '*' or ')' */
			n = strlen(qualifier);
			if (*room > n) {
				strcpy(d, qualifier);
				d += n;
				*d++ = is_reference ? '&' : '*';
				*room -= n + 1;
			}
		}
	} else if (*s == 'a') {
		/* an array: the element type, then the dimensions */
		char dimensions[90];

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
	} else if (*s == 'q') {
		/* a function: "(name*)(arguments)", then the return type
		   moved to the front */
		char *t;

		t = d;
		s++;
		if (*room >= 3) {
			*d++ = '(';
			if (name) {
				n = strlen(name);
				if (*room >= n + 2) {
					strcpy(d, name);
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
		decode_arguments(&s, &d, room);
		if (*s == '$') {
			char *start;
			char returned[64];

			s++;
			start = d;
			decode_type(&s, &d, room, 0);
			n = strlen(start);
			if (n < 64) {
				strcpy(returned, start);
				memmove(t + n, t, start - t);
				memmove(t, returned, n);
			}
		}
	} else if (*s)
		longjmp(failed, 1);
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
	int k;
	int count;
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
					longjmp(failed, 1);
				if (*s)
					s++;
				if (arguments[k]) {
					length = strlen(arguments[k]);
					if (room >= length) {
						strcpy(d, arguments[k]);
						d += length;
						room -= length;
					} else
						room = 0;
				} else
					longjmp(failed, 1);
			} else {
				start = d;
				decode_type(&s, &d, &room, 0);
				size = strlen(start) + 1;
				if (arena_room >= size) {
					arguments[count] = arena_next;
					strcpy(arena_next, start);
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

/* Demangles `name' into buffer (size bytes; with a member's arguments when
   arguments is nonzero) and copies the class name to classname and the
   member name to member, either of which may be 0.  A name that does not
   start with '@' is copied as it is.  Returns 0 for a plain name, 1 for a
   member function or data, 2 a constructor, 3 a destructor, 4 an operator,
   5 a conversion operator, 6 a member without arguments. */
int unmangle(char *name, char *buffer, int size,
	char *classname, char *member, int arguments)
{
	int kind;
	char *p;
	char *out;
	char *member_name;
	char *class_name;
	unsigned length;
	unsigned room;
	char is_const, is_volatile;
	char arena_space[128];
	char copy[64];

	if (name == 0)
		return 0;
	if (*name != '@') {
		strcpy(buffer, name);
		return 0;
	}
	strncpy(copy, name, 62);
	copy[62] = 0;
	/* a name in upper case only (from an object file made with /U) is
	   brought to lower case */
	for (p = copy + 1; *p; p++)
		if (*p >= 'a' && *p <= 'z')
			goto cased;
	for (p = copy + 1; *p; p++)
		*p = tolower(*p);
cased:
	p = copy + 1;
	if (*p == '$' && (p[1] == 'b' || p[1] == 'o'))
		p += 3;
	while (*p && *p != '@' && *p != '$')
		p++;
	if (*p == 0) {
		if (buffer)
			strcpy(buffer, name);
		if (member)
			strcpy(member, name);
		return 0;
	}
	if (*p == '@') {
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
			kind = 6;
			goto named;
		}
	} else {
		class_name = 0;
		member_name = copy + 1;
	}
	*p++ = 0;
	if (*member_name == '$') {
		member_name += 2;
		if (member_name[-1] == 'b') {
			if (strcmp(member_name, "ctr") == 0)
				kind = 2;
			else if (strcmp(member_name, "dtr") == 0)
				kind = 3;
			else
				kind = 4;
		} else
			kind = 5;
	} else
		kind = 1;
named:
	if (classname)
		strcpy(classname, class_name);
	if (member) {
		if (buffer == 0) {
			out = member;
			arguments = 0;
			goto spell;
		}
		strcpy(member, member_name);
	}
	if (buffer == 0)
		return kind;
	out = buffer;
	room = size - 1;
	if (setjmp(failed)) {
overflow:
		buffer[size - 4u] = 0;	/* room for "..." (match: unsigned 4) */
		strcat(out, "...");
		return kind;
	}
	arena_next = arena_space;
	arena_room = 128;
	if (class_name) {
		length = strlen(class_name);
		strcpy(out, class_name);
		out += length;
		*out++ = ':';
		*out++ = ':';
		room -= length + 2;
	}
spell:
	switch (kind) {
	case 3:
		*out++ = '~';
		/* falls through: the class name */
	case 2:
		strcpy(out, class_name);
		break;
	case 4:
		strcpy(out, "operator ");
		out += 9;
		strcpy(out, operator_name(member_name));
		break;
	case 5:
		strcpy(out, "operator ");
		out += 9;
		room -= 9;
		decode_type(&member_name, &out, &room, 0);
		kind = 5;
		break;
	case 1:
	case 6:
		strcpy(out, member_name);
		break;
	}
	if (!arguments)
		return kind;
	out += strlen(out);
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
		strcat(out, " const");
	}
	if (is_volatile) {
		if (room < 9)
			goto overflow;
		strcat(out, " volatile");
	}
	return kind;
}
