/* target: ovr189 */
/* opts: -mm -O -d -Y -Z */
/* TABLESET.C: puts the current symbol table away, so that that of another module can take its place, and takes it again.
   No code calls these functions */
#include <dos.h>
#include "B5.H"
#include "E1.H"
#include "A3.H"
#include "A4.H"
#include "C1.H"
#include "C3.H"

static savedTable *current = 0;

void far putTableAway(register savedTable **to, char *program)
{
	register savedTable *t;

	current = t = *to = newZeroed(sizeof(savedTable));
	t->tables = *symbolTable;
	t->info = debugInfo;
	*(savedMore *)t->more = *(savedMore *)&debugMore;
	t->program = copyText(program);
}

void far useSavedTable(register savedTable *t)
{
	*symbolTable = t->tables;
	debugInfo = t->info;
	*(savedMore *)&debugMore = *(savedMore *)t->more;
	current = t;
	fetchSelectors(t->program);
}

void far forgetSavedTable(register savedTable *t)
{
	dispose(t->program);
	dispose(t);
}
