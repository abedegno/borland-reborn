/* PICTURES: draws with every function of a graphics driver, and writes down what the driver did.

   PICTURES driver mode name [none]

   driver and mode are initgraph's numbers. The driver's and the fonts' files are in the current
   directory. name.PIC gets the screen's memory after each picture; name.LOG gets the calls of the
   video BIOS and what the driver's functions return.

   For IBM8514 this program takes interrupt 7Fh and plays the part of IBM's adapter interface: it
   writes down each call with its block. A pointer in a block is replaced by what it points to, so
   that two drivers with different offsets give the same log. With "none" there is no interface. */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <mem.h>
#include <dos.h>
#include <alloc.h>
#include <graphics.h>

#define OLD_VIDEO	0x60			/* the video BIOS while this program has interrupt 10h */
#define ADAPTER		0x7F

typedef unsigned char byte;
typedef unsigned word;
typedef void interrupt (*vector)();

extern unsigned _stklen = 24000;

static FILE *logFile, *picFile;
static int driver, mode, picture;
static int logging;

/* ---- the video BIOS ---- */

static void hex(char *title, byte far *p, word n)
{
	fprintf(logFile, "%s", title);
	while (n--)
		fprintf(logFile, " %02X", *p++);
	fprintf(logFile, "\n");
}

/* The registers that a call uses. The others have what the driver left there: addresses, too */
static void note(word ax, word bx, word cx, word dx)
{
	switch (ax >> 8) {
	case 0x00: case 0x05: case 0x0F:
		fprintf(logFile, "video %04X\n", ax);
		break;
	case 0x0B:
		fprintf(logFile, "video %04X %04X\n", ax, bx);
		break;
	default:
		if (ax >= 0x1000 && ax < 0x1010)
			fprintf(logFile, "video %04X %04X\n", ax, bx);
		else
			fprintf(logFile, "video %04X %04X %04X %04X\n", ax, bx, cx, dx);
	}
}

/* AT&T's 640 x 400 and the 3270 PC's mode are for cards that no emulator has here. In their place comes the
   memory of a Hercules card, all 64K of it, so that there is some at B800h, in one piece. */
#pragma argsused
static void interrupt video(word bp, word di, word si, word ds, word es, word dx, word cx, word bx, word ax)
{
	struct REGPACK r;

	if (logging) {
		if (ax == 0x1002)
			hex("palette", MK_FP(es, dx), 17);
		else
			note(ax, bx, cx, dx);
	}
	if (ax == 0x40 || ax == 0x74 || ax == 0x30) {
		outportb(0x3BF, 3);
		setmem(MK_FP(0xB800, 0), 0x8000, 0);
		return;
	}
	r.r_ax = ax;  r.r_bx = bx;  r.r_cx = cx;  r.r_dx = dx;
	r.r_si = si;  r.r_di = di;  r.r_bp = bp;  r.r_ds = ds;  r.r_es = es;
	intr(OLD_VIDEO, &r);
	ax = r.r_ax;  bx = r.r_bx;  cx = r.r_cx;  dx = r.r_dx;
	si = r.r_si;  di = r.r_di;  es = r.r_es;
}

/* ---- the adapter interface ---- */

#define HBBW	0x15
#define HBBR	0x17
#define HBBCHN	0x18
#define HLDPAL	0x13
#define HSPATT	0x12
#define HSLT	0x0B
#define HINIT	0x30

static int reading;			/* HBBR was the last block operation */
static word readWidth, readHeight;	/* .. and its size */
static int overEdge;			/* blocks that reach over the last column or row */

