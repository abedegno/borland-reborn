/* target: ovr167 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 37 at 0000 */
/* MENUDRAW.C: draws the menu menuNow (MENU.C): its window with frame and title, the items of the bar, and those of a menu that opens */
#include "RTL.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "SCREEN.H"
#include "ENABLE.H"
#include "MENUS.H"
#include "SHORTNAM.H"
#include "COMPILER.H"
#include "VIDEO.H"

struct cell { char character, colour; };

#define COLOURS_OF(p)	((unsigned char far *)farAddress(p))

/* the border of menuNow, by its kind */
int whichFrame(void)
{
	switch (THE(menuNow)->kind) {
	case ME_BAR: return lookOfMenus->barFrame;
	case ME_FROM_BAR: return lookOfMenus->menuFrame;
	case ME_FROM_MENU:
	case ME_CHOICE: return lookOfMenus->submenuFrame;
	}
	return 0;
}

/* opens the page of menuNow, with a shadow unless it is the bar (1.01 has no shadows). The items are not drawn yet */
void openMenuWindow(void)
{
	unsigned char far *colours = THE(menuNow)->colours;
	int page;

	page = openPage(THE(menuNow)->left, THE(menuNow)->top, THE(menuNow)->right, THE(menuNow)->bottom, whichFrame(),
		COLOURS_OF(colours)[IC_FRAME], COLOURS_OF(colours)[IC_TEXT], 0, 1, 1);
	THE(menuNow)->page = page;
#ifndef TC101
	if (THE(menuNow)->kind != ME_BAR) castAShadow(8);
#endif
}

/* one line of a menu that opens. *ROWS is the row, and is counted up for the next one; with ROWS 0 itemRow() finds the row */
static void drawItemLine(int number, int *rows)
{
	char far *beside;
	menuItem far *item;
	void far *argument;
	char fill, colour, letterColour, letter;
	char far *text;
	int chosen, width, frame, inset, right, row, flags, possible;
	void far *p;
	struct cell cells[SCREEN_COLUMNS];
	char name[SCREEN_COLUMNS];
	register int kind, column;

	{
		menu far *m = THE(menuNow);

		width = m->right - m->left;
	}
	item = &ITEMS(menuNow)[number];
	{
		menuItem far *it = farAddress(item);

		flags = it->kind;
		kind = flags & MK_KIND;
		if (flags & MK_SHORT_ONLY && !shortMenus) return;
		if (flags & MK_FULL_ONLY && shortMenus) return;
		text = it->text;
		argument = it->argument;
		letter = it->letter;
		possible = (disabledCommands & 1L << it->bit) == 0;
	}
	{
		unsigned char far *colours = COLOURS_OF(THE(menuNow)->colours);

		if (number == itemNow) {
			if (possible) {
				letterColour = colours[IC_BAR_LETTER];
				colour = colours[IC_BAR];
			} else letterColour = colour = colours[IC_BAR_DISABLED];
		} else if (kind == MK_LINE) colour = colours[IC_FRAME];
		else if (!possible && kind != MK_FILLED) letterColour = colour = colours[IC_DISABLED];
		else {
			colour = colours[IC_TEXT];
			letterColour = colours[IC_LETTER];
		}
	}
	if (kind == MK_FILLED) fill = *(char far *)farAddress(text);
	else if (kind == MK_LINE) {
		fill = borderKinds[frame = whichFrame() & ~WIDE_BORDER].across;
	} else fill = ' ';
	inset = kind != MK_LINE;		/* a line reaches into the frame at both sides */
	right = width - inset;
	row = (rows ? (*rows)++ : itemRow(number)) + 1;
	fillWords(cells, (colour << 8) + (unsigned char)fill, right - inset + 1);
	if (kind == MK_LINE) {
		cells[0].character = borderKinds[frame].leftTee;
		cells[right].character = borderKinds[frame].rightTee;
	} else {
		char far *start, far *from;
		struct cell *to;

		from = farAddress(text);
		to = cells + 1;
		start = from;
		while (((to++)->character = *from++) != 0) ;
		if ((from = RTL_STRCHR(start, letter)) != 0) cells[from - start + 1].colour = letterColour;
	}
	text = 0;
	switch (kind) {
	case MK_CHOICE:
		chosen = *(unsigned char far *)farAddress(((shownChoice far *)farAddress(argument))->chosen);
		beside = farAddress(((shownChoice far *)farAddress(argument))->texts);
		beside = ((char far * far *)beside)[chosen];
		text = beside;
		break;
	case MK_MENU:
		chosen = *(unsigned char far *)farAddress(THE(argument)->chosen);
		text = ITEMS(argument)[chosen].text;
		break;
	case MK_TEXT:
		text = ((shownText far *)farAddress(argument))->text;
		break;
	case MK_SHOWS:
		text = ((shownText far *)farAddress(argument))->text;
		STRING_COPY(name, farAddress(text));
		splitName(name);
		pathDirectory[0] = 0;
		joinName(name);
		text = name;
		break;
	case MK_PATH: {
		int room = ((shownText far *)farAddress(argument))->width;

		text = ((shownText far *)farAddress(argument))->text;
		STRING_COPY(name, farAddress(text));
		shortPath(name, name, room);
		text = name;
		break;
	}
	}
	if (text) {
		int last = width - 3;

		column = THE(menuNow)->secondColumn;
		for (text = farAddress(text); *text && column <= last; ) cells[column++].character = *text++;
	}
	writeCells(inset, row, right, row, cells, 0);
}

