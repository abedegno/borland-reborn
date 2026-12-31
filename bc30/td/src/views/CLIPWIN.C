/* td286 bc30: seg109 */
/* tdw bc30: seg039_16FA */
/* td bc30: ovr180 */
/* CLIPWIN.C: the Clipboard window: a list of what was copied, each clip with its kind (CLIPBRD.C) */
#include "CLIPBRD.H"
#include "MENUS.H"
#include "KEYS.H"
#include "SCREEN.H"
#include "LISTPANE.H"
#include "LOGWIN.H"
#include "TEXTS.H"
#include "HINTTEXT.H"

#define LIST(w)		(*(listPane **)(w)->data)

int far inspectSelectedClip(window *w);
int far removeSelectedClip(window *w);
int far removeAllClips(window *w);
void far freezeClip(window *w);
void far showClips(window *w, int what);
int far clipboardKey(window *w, int key);
int far markClip(window *w, int what);
void far arrangeClipboard(window *w);
void far closeClipboard(window *w);

extern menuItem MENU_FAR clipboardItems[];
menu MENU_FAR clipboardMenu = { clipboardItems, 0, 0, 0, ML_FIRST };
menuItem MENU_FAR clipboardItems[] = {
	{ inspectText, 'I', inspectSelectedClip, 0, 0, 661, 0, 0, MI_CLOSES, HT_CLIP_INSPECT },
	{ removeText, 'R', removeSelectedClip, 0, 0, 662, 0, 0, MI_CLOSES, HT_CLIP_REMOVE },
	{ deleteAllText, 'D', removeAllClips, 0, 0, 663, 0, 0, MI_CLOSES, HT_CLIP_DELETE_ALL },
	{ "Freeze", 'F', (menuCommand)freezeClip, 0, 0, 673, 0, 0, MI_CLOSES, HT_CLIP_FREEZE },
	{ 0 }
};
#define CLIPBOARD_HELP	660		/* number of a help text */
paneType clipboardPane = { showClips, clipboardKey, 0, markClip, &clipboardMenu, 0, CLIPBOARD_HELP };
place leastClipboard = { 35, 2 }, clipboardSize = { 60, 5 };
windowType clipboardWindow = { &leastClipboard, SET_OTHER, WB_SINGLE, arrangeClipboard, closeClipboard, W_CLIPBOARD, sizeof(listPane *),
	CLIPBOARD_HELP };

void far showClips(window *w, int what)
{
	selectPane(w, 1);
	showList(w, LIST(w), what);
}

static void near pascal drawClips(window *w)
{
	showClips(w, SL_ALL);
	showClips(w, SL_SELECTED);
}

int far removeSelectedClip(window *w)
{
	removeClip(LIST(w)->line);
	drawClips(w);
	return 1;
}

int far inspectSelectedClip(window *w)
{
	inspectClip(LIST(w)->line);
	return 1;
}

int far clipboardKey(window *w, int key)
{
	int used = 1;

	if (isDeleteKey(key))
		removeSelectedClip(w);
	else if (key == K_ENTER)
		inspectSelectedClip(w);
	else
		used = listKey(w, LIST(w), key);
	return used;
}

int far markClip(window *w, int what)
{
	return markCurrentItem(w, LIST(w), what, 0);
}

void far arrangeClipboard(window *w)
{
	addPane(w, 0, 0, &clipboardPane);
}

void far closeClipboard(window *w)
{
	listPane **l;

	if (w && (l = w->data) != 0)
		dispose(*l);
}

/* the window that is there comes to the front, or a new one opens */
int far pascal openClipboard(place *size)
{
	rectangle frame;
	place *wanted;
	window *w;

	if (!showKind(W_CLIPBOARD)) {
		wanted = size ? size : &clipboardSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &clipboardWindow)) != 0) {
			listPane **l;

			l = w->data;
			redraw = 1;
			if ((*l = buildListPane((lineFormatter)describeClip, clipboardList(), LP_LIST)) == 0)
				return noRoomForWindow(w);
			setCurrentTitle(w, clipboardText);
			changePane(w, 1);
			addWindow(w);
		} else
			return 0;
	}
	return 1;
}

int far removeAllClips(window *w)
{
	emptyClipboard();
	drawClips(w);
	return 1;
}

/* from now on the clip says what it says now; the next time it follows its place again */
void far freezeClip(window *w)
{
	clip *c;

	c = listItem(clipboardList(), LIST(w)->line);
	if (c) {
		if (c->frozen) {
			dispose(c->frozen);
			c->frozen = 0;
		} else {
			clipText(scratch, c);
			c->frozen = copyText(scratch);
		}
		drawClips(w);
	}
}

void far logClip(window *w)
{
	clip *c;

	c = listItem(clipboardList(), LIST(w)->line);
	describeClip(scratch, c);
	recordLine(scratch);
}