static void adapter(int number, word far *p)
{
	word n = p[0];
	char title[40];

	sprintf(title, "adapter %02X:", number);
	switch (number) {
	case HBBCHN:
		if (reading) {
			setmem(MK_FP(p[2], p[1]), p[3], 0x05);
			fprintf(logFile, "%s reads %u bytes\n", title, p[3]);
		} else
			hex(title, MK_FP(p[2], p[1]), p[3]);
		return;
	case HLDPAL:
		fprintf(logFile, "from %u, %u colours,", p[2], p[3]);
		hex(title, MK_FP(p[5], p[4]), p[3] * 4);
		return;
	case HSPATT:
		hex(title, MK_FP(p[5], p[4]), p[3]);
		return;
	case HSLT:
		if (n == 6) {
			p = MK_FP(p[3], p[2]);
			hex(title, (byte far *) p, p[0] + 2);
			return;
		}
		break;
	case HINIT:
		setmem(MK_FP(p[1], 0), 500, 0xEE);	/* it is the interface's to write to */
		fprintf(logFile, "%s memory\n", title);
		return;
	case HBBR:
		reading = 1;
		readWidth = p[2];
		readHeight = p[3];
		break;
	case HBBW:
		reading = 0;
		if (p[4] + p[2] > getmaxx() + 1 || p[5] + p[3] > getmaxy() + 1)
			overEdge++;
		break;
	}
	hex(title, (byte far *) p, n + 2);
}

/* each takes its argument off the stack, as the driver expects */
#define PROCEDURE(n)	static void huge pascal p##n(word far *p) { adapter(0x##n, p); }

PROCEDURE(00) PROCEDURE(05) PROCEDURE(06) PROCEDURE(07) PROCEDURE(08) PROCEDURE(09) PROCEDURE(0B)
PROCEDURE(0C) PROCEDURE(0D) PROCEDURE(0E) PROCEDURE(12) PROCEDURE(13) PROCEDURE(15) PROCEDURE(17)
PROCEDURE(18) PROCEDURE(20) PROCEDURE(22) PROCEDURE(30) PROCEDURE(FF)

static void far *table[0x40];

static void fillTable(void)
{
	int i;

	for (i = 0; i < 0x40; i++)
		table[i] = (void far *) pFF;
#define SET(n)	table[0x##n] = (void far *) p##n;
	SET(00) SET(05) SET(06) SET(07) SET(08) SET(09) SET(0B) SET(0C) SET(0D) SET(0E)
	SET(12) SET(13) SET(15) SET(17) SET(18) SET(20) SET(22) SET(30)
}

#pragma argsused
static void interrupt adapterTable(word bp, word di, word si, word ds, word es, word dx, word cx, word bx,
	word ax, word ip, word cs, word flags)
{
	if (ax == 0x105) {
		cx = FP_SEG(table);
		dx = FP_OFF(table);
		flags &= ~1;
	} else
		flags |= 1;
}

/* what the driver calls with no interface: interrupt 0's vector, taken for a table's first procedure */
#pragma argsused
static void huge pascal astray(word far *p)
{
	fprintf(logFile, "note: a call through interrupt 0's vector\n");
}

/* ---- the pictures ---- */

static void write(word segment)
{
	fwrite(MK_FP(segment, 0), 1, 0x8000, picFile);
}

/* the screen's memory goes to the file */
static void save(char *what)
{
	int plane;

	fprintf(logFile, "picture %d: %s\n", picture++, what);
	switch (driver) {
	case EGA: case EGA64: case VGA: case EGAMONO:
		for (plane = 0; plane < 4; plane++) {
			outport(0x3CE, 0x0004 | (plane << 8));
			write(0xA000);
			write(0xA800);
		}
		outport(0x3CE, 0x0004);
		break;
	case HERCMONO:
		write(0xB000);
		write(0xB800);
		break;
	case IBM8514:
		break;
	default:
		if (driver == MCGA && mode == MCGAHI) {
			write(0xA000);
			write(0xA800);
		} else
			write(0xB800);
	}
}

static void next(char *what)
{
	save(what);
	cleardevice();
}

/* pixels that are not black between these corners */
static int lit(int left, int top, int right, int bottom)
{
	int x, y, n = 0;

	for (y = top; y <= bottom; y++)
		for (x = left; x <= right; x++)
			if (getpixel(x, y))
				n++;
	return n;
}

static int triangle[] = { 20, 20, 150, 60, 70, 140, 20, 20 };
static char wave[8] = { 0x18, 0x3C, 0x66, 0xC3, 0x81, 0x42, 0x24, 0x99 };
static byte upperFont[1024 + 16];

