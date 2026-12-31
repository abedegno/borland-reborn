/* target: ovr189 */
/* tdw: seg036_18F0 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr199 */
/* tprof bc30: seg007 */
/* tdw bc30: seg046_1D8A */
/* TABLESET.C: puts the current symbol table away, so that that of another module can take its place, and takes it again.
   No code calls these functions */
#include <dos.h>
#include <alloc.h>
#include "SYMBOLS.H"
#include "SYMLOAD.H"
#include "LOADPROG.H"

#if !defined(BC30) || defined(TD286)
static
#endif
savedTable TABLE_FAR *currentTable = 0;	/* the one that is in use, or 0 */

void far putTableAway(savedTable TABLE_FAR **to, char *program)
{
	savedTable TABLE_FAR *t;

#if defined(BC30) && !defined(TD286)
	if (currentTable)
		currentTable->sorting = sorting;
	currentTable = t = *to = farmalloc(sizeof(savedTable));
#else
	currentTable = t = *to = newZeroed(sizeof(savedTable));
#endif
	t->tables = *symbolTable;
	t->info = headerOfSymbols;
	*(savedMore TABLE_FAR *)t->more = *(savedMore *)&debugExtra;
#if defined(TDW) && defined(BC30)
	farMemmove(t->blocks, tableBlocks, sizeof(tableBlocks));
#elif defined(TDW)
	memcpy(t->blocks, tableBlocks, sizeof(tableBlocks));
#endif
	t->program = copyText(program);
}

void far useSavedTable(savedTable TABLE_FAR *t)
{
#if defined(BC30) && !defined(TD286)
	if (t) {
		if (currentTable)
			currentTable->sorting = sorting;
		stopSorting();
		*symbolTable = t->tables;
		headerOfSymbols = t->info;
		*(savedMore *)&debugExtra = *(savedMore far *)t->more;
		currentTable = t;
#ifdef TDW
		farMemmove(tableBlocks, t->blocks, sizeof(tableBlocks));
#endif
		fetchSelectors(t->program);
		forgetLastFound();
		startSorting(t->sorting);
	}
#else
	*symbolTable = t->tables;
	headerOfSymbols = t->info;
	*(savedMore *)&debugExtra = *(savedMore *)t->more;
	currentTable = t;
#ifdef TDW
	memcpy(tableBlocks, t->blocks, sizeof(tableBlocks));
#endif
	fetchSelectors(t->program);
#endif
}

void far forgetSavedTable(savedTable TABLE_FAR *t)
{
#if defined(BC30) && !defined(TD286)
	if (t == currentTable)
		currentTable = 0;
	dispose(t->program);
	freeFarBlock(t);
#else
	dispose(t->program);
	dispose(t);
#endif
}
