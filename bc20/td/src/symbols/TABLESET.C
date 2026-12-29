/* target: ovr189 */
/* tdw: seg036_18F0 */
/* opts: -mm -O -d -Y -Z */
/* TABLESET.C: puts the current symbol table away, so that that of another module can take its place, and takes it again.
   No code calls these functions */
#include <dos.h>
#include "SYMLOAD.H"
#include "LOADPROG.H"

static savedTable *current = 0;

void far putTableAway(savedTable **to, char *program)
{
	savedTable *t;

	current = t = *to = newZeroed(sizeof(savedTable));
	t->tables = *symbolTable;
	t->info = headerOfSymbols;
	*(savedMore *)t->more = *(savedMore *)&debugExtra;
#ifdef TDW
	memcpy(t->blocks, tableBlocks, sizeof(tableBlocks));
#endif
	t->program = copyText(program);
}

void far useSavedTable(savedTable *t)
{
	*symbolTable = t->tables;
	headerOfSymbols = t->info;
	*(savedMore *)&debugExtra = *(savedMore *)t->more;
	current = t;
#ifdef TDW
	memcpy(tableBlocks, t->blocks, sizeof(tableBlocks));
#endif
	fetchSelectors(t->program);
}

void far forgetSavedTable(savedTable *t)
{
	dispose(t->program);
	dispose(t);
}