static void lines(void)
{
	int i, style, colours = getmaxcolor();

	for (i = 0; i < 100; i += 7) {
		setcolor(1 + i % colours);
		line(0, i, 160, 100 - i);
		line(i, 0, 100 - i, 150);
	}
	next("lines");
	for (style = SOLID_LINE; style <= USERBIT_LINE; style++) {
		setlinestyle(style, 0xF18C, NORM_WIDTH);
		line(3, 10 + 12 * style, 190, 13 + 12 * style);
		line(200 + 7 * style, 5, 203 + 7 * style, 120);
		setlinestyle(style, 0x35A7, THICK_WIDTH);
		line(5, 80 + 9 * style, 180, 85 + 9 * style);
	}
	setlinestyle(SOLID_LINE, 0, NORM_WIDTH);
	next("line styles");
	setwritemode(XOR_PUT);
	setcolor(colours);
	for (i = 0; i < 60; i += 3)
		line(i, 0, 60 - i, 99);
	rectangle(10, 10, 90, 90);
	moveto(5, 5);
	lineto(80, 40);
	linerel(-30, 40);
	setwritemode(COPY_PUT);
	next("XOR lines");
}

static void areas(void)
{
	int i, colours = getmaxcolor();

	for (i = 0; i <= USER_FILL; i++) {
		if (i == USER_FILL)
			setfillpattern(wave, colours);
		else
			setfillstyle(i, 1 + i % colours);
		bar(3 + i % 5 * 41, 2 + i / 5 * 47, 37 + i % 5 * 41, 40 + i / 5 * 47);
	}
	next("bars");
	for (i = 1; i < USER_FILL; i += 2) {
		setfillstyle(i, colours);
		setcolor(1);
		bar3d(5 + 20 * i, 20, 20 + 20 * i, 90, 8, i & 2);
	}
	next("bars with a side");
	setfillstyle(HATCH_FILL, colours);
	fillpoly(4, triangle);
	setcolor(colours);
	drawpoly(4, triangle);
	next("polygons");
	setfillstyle(SOLID_FILL, 1);
	pieslice(80, 80, 10, 130, 50);
	setfillstyle(XHATCH_FILL, colours);
	sector(200, 80, 200, 359, 60, 30);
	setfillstyle(LTSLASH_FILL, colours);
	fillellipse(150, 150, 60, 20);
	next("pie slices");
	circle(80, 80, 40);
	arc(80, 80, 30, 200, 60);
	ellipse(200, 90, 45, 300, 70, 35);
	next("arcs");
	if (driver == IBM8514)
		return;				/* it has no flood fill */
	setcolor(colours);
	circle(80, 80, 60);
	rectangle(60, 40, 100, 150);
	line(20, 60, 140, 110);
	setfillstyle(INTERLEAVE_FILL, 1);
	floodfill(80, 80, colours);
	setfillstyle(SOLID_FILL, 1);
	floodfill(35, 90, colours);
	setfillstyle(EMPTY_FILL, 1);
	floodfill(125, 60, colours);
	setfillstyle(WIDE_DOT_FILL, 1);
	floodfill(1, 1, colours);
	next("flood fills");
}

