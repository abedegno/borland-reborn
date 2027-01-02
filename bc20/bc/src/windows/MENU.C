/* target: ovr166 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 36 at 0000 */
/* MENU.C: the menus: opening and closing them, moving the bar with the keys or the mouse, and calling the commands. MENUDRAW.C draws them, MENUS.C
   has the records.  Those are in an overlay, so that a pointer to one is no address before farAddress() has loaded it; see THE() and ITEMS() */
#include "RTL.H"
#include "HANDLES.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "SCREEN.H"
#include "ENABLE.H"
#include "HELPNUMS.H"
#include "MENUS.H"
#include "MAINLOOP.H"
#include "VERSION.H"

#define LAST_COLUMN	80
#define LEAVE		((int)PRESSED_OUTSIDE)	/* leave all menus; the click goes on to the windows */

/* match: a value goes through a variable of its own on its way into a menu */
#define SET(m, member, value)	{ unsigned char new = value; THE(m)->member = new; }

/* what chooseItem() gives besides the number of an item */
#define TO_LEFT		-4		/* to the next menu of the bar */
#define KEY_GIVEN	-3		/* leave all; leavingKey says why */
#define TO_RIGHT	-2
#define GO_BACK		-1		/* close this menu */

static int menuDepth = -1;		/* number of the last one in menuStack */
#ifdef BC30
struct menuLook menuLine = { 0, 1, 1 };	/* 2.0 has it in OPTVALUE.C */
#endif
#ifdef TC101
int shortMenus = 1;
#elif !defined(BC30)
int shortMenus = 0;
#endif
static int leavingKey = 0;
static int pageNow = -1;		/* the page of the last menu */

int menuBarStarts[20];
int itemNow;
struct menuLook *lookOfMenus;
int openMenus;
menu far *menuNow;
static menu far *menuStack[10];		/* a 0 begins a chain */

/* moves a menu to the left and up when it does not fit on the screen */
static void near fitOnScreen(menu far *m)
{
	menu far *p = THE(m);

	if (p->right >= LAST_COLUMN) {
		p->left -= p->right - (LAST_COLUMN - 1);
		p->right -= p->right - (LAST_COLUMN - 1);
	}
	if (p->bottom >= pagesLibrary->rows) {
		p->top -= p->bottom - pagesLibrary->rows + 1;
		p->bottom -= p->bottom - pagesLibrary->rows + 1;
	}
}

/* computes right, bottom and secondColumn from the texts */
static void near measureMenu(menu far *m)
{
#ifdef TC101
	int i, j, count, widest, second, widestSecond, width, rows;
	register int length, kind;
#else
	int i, count, widest, second, widestSecond, width, kind, rows;
	register int j, length;
#endif
	menuItem far *p;
	void far *argument;
	char far * far *texts;

	rows = widestSecond = widest = 0;
	for (i = 0; THE(m)->count > i; i++) {
		p = &ITEMS(m)[i];
		argument = p->argument;
		kind = p->kind;
		if (kind & MK_SHORT_ONLY && !shortMenus) continue;
		if (kind & MK_FULL_ONLY && shortMenus) continue;
		rows++;
		kind = kind & MK_KIND;
		length = STRING_LENGTH(farAddress(p->text));
		if (length > widest) widest = length;
		second = 0;
		if (kind == MK_CHOICE) {
			count = ((shownChoice far *)farAddress(argument))->count;
			texts = ((shownChoice far *)farAddress(argument))->texts;
			for (j = 0; j < count; j++) {
				if ((length = STRING_LENGTH(farAddress(((char far * far *)farAddress(texts))[j]))) > second) second = length;
			}
		} else if (kind == MK_MENU) {
			count = THE(argument)->count;
			p = THE(argument)->items;
			for (j = 0; j < count; j++) {
				if ((length = STRING_LENGTH(farAddress(((menuItem far *)farAddress(p))[j].text))) > second) second = length;
			}
		} else if (kind == MK_TEXT || kind == MK_SHOWS || kind == MK_PATH) second = ((shownText far *)farAddress(argument))->width;
		if (second > widestSecond) widestSecond = second;
	}
	SET(m, bottom, THE(m)->top + rows + 1);
	width = widest + widestSecond + (widestSecond > 0 ? 2 : 0) + 2;
	if (farAddress(THE(m)->title) != 0) {
		length = STRING_LENGTH(farAddress(THE(m)->title)) + 2;
		if (length > width) width = length;
	}
	SET(m, right, THE(m)->left + width + 1);
	THE(m)->secondColumn = widest + 3;
	fitOnScreen(m);
}

