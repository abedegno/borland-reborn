/* target: ovr189 */
/* tdw: seg036_18F0 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr199 */
/* TABLESET.C: puts the current symbol table away, so that that of another module can take its place, and takes it again.
   No code calls these functions */
#include <dos.h>
#include <alloc.h>
#include "SYMBOLS.H"
#include "SYMLOAD.H"
#include "LOADPROG.H"

static savedTable TABLE_FAR *current = 0;

void far putTableAway(savedTable TABLE_FAR **to, char *program)
{
	savedTable TABLE_FAR *t;

#if defined(BC30) && !defined(TD286)
	if (current)
		current->sorting = sorting;
	current = t = *to = farmalloc(sizeof(savedTable));
#else
	current = t = *to = newZeroed(sizeof(savedTable));
#endif
	t->tables = *symbolTable;
	t->info = headerOfSymbols;
	*(savedMore TABLE_FAR *)t->more = *(savedMore *)&debugExtra;
#ifdef TDW
	memcpy(t->blocks, tableBlocks, sizeof(tableBlocks));
#endif
	t->program = copyText(program);
}

void far useSavedTable(savedTable TABLE_FAR *t)
{
#if defined(BC30) && !defined(TD286)
	if (t) {
		if (current)
			current->sorting = sorting;
		stopSorting();
		*symbolTable = t->tables;
		headerOfSymbols = t->info;
		*(savedMore *)&debugExtra = *(savedMore far *)t->more;
		current = t;
		fetchSelectors(t->program);
		forgetLastFound();
		startSorting(t->sorting);
	}
#else
	*symbolTable = t->tables;
	headerOfSymbols = t->info;
	*(savedMore *)&debugExtra = *(savedMore *)t->more;
	current = t;
#ifdef TDW
	memcpy(tableBlocks, t->blocks, sizeof(tableBlocks));
#endif
	fetchSelectors(t->program);
#endif
}

void far forgetSavedTable(savedTable TABLE_FAR *t)
{
#if defined(BC30) && !defined(TD286)
	if (t == current)
		current = 0;
	dispose(t->program);
	farfree(t);
#else
	dispose(t->program);
	dispose(t);
#endif
}