static void characters(void)
{
	static char text[] = "Az 09 \x01\x7F{}[] jq";
	static char high[] = "\x80\xA5\xFF";
	int size;
	byte far *aligned;

	setcolor(getmaxcolor());
	for (size = 1; size <= 3; size++) {
		settextstyle(DEFAULT_FONT, HORIZ_DIR, size);
		outtextxy(5 + size, size * size * 9, text);
		fprintf(logFile, "text %d x %d\n", textwidth(text), textheight(text));
	}
	next("characters");
	for (size = 1; size <= 3; size++) {
		settextstyle(DEFAULT_FONT, VERT_DIR, size);
		outtextxy(size * size * 10, 1 + size, text);
	}
	next("characters, upwards");
	settextstyle(DEFAULT_FONT, HORIZ_DIR, 1);
	outtextxy(3, 3, high);
	if (driver != IBM8514)
		fprintf(logFile, "note: the user's font gives %d pixels\n", lit(3, 3, 26, 10));
	settextstyle(DEFAULT_FONT, VERT_DIR, 2);
	outtextxy(60, 3, high);
	next("the user's characters");
	settextstyle(DEFAULT_FONT, HORIZ_DIR, 1);
	aligned = MK_FP(FP_SEG(upperFont) + (FP_OFF(upperFont) + 15) / 16, 0);
	movmem(upperFont, aligned, 1024);
	setvect(0x1F, (vector) aligned);
	outtextxy(3, 3, high);
	if (driver != IBM8514)
		fprintf(logFile, "note: the user's font at offset 0 gives %d pixels\n", lit(3, 3, 26, 10));
	next("the user's characters at offset 0");

	setviewport(50, 40, 120, 90, 1);
	outtextxy(-4, 10, "MMMMMMMMMMMMMMM");
	outtextxy(3, -4, "MMMMMMMMMMMMMMM");
	outtextxy(3, 46, "MMMMMMMMMMMMMMM");
	settextstyle(DEFAULT_FONT, HORIZ_DIR, 2);
	outtextxy(1, 20, "MMMMMMMMMMMMMMM");
	setviewport(0, 0, getmaxx(), getmaxy(), 1);
	if (driver != IBM8514)
		fprintf(logFile, "note: outside the viewport: %d left, %d above, %d right, %d below\n",
			lit(30, 40, 49, 90), lit(50, 30, 120, 39), lit(121, 40, 140, 90), lit(50, 91, 120, 110));
	next("clipped characters");
	settextstyle(DEFAULT_FONT, HORIZ_DIR, 4);
	overEdge = 0;
	outtextxy(getmaxx() - 20, 10, "M");
	outtextxy(10, getmaxy() - 20, "M");
	if (driver == IBM8514)
		fprintf(logFile, "note: %d blocks over the edge\n", overEdge);
	next("characters at the edge");
	settextstyle(TRIPLEX_FONT, HORIZ_DIR, 2);
	outtextxy(4, 4, "Triplex");
	settextstyle(SMALL_FONT, VERT_DIR, 5);
	outtextxy(4, 40, "Small");
	fprintf(logFile, "fonts: %d\n", graphresult());
	settextstyle(DEFAULT_FONT, HORIZ_DIR, 1);
	next("stroked fonts");
}

static void images(void)
{
	int op, i, colours = getmaxcolor();
	void far *image = farmalloc(imagesize(0, 0, 40, 30));

	for (i = 0; i < 30; i++)
		putpixel(i, i * i % 31, 1 + i % colours);
	circle(20, 15, 12);
	fprintf(logFile, "pixels %d %d, image %u\n", getpixel(0, 0), getpixel(2, 4), imagesize(0, 0, 40, 30));
	getimage(0, 0, 40, 30, image);
	if (driver == IBM8514)
		fprintf(logFile, "note: for an image of 41 x 31 the driver asks for %u x %u\n", readWidth, readHeight);
	setfillstyle(SLASH_FILL, colours);
	bar(0, 50, 260, 100);
	for (op = COPY_PUT; op <= NOT_PUT; op++)
		putimage(3 + 49 * op, 40 + op, image, op);
	next("images");
	farfree(image);
}

static void colours(void)
{
	struct palettetype far *p = getdefaultpalette();
	struct palettetype all;
	int x, y;

	getaspectratio(&x, &y);
	fprintf(logFile, "mode %s, last mode %d, %d x %d, colour %d, aspect %d:%d, palette %d\n", getmodename(mode),
		getmaxmode(), getmaxx(), getmaxy(), getmaxcolor(), x, y, getpalettesize());
	hex("default palette", (byte far *) p, 17);
	setbkcolor(BLUE);
	setpalette(1, 5);
	setrgbpalette(2, 0x30, 0x20, 0x10);
	getpalette(&all);
	setallpalette(&all);
	setcolor(getmaxcolor());
	line(0, 0, 60, 60);
	next("colours");
	setbkcolor(BLACK);
	graphresult();
}

static void pages(void)
{
	setactivepage(1);
	setvisualpage(1);
	line(0, 9, 70, 30);
	outtextxy(9, 60, "Page 1");
	save("page 1");
	setactivepage(0);
	setvisualpage(0);
	line(0, 30, 70, 9);
	next("page 0");
}