static void near placeMenu(void)
{
	int length;
	menuItem far *p;
	register int i;

	if (THE(menuNow)->kind == ME_BAR) {
		THE(menuNow)->left = 1;
		THE(menuNow)->top = 1;
		THE(menuNow)->right = LAST_COLUMN;
		THE(menuNow)->bottom = 1;
		menuBarStarts[0] = 1;
		for (i = 0; THE(menuNow)->count > i; i++) {
			p = &ITEMS(menuNow)[i];
			length = STRING_LENGTH(farAddress(p->text));
			menuBarStarts[i + 1] = menuBarStarts[i] + length;
		}
		menuBarStarts[i] = LAST_COLUMN;
	} else measureMenu(menuNow);
}

/* the item in a row that is counted from 0 on */
static int near itemInRow(int row)
{
	int kind;
	register int i = 0;

	do {
		kind = ITEMS(menuNow)[i].kind;
		i++;
	} while (HIDDEN(kind) || row--);
	return i - 1;
}

int itemRow(int item)
{
	int kind;
	register int i, rows;

	rows = 0;
	for (i = 0; i <= item; i++) {
		kind = ITEMS(menuNow)[i].kind;
		if (HIDDEN(kind)) continue;
		rows++;
	}
	return rows - 1;
}

/* the number of the help for an item, and its hint; 0 is none */
static int near helpOfItem(menu far *m, int item, char far **hint)
{
	int help;

	if (item == -1 || (help = ITEMS(m)[item].help) == 0) {
		help = 0;
		*hint = 0;
	} else *hint = ITEMS(m)[item].hint;
	return help;
}

void setHelpAndHint(void)
{
	char far *hint;
	menu far *above;

	if ((helpNumber = helpOfItem(menuNow, itemNow, &hint)) == 0) {
		if (openMenus > 0) {
			above = menuStack[menuDepth - 1];
			helpNumber = helpOfItem(above, THE(above)->current, &hint);
		}
		if (helpNumber == 0) {
			helpNumber = HC_NO_TOPIC;
			hint = 0;
		}
	}
	setHint(hint);
}

/* makes ITEM the current one, without drawing it, and returns it */
static int near setItem(int item, int withHint)
{
	THE(menuNow)->current = itemNow = item;
	if (THE(menuNow)->kind == ME_BAR) {
		lookOfMenus->column = menuBarStarts[itemNow];
		lookOfMenus->row = 1;
	} else {
		lookOfMenus->column = THE(menuNow)->left;
		lookOfMenus->row = THE(menuNow)->top + itemRow(itemNow) + 1;
	}
	if (withHint) setHelpAndHint();
	return item;
}

static int near takeItem(int item)
{
	return setItem(item, 1);
}

/* the next item in a direction that is no line and not hidden. With a STEP of 0: ITEM itself, or -1 */
static int near nextItem(int item, int step)
{
	int kind, last;

	last = THE(menuNow)->count - 1;
	for (;;) {
		item += step;
		if (item == -1) item = last;
		else if (item > last) item = 0;
		kind = ITEMS(menuNow)[item].kind;
		if (kind & MK_SHORT_ONLY && !shortMenus) {
			if (step) continue;
			item = -1;
		}
		if (kind & MK_FULL_ONLY && shortMenus) {
			if (step) continue;
			item = -1;
		}
		if ((kind & MK_KIND) == MK_LINE) {
			if (step) continue;
			item = -1;
		}
		return item;
	}
}

static void near markItem(int item, int withHint)
{
	if (item >= 0) {
		setItem(item, withHint);
		if ((ITEMS(menuNow)[item].kind & MK_KIND) != MK_LINE) drawMenuItem(item);
	}
}

static void near mark(int item)
{
	markItem(item, 1);
}

/* draws the marked item without the bar */
static void near unmark(void)
{
	register int item;

	if ((item = itemNow) >= 0) {
		itemNow = -1;
		drawMenuItem(item);
		itemNow = item;
	}
}

/* moves the bar from item FROM by STEP, and returns the item where it is then */
static int near moveBar(int from, int step)
{
	int item;

	unmark();
	mark(item = nextItem(from, step));
	return item;
}

static void near showMenuNow(void)
{
	openMenuWindow();
	drawFrameOfMenu();
	showPage(1);
	pageNow = THE(menuNow)->page;
}

static void near popMenu(void)
{
	--openMenus;
	--menuDepth;
	menuNow = menuStack[menuDepth];
	if (menuNow) takeItem(THE(menuNow)->current);
}