/* one item of the bar at the top of the screen */
static void drawBarItem(int number)
{
	menuItem far *item;
	unsigned char far *colours;
	char outside, colour, letterColour, letter;
	char far *text;
	int marked, left, right, first, last, width;
	struct cell cells[SCREEN_COLUMNS];
	register int i;

	item = &ITEMS(menuNow)[number];
	letter = item->letter;
	text = item->text;
	colours = COLOURS_OF(THE(menuNow)->colours);
	if (number == itemNow) {
		letterColour = colours[IC_BAR_LETTER];
		colour = colours[IC_BAR];
		outside = colours[IC_TEXT];
	} else {
		colour = outside = colours[IC_TEXT];
		letterColour = colours[IC_LETTER];
	}
	if (number) {
		first = 0;
		left = menuBarStarts[number] + 1;
	} else {
		first = menuBarStarts[number];
		left = 1;
	}
	last = first + STRING_LENGTH(farAddress(text)) - 1;
	right = menuBarStarts[number + 1];
	width = right - left + 1;
	for (i = 0; i < width; i++) {
		cells[i].character = ' ';
		cells[i].colour = i < first || i > last ? outside : colour;
	}
	i = first;
	marked = 0;
	for (text = farAddress(text); *text; text++, i++) {
		cells[i].character = *text;
		if (!marked && *text == letter) {
			marked = 1;
			cells[i].colour = letterColour;
		}
	}
	writeCells(left, 1, right, 1, cells, 0);
}

/* an item of any menu; ROWS as for drawItemLine() */
void drawItemAt(int item, int *rows)
{
	if (THE(menuNow)->kind == ME_BAR) drawBarItem(item);
	else drawItemLine(item, rows);
}

/* one item alone, where it belongs */
void drawMenuItem(int item)
{
	drawItemAt(item, 0);
}

/* the border and the title of menuNow */
void drawFrameOfMenu(void)
{
	unsigned char far *colours = THE(menuNow)->colours;

	setBorder(whichFrame(), COLOURS_OF(colours)[IC_FRAME]);
	if (THE(menuNow)->title) setTitle(THE(menuNow)->title, COLOURS_OF(colours)[IC_BAR_DISABLED]);
}

/* all items of menuNow; ALL: the frame, too */
void drawMenuItems(int all)
{
	int rows = 0;
	register int i;

#ifdef BC30
	takeMouseAway();
#endif
	if (all) {
		setColour(COLOURS_OF(THE(menuNow)->colours)[IC_TEXT], 0);
		drawFrameOfMenu();
	}
	for (i = 0; THE(menuNow)->count > i; i++) drawItemAt(i, &rows);
#ifdef BC30
	bringMouseBack();
#endif
}
