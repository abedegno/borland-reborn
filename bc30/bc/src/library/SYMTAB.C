/* in 3.0: 70 at 0000 */
/* cc in 3.0: BC20 */
/* opts in 3.0: -mm -2 -p -Y- -O -Z -d -y */
/* SYMTAB.C: the librarian's table of the public symbols. TLIB has it in three files: HASH.C, SYMTAB.C and WALK.C (bc20/tlib/src) */
#include "LIBRARY.H"

struct table far *curtab;		/* the table that the last lookup() or walk() used */

void resetTable(void)
{
	curtab = NULL;
}

/* The hash of a name; & 0xDF makes small letters and capitals equal, so that both kinds of table can use it */
unsigned hash(farText s)
{
	register unsigned h;
	register int c;

	h = 0;
	while ((c = *s++) != 0)
		h = ((h << 5) + (h >> 11)) ^ (c & 0xDF);
	return h;
}

/* a new, empty table, in which letters are the same as capitals unless CASESENS. NULL when there is no memory */
struct table far *newtable(char casesens)
{
	struct table far *t;

	if ((t = getMemory(sizeof(struct table), ZEROED)) == NULL)
		return NULL;
	t->cmp = (int (far cdecl *)(farText, farText))(casesens ? STRING_COMPARE : STRING_COMPARE_NOCASE);
	return t;
}

/* Looks for NAME, whose hash is H, in T. When it is there, *RESULT is its entry's data, and the result is 0. When it is not, the result is 1, and
   with CREATE an entry is added at the end of its chain; *RESULT is its data then */
byte lookup(int create, struct table far *t, farText name, unsigned h, farText far *result)
{
	unsigned char lo, hi;
	struct entry far *e;
	struct entry far *prev;

	prev = NULL;
	curtab = t;
	hi = h >> 8;
	for (e = curtab->bucket[lo = h]; e != NULL && (e->hi != hi || (*curtab->cmp)(name, e->name) != 0); e = (prev = e)->next)
		;
	if (e != NULL) {
		*result = e->data;
		return 0;
	}
	if (!create)
		return 1;
	if ((curtab->last = e = getMemory(STRING_LENGTH(name) + 13, ZEROED)) == NULL)
		libraryMessage(DOS_ERROR, LM_NO_MEMORY);
	e->hi = hi;
	e->lo = lo;
	*result = e->data;
	STRING_COPY(e->name, name);
	if (prev != NULL)
		prev->next = e;
	else
		curtab->bucket[lo] = e;
	curtab->count++;
	return 1;
}

/* how many names are in T */
int tcount(struct table far *t)
{
	return t->count;
}

/* The data of the entry behind the one with DATA, or of the first entry when DATA is NULL; NULL after the last */
farText walk(struct table far *t, farText data)
{
	unsigned i;
	struct entry far *e;

	curtab = t;
	if (data != NULL) {
		e = (struct entry far *)(data - 6);
		i = e->lo;
		e = e->next;
	} else {
		i = -1;
		e = NULL;
	}
	if (e == NULL)
		while (++i < 256 && (e = curtab->bucket[i]) == NULL)
			;
	if (e != NULL)
		return e->data;
	return NULL;
}