static void near closeMenuNow(void)
{
	if (THE(menuNow)->page != -1) {
		usePage(THE(menuNow)->page);
		closePage();
		THE(menuNow)->page = -1;
	}
	popMenu();
	if (menuNow && THE(menuNow)->page != -1) usePage(pageNow = THE(menuNow)->page);
	else pageNow = -1;
}

static void near openMenuNow(REGISTER_20 int withHint)
{
	fillTransfers(menuNow);
	placeMenu();
	setItem(nextItem(THE(menuNow)->current == -1 ? -1 : THE(menuNow)->current - 1, 1), withHint);
	if (THE(menuNow)->page == -1) showMenuNow();
	else usePage(THE(menuNow)->page);
}

static void near openWithHint(void)
{
	openMenuNow(1);
}

void pushMenu(menu far *m)
{
	menuStack[++menuDepth] = m;
	if (m == 0) openMenus = 0;
	else ++openMenus;
	menuNow = m;
}

/* finds the left upper corner of a menu that opens from another one */
static void near placeSubmenu(void)
{
	menu far *above = menuStack[menuDepth - 1];
	menu far *m = menuNow;

	switch (THE(m)->kind) {
	case ME_FROM_BAR:
		SET(m, left, menuBarStarts[THE(above)->current] + 1);
		THE(m)->top = 2;
		break;
	case ME_FROM_MENU:
		SET(m, left, THE(above)->left + 2);
		menuNow = above;
		SET(m, top, THE(above)->top + itemRow(THE(above)->current) + 2);
		menuNow = m;
		break;
	case ME_CHOICE:
		takeItem(*(unsigned char far *)farAddress(THE(m)->chosen));
		SET(m, left, THE(above)->left + THE(above)->secondColumn + 1);
		menuNow = above;
		SET(m, top, THE(above)->top + itemRow(THE(above)->current) + 2);
		menuNow = m;
		break;
	}
}

void closeMenu(int count)
{
	register int i;

	while (menuDepth && count--) {
		if (menuStack[menuDepth] == 0) {
			popMenu();
			openMenus = 0;
			for (i = menuDepth; i; --i) {
				if (menuStack[i] == 0) break;
				++openMenus;
			}
		} else closeMenuNow();
	}
}

/* closes the last menu and gives 1 when nothing but the bar is left */
static int near goBack(void)
{
	if (menuNow == 0) return 1;
	if (THE(menuNow)->kind == ME_BAR) {
		unmark();
		return 1;
	}
	if (menuDepth) {
		closeMenuNow();
		if (THE(menuNow)->kind == ME_BAR) {
			unmark();
			return 1;
		}
	}
	return 0;
}

/* brings the menus of the stack on the screen, those that were not there and those that something covers */
static void near drawStack(int withHint)
{
	int changed;
	register int i, page;

#ifdef BC30
	takeMouseAway();
#endif
	changed = pageOfCursor() != pageNow;
	for (i = 0; i <= menuDepth; i++) {
		if ((menuNow = menuStack[i]) == 0) continue;
		page = THE(menuNow)->page;
		if (menuNow == 0) continue;
		if (page == -1) {
			placeSubmenu();
			openMenuNow(withHint);
			itemNow = -1;
			drawMenuItems(1);
			changed = 1;
		} else if (changed) {
			usePage(page);
			raisePage(1);
			itemNow = -1;
			drawMenuItems(1);
		} else usePage(page);
		itemNow = THE(menuNow)->current;
		if (withHint || i != menuDepth) mark(itemNow);
		else unmark();
	}
	if (menuNow) usePage(pageNow = THE(menuNow)->page);
#ifdef BC30
	bringMouseBack();
#endif
}

/* runs the command of the marked item. Gives its key, or -1 to stay in the menu */
static int near runItem(void)
{
	register int key;

	key = (*ITEMS(menuNow)[itemNow].run)();
	if (key == -1) {
		drawStack(0);
		markItem(THE(menuNow)->current, !allMoves);
	} else if (key == LEAVE) {
		key = -1;
		allMoves = 1;
		drawStack(0);
	} else closeMenus(-1);
	return key;
}

/* the item that this letter chooses, or -1 */
static int near itemOfLetter(int letter)
{
	menuItem far *p;
	int kind, help, bit;
	register int i;

	if (letter) {
		if (THE(menuNow)->kind == ME_BAR && letter == ' ') letter = 0xF0;	/* the menu of the system: its text is this character */
		for (i = 0; THE(menuNow)->count > i; i++) {
			p = &ITEMS(menuNow)[i];
			help = p->help;
			kind = p->kind;
			bit = p->bit;
			if (HIDDEN(kind)) continue;
			if (disabledCommands & 1L << bit) continue;
			if ((kind & MK_KIND) == MK_LINE) continue;
			if (RTL_TOUPPER(letter) == RTL_TOUPPER(p->letter)) {
				helpNumber = help;
				return i;
			}
		}
	}
	return -1;
}

