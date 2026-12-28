/* opts: -O -Z -Vs */
/* MANIP.CPP: The manipulators with a parameter (IOMANIP.H).
 * One module of the library: ../../rtl/lib/iostream has it as six files, with the code of
 * Borland C++ 2.0's compiler.
 *
 * match: in IOMANIP.H these functions are `return SMANIP(typ)(apply, value);'. The compiler
 * that made the library built that object in the caller's object and then copied it onto
 * itself, which is harmless; Borland C++ 2.0's leaves the copy out. So here
 * the constructor does both steps: set() stores the members and copy() copies them from the
 * object that set() returns, which is the same one. */
#include <iostream.h>

/* NAME(value): the object that `stream << NAME(value)' and `stream >> NAME(value)' take, with
 * the members of IOMANIP.H's SMANIP(TYPE): the function to call on the stream and the value to
 * call it with */
#define MANIPULATOR(name, type, apply)						\
class name##_object {								\
	ios& _Cdecl (*fn)(ios&, type);						\
	type arg;								\
	name##_object& set(type value) { fn = apply; arg = value; return *this; }	\
	void copy(name##_object& from) { fn = from.fn; arg = from.arg; }	\
public:										\
	name##_object(type value) { copy(set(value)); }			\
};										\
name##_object _Cdecl name(type value)						\
{										\
	return value;								\
}

/* setbase: chooses one conversion flag, or none for a base that is not 8, 10 or 16 */
static ios& _Cdecl usebase(ios& s, int b)
{
	long f = 0;

	if (b == 16) f = ios::hex;
	else if (b == 10) f = ios::dec;
	else if (b == 8) f = ios::oct;
	s.setf(f, ios::basefield);
	return s;
}
MANIPULATOR(setbase, int, usebase)

/* resetiosflags: turns format flags off */
static ios& _Cdecl clearflags(ios& s, long f)
{
	s.unsetf(f);
	return s;
}
MANIPULATOR(resetiosflags, long, clearflags)

/* setiosflags: turns format flags on */
static ios& _Cdecl addflags(ios& s, long f)
{
	s.setf(f);
	return s;
}
MANIPULATOR(setiosflags, long, addflags)

/* setfill: the character that pads a field */
static ios& _Cdecl usefill(ios& s, int c)
{
	s.fill(c);
	return s;
}
MANIPULATOR(setfill, int, usefill)

/* setprecision: the digits of a floating-point number */
static ios& _Cdecl useprecision(ios& s, int n)
{
	s.precision(n);
	return s;
}
MANIPULATOR(setprecision, int, useprecision)

/* setw: the field width of the next item */
static ios& _Cdecl usewidth(ios& s, int n)
{
	s.width(n);
	return s;
}
MANIPULATOR(setw, int, usewidth)
