/* target: seg016 */
/* opts: -mm -p -Y -O -Z -d -y */
/* BORDERS.C: the characters of the kinds of borders. A kind is the place in this table; the numbers of the menus' frames are in MENUS.C, those of
   the windows in WINDOW.C. A file without code: its segment is one of seg015 to seg018, and which cannot be seen */
#include "SCREEN.H"

struct borderKind borderKinds[8] = {
	{ 0, 0, 0, 0, 0, 0, 0, 0 },					/* none */
	{ '\xda', '\xbf', '\xc0', '\xd9', '\xc4', '\xb3', '\xc3', '\xb4' },	/* single lines */
	{ '\xc2', '\xc2', '\xc0', '\xd9', '\xc4', '\xb3', '\xc3', '\xb4' },	/* a menu that hangs from another border */
	{ '\xc3', '\xc2', '\xc0', '\xd9', '\xc4', '\xb3', '\xc3', '\xb4' },	/* the same at the left end of it */
	{ '\xc2', '\xb4', '\xc0', '\xd9', '\xc4', '\xb3', '\xc3', '\xb4' },	/* and at the right end */
	{ '\xc9', '\xbb', '\xc8', '\xbc', '\xcd', '\xba', '\xcc', '\xb9' },	/* double lines */
	{ '\xc7', '\xb6', '\xc0', '\xd9', '\xc4', '\xb3', '\xc7', '\xb6' },	/* single lines that hang from a double border */
	{ ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ' }
};
