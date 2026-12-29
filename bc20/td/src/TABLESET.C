/* target: ovr189 */
/* opts: -mm -O -d -Y -Z */
/* TABLESET.C: puts the current symbol table away, so that that of another module can take its place, and takes it again.
   No code calls these functions */
#include <dos.h>
#include "SYMLOAD.H"
#include "LOADPROG.H"

static savedTable *current = 0;

void far putTableAway(register savedTable **to, char *program)
{
	register savedTable *t;

	current = t = *to = newZeroed(sizeof(savedTable));
	t->tables = *symbolTable;
	t->info = headerOfSymbols;
	*(savedMore *)t->more = *(savedMore *)&debugExtra;
	t->program = copyText(program);
}

void far useSavedTable(register savedTable *t)
{
	*symbolTable = t->tables;
	headerOfSymbols = t->info;
	*(savedMore *)&debugExtra = *(savedMore *)t->more;
	current = t;
	fetchSelectors(t->program);
}

void far forgetSavedTable(register savedTable *t)
{
	dispose(t->program);
	dispose(t);
}
