/* target: ovr087 */
/* tprof: ovr131 */
/* opts: -mm -O -d -Y -Z */
/* NUMBEROF.C: the number of a record of the symbol table. Turbo Debugger for Windows has the function in TABPAGES.C, which includes this */
#include <dos.h>
#include "SYMTAB.H"

/* the number of RECORD in TABLE; the reverse of recordAt() */
int far pascal numberOfRecord(void far *record, int table)
{
	long position = 0;
	unsigned size;
	long start;

	if (tablesInFile && tableKinds[table].onDisk) {
		if (table == T_SYMBOLS || table == T_NAMES)
			start = 0;
		else {
			int field = tableKinds[table].position;

			start = *(long *)((char *)symbolTable + field);
		}
		return numberInFile(table, start, tableKinds[table].size);
	}
#ifdef TDW
	{
		tableBlock *block;

		for (block = tableBlocks[table]; block; block = block->next) {
			if (FP_SEG(block->memory) == FP_SEG(record)) {
				position += FP_OFF(record) - FP_OFF(block->memory);
				break;
			}
			position += block->size;
		}
	}
#else
	if (!symbolsInEms)
		position = ((long)(FP_SEG(record) - FP_SEG(symbolTable->start)) << 4) + FP_OFF(record) - FP_OFF(symbolTable->start);
	else
		position = ((long)currentPage << 14) + FP_OFF(record);
#endif
	if (table == T_SYMBOLS)
		size = sizeof(symbol);
	else if (table == T_NAMES) {
		size = 1;
#ifndef TDW
		position = 0;
#endif
	} else {
		int field;

		size = tableKinds[table].size;
#ifndef TDW
		field = tableKinds[table].position;
		position -= *(long *)((char *)symbolTable + field);
#endif
	}
	return (unsigned long)position / size + 1;
}