#define INSIDE		1
#define ON_FRAME	2
/* where a place on the screen is: INSIDE, ON_FRAME, or 0 */
static int near whereInMenu(menu far *m, int row, int column)
{
#ifdef BC30
	if (!m) return 0;
#endif
	if (THE(m)->top == row && THE(m)->kind == ME_BAR) return INSIDE;
	if (THE(m)->left < column && THE(m)->right > column && THE(m)->top < row && THE(m)->bottom > row) return INSIDE;
	if (THE(m)->left <= column && THE(m)->right >= column && THE(m)->top <= row && THE(m)->bottom >= row) return ON_FRAME;
	return 0;
}

/* it looks at the kind and the command of the marked item, whatever ITEM is */
int canChoose(int item)
{
	if (item >= 0 && THE(menuNow)->count > item && (ITEMS(menuNow)[itemNow].kind & MK_KIND) != MK_LINE) {
		if ((disabledCommands & 1L << ITEMS(menuNow)[itemNow].bit) == 0) return item;
		return -1;
	}
	return -2;
}

int menuItemAtMouse(int row, int column)
{
	register int i;
	register int *end;

	if (THE(menuNow)->kind == ME_BAR || row == 1) {
		for (i = 0, end = menuBarStarts + 1; *end && i < 20; i++) {
			if (*end++ >= column) {
				if ((ITEMS(&mainMenu)[i].kind & MK_KIND) == MK_LINE) i = -1;
				break;
			}
		}
	} else i = itemInRow(row - THE(menuNow)->top - 1);
	return i;
}

/* follows the mouse while its button is down. Gives -1 when all menus are left, else the button is up */
static int near dragBar(void)
{
	int row, column;
	unsigned at, lastAt;
	int where, key, outside;
	register int item, left;

	lastAt = 0;
	left = 0;
	outside = 1;			/* since the button went down */
	watchMoves(1);
	for (;;) {
		if ((key = PEEK_KEY()) != 0) {
			if ((key = keyOf(key)) == MOUSE_UP || key == MOUSE_TWICE) break;
			READ_KEY();
			if (key != MOUSE_MOVED) continue;
		}
		at = lastKey->at;
		if (at == lastAt) continue;
		row = ROW_OF(lastAt = at);
		column = COLUMN_OF(at);
		if ((where = whereInMenu(menuNow, row, column)) != 0) {
			outside = 0;
			if (where == INSIDE) item = menuItemAtMouse(row, column);
			else item = -1;
		} else if (whereInMenu(menuStack[menuDepth - 1], row, column)) {
			unmark();
			outside = 0;
			if (THE(menuStack[menuDepth - 1])->kind == ME_BAR) {
				if ((item = menuItemAtMouse(row, column)) == -1) continue;
				if (THE(menuStack[menuDepth - 1])->current == item) continue;
				if (THE(menuNow)->kind == ME_FROM_BAR) closeMenuNow();
				moveBar(item, 0);
				runItem();
				unmark();
				continue;
			}
			lastAt = -1;
			left = goBack();
			if (left) {
				left = -1;
				break;
			}
			/* item keeps its last value here */
		} else if (outside) {
			left = -1;
			break;
		} else item = -1;
		if (item == itemNow) continue;
		unmark();
		if (THE(menuNow)->count <= (itemNow = item)) itemNow = -1;
		if ((THE(menuNow)->current = itemNow) >= 0) mark(itemNow);	/* always so: current is unsigned. mark() sorts -1 out */
		setHelpAndHint();
	}
	watchMoves(0);
	return left;
}

