/* opts: -O1 -Vs */
/* CONSTREA: constream, a stream that writes to the text window of the screen. Several can have a window each: the one
   written to last is the current one, and its window, colours and cursor go to conio before the next one takes over. */
#include <constrea.h>

conbuf *conbuf::current = 0;	/* the one that conio's settings belong to */
long constream::isCon_ = 0;	/* the format flag that marks a constream */

conbuf::conbuf()
{
	gettextinfo(&data);
	cursortype = _NORMALCURSOR;
}

int conbuf::overflow(int c)
{
	activate();
	if (c == '\n')
		putch('\r');
	return putch(c);
}

/* gives conio the settings of this window */
void conbuf::makeActive()
{
	::window(data.winleft, data.wintop, data.winright, data.winbottom);
	::textattr(data.attribute);
	::gotoxy(data.curx, data.cury);
	_setcursortype(cursortype);
}

/* keeps conio's settings, before another window becomes the current one */
void conbuf::makeInactive()
{
	gettextinfo(&data);
}

/* makes this window the current one */
void conbuf::swap()
{
	if (current != 0)
		current->makeInactive();
	makeActive();
	current = this;
}

/* cin shows what was written before it waits for keys */
constream::constream() : ostream(&buf)
{
	cin.tie(this);
	setf(ios::unitbuf);
	if (isCon_ == 0)
		isCon_ = bitalloc();
	setf(isCon_);
}

/* The manipulators do nothing with a stream that is not a constream. */

ostream& _Cdecl clreol(ostream& stream)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->clreol();
	return stream;
}

ostream& _Cdecl highvideo(ostream& stream)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->highvideo();
	return stream;
}

ostream& _Cdecl lowvideo(ostream& stream)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->lowvideo();
	return stream;
}

ostream& _Cdecl normvideo(ostream& stream)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->normvideo();
	return stream;
}

ostream& _Cdecl delline(ostream& stream)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->delline();
	return stream;
}

ostream& _Cdecl insline(ostream& stream)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->insline();
	return stream;
}

static ostream& _Cdecl ChangeCursor(ostream& stream, int shape)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->setcursortype(shape);
	return stream;
}

omanip_int cdecl setcrsrtype(int shape)
{
	return omanip_int(ChangeCursor, shape);
}

static ostream& _Cdecl ChangeAttr(ostream& stream, int attr)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->textattr(attr);
	return stream;
}

omanip_int cdecl setattr(int attr)
{
	return omanip_int(ChangeAttr, attr);
}

static ostream& _Cdecl MoveCursor(ostream& stream, int x, int y)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->gotoxy(x, y);
	return stream;
}

omanip_int_int cdecl setxy(int x, int y)
{
	return omanip_int_int(MoveCursor, x, y);
}

static ostream& _Cdecl ChangeBackground(ostream& stream, int color)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->textbackground(color);
	return stream;
}

omanip_int cdecl setbk(int color)
{
	return omanip_int(ChangeBackground, color);
}

static ostream& _Cdecl ChangeColor(ostream& stream, int color)
{
	if (constream::isCon(stream))
		((constream&)stream).rdbuf()->textcolor(color);
	return stream;
}

omanip_int cdecl setclr(int color)
{
	return omanip_int(ChangeColor, color);
}