/* ---- the driver's own functions for bitmaps ---- */

static byte far *driverMemory;

/* the library's hooks for its memory: the first block is the graphics buffer, the next the driver */
void far * far _graphgetmem(unsigned size)
{
	byte far *p = farmalloc(size + 16L);

	if (size > 5000 && !driverMemory)
		driverMemory = p;
	return p;
}

#pragma argsused
void far _graphfreemem(void far *p, unsigned size)
{
	farfree(p);
}

static void row(char *title)
{
	int x;

	fprintf(logFile, "%s", title);
	for (x = 8; x < 24; x++)
		fprintf(logFile, " %d", getpixel(x, 10));
	fprintf(logFile, "\n");
}

/* BITMAPUTIL's first two functions prepare the card for many pixels, and end that */
static void manyPixels(void)
{
	static byte start[] = { 0x1E, 0x0E, 0x1F, 0xFC, 0x55, 0xFF, 0x94 };
	word segment = FP_SEG(driverMemory), i, tableAt, tableSegment;
	void (far *function)(void);
	word far *functions;
	int read;

	for (i = 0; i < 32 && _fmemcmp(MK_FP(segment, 0), start, sizeof start); i++)
		segment++;
	if (i == 32) {
		fprintf(logFile, "the driver was not found\n");
		return;
	}
	function = MK_FP(segment, 0);
	_SI = 0x32;
	(*function)();
	tableAt = _BX;
	tableSegment = _ES;
	functions = MK_FP(tableSegment, tableAt);
	setfillstyle(SOLID_FILL, 2);
	for (read = 0; read < 2; read++) {
		bar(0, 5, 40, 15);
		function = MK_FP(segment, functions[0]);
		(*function)();
		putpixel(10, 10, 5);
		if (read)
			getpixel(10, 10);
		putpixel(17, 10, 5);
		function = MK_FP(segment, functions[1]);
		(*function)();
		row(read ? "note: putpixel, getpixel, putpixel:" : "note: putpixel, putpixel:");
	}
	next("many pixels");
}

int main(int argc, char **argv)
{
	char name[20];
	int i, d, none = argc > 4;

	if (argc < 4)
		return 2;
	driver = d = atoi(argv[1]);
	mode = atoi(argv[2]);
	sprintf(name, "%s.LOG", argv[3]);
	logFile = fopen(name, "w");
	sprintf(name, "%s.PIC", argv[3]);
	picFile = fopen(name, "wb");
	for (i = 0; i < 1024; i++)
		upperFont[i] = (i * 37 + (i >> 3)) | 1;
	if (driver == IBM8514) {
		fillTable();
		setvect(ADAPTER, none ? (vector) 0L : (vector) adapterTable);
	}
	_AX = 3;
	geninterrupt(0x10);		/* closegraph goes back to the mode it finds */
	setvect(OLD_VIDEO, getvect(0x10));
	setvect(0x10, (vector) video);
	logging = 1;
	i = mode;
	initgraph(&d, &i, "");
	fprintf(logFile, "%sinitgraph: %d\n", none ? "note: " : "", i = graphresult());
	if (i == grOk) {
		setvect(0x1F, (vector) (upperFont + 1));
		if (none) {
			vector divide = getvect(0);

			setvect(0, (vector) astray);
			line(1, 2, 3, 4);
			bar(1, 2, 3, 4);
			fprintf(logFile, "note: a line and a bar: %d\n", graphresult());
			fillpoly(4, triangle);
			fprintf(logFile, "note: a polygon: %d\n", graphresult());
			setvect(0, divide);
		} else {
			lines();
			areas();
			characters();
			images();
			colours();
			pages();
			if (driver == EGA || driver == VGA)
				manyPixels();
			setgraphmode(mode);
			circle(50, 50, 30);
			save("the mode again");
		}
		closegraph();
	}
	logging = 0;
	setvect(0x10, getvect(OLD_VIDEO));
	fclose(picFile);
	fprintf(logFile, "end\n");
	fclose(logFile);
	return 0;
}