/* lets the user move the bar. Gives the item that he chose, or one of the numbers at the top */
static int near chooseItem(void)
{
	int kind, key, where, typed;
	register int done, result;

	done = 0;
	while (!done) {
		if (allMoves) key = LEAVE;
		else {
			typed = nextInput();
			key = itemOfLetter(typed & 0xFF);
			if (key != -1) {
				unmark();
				mark(key);
				return key;
			}
			key = keyOf(typed);
			if (key < -1) {
				leavingKey = key;
				return KEY_GIVEN;
			}
		}
		allMoves = 0;
		kind = THE(menuNow)->kind;
		switch (key) {
		case LEAVE:
			if (dragBar() == -1) {
				result = GO_BACK;
				done = 1;
			}
			break;
		case MOUSE_DOWN:
			if (ROW_OF(lastKey->at) == 1) {
				leavingKey = LEAVE;
				result = KEY_GIVEN;
				done = 1;
				break;
			}
			if ((where = whereInMenu(menuNow, ROW_OF(lastKey->at), COLUMN_OF(lastKey->at))) != 0) {
				unmark();
				if (where == INSIDE) {
					itemNow = itemInRow(ROW_OF(lastKey->at) - THE(menuNow)->top - 1);
					mark(THE(menuNow)->current = itemNow);
				} else itemNow = -1;
				setHelpAndHint();
				if (dragBar() == -1) {
					result = GO_BACK;
					done = 1;
				}
			} else {
				allMoves = 1;
				result = GO_BACK;
				done = 1;
			}
			break;
		case LEFT_END:
			moveBar(THE(menuNow)->count, 1);
			break;
		case RIGHT_END:
			moveBar(0, -1);
			break;
		case COLUMN_LEFT:
			if (kind == ME_FROM_BAR) {
				result = TO_LEFT;
				done = 1;
			} else if (kind == ME_BAR) moveBar(itemNow, -1);
			break;
		case COLUMN_RIGHT:
			if (kind == ME_FROM_BAR) {
				result = TO_RIGHT;
				done = 1;
			} else if (kind == ME_BAR) moveBar(itemNow, 1);
			break;
		case LINE_UP:
			if (kind != ME_BAR) moveBar(itemNow, -1);
			break;
		case LINE_DOWN:
			if (kind == ME_BAR) {
				if (ITEMS(menuNow)[itemNow].argument) {
					result = itemNow;
					done = 1;
				}
			} else moveBar(itemNow, 1);
			break;
		case ENTER:
			if (canChoose(itemNow) >= 0) {
				result = itemNow;
				done = 1;
			}
			break;
		case MOUSE_UP:
			if (whereInMenu(menuNow, ROW_OF(lastKey->at), COLUMN_OF(lastKey->at))) {
				dropMouse = 1;
				if ((done = canChoose(itemNow)) >= 0) {
					result = itemNow;
					done = 1;
					break;
				}
				if (done < 0) allMoves = 0;
			} else if (ROW_OF(lastKey->at) == 1) {
				mark(takeItem(nextItem(-1, 1)));
				allMoves = 0;
				break;
			} else allMoves = 1;
		case ESCAPE:
			result = GO_BACK;
			done = 1;
		}
	}
	return result;
}

int doMenu(void)
{
	int item;
#ifdef TC101
	register int done, key;
#else
	register int key, done;
#endif

	key = -1;
	if (menuDepth >= 0) {
		drawStack(!allMoves);
		if (menuNow) {
			done = 0;
			while (!done) {
				switch (item = chooseItem()) {
				case GO_BACK:
					if ((done = goBack()) != 0 && allMoves) {
						watchMoves(0);
						key = LEAVE;
					}
					break;
				case TO_LEFT:
				case TO_RIGHT:
#ifdef BC30
					takeMouseAway();
#endif
					closeMenuNow();
					pushMenu(ITEMS(menuNow)[moveBar(itemNow, item + 3)].argument);	/* a step of -1 for TO_LEFT, 1 for TO_RIGHT */
					placeSubmenu();
					openWithHint();
					drawMenuItems(1);
#ifdef BC30
					bringMouseBack();
#endif
					break;
				case KEY_GIVEN:
					done = 1;
					closeMenus(-1);
					key = leavingKey;
					break;
				default:
					done = (key = runItem()) != -1;
				}
			}
			allMoves = 0;
			unmark();
		}
	}
	return key;
}

static void near unmarkBar(void)
{
	if (menuNow && THE(menuNow)->page != -1) {
		usePage(THE(menuNow)->page);
		unmark();
	}
}

void closeMenus(int keep)
{
	register int count = openMenus;

	if (keep < 0) {
		if (count == 0) return;
		count--;
	} else if (keep <= count) count -= keep;
	closeMenu(count);
	if (keep == -1) unmarkBar();
}

void useLineOfMenu(struct menuLook *look)
{
	lookOfMenus = look;
}

void drawOpenMenus(void)
{
	menu far *m = menuNow;
	int item = itemNow;

	drawStack(0);
	menuNow = m;
	itemNow = item;
}

void far *currentArgument(void)
{
	int item = THE(menuNow)->current;

	return ITEMS(menuNow)[item].argument;
}
