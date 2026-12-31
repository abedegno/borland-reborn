/* target: ovr087 */
/* tprof: ovr131 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg044 */
/* tdw bc30: seg001_1DBA */
/* td bc30: ovr089 */
/* NUMBEROF.C: the number of a record of the symbol table. TDW.EXE and TD286.EXE have the function in TABPAGES.C, which includes this */
#include <dos.h>
#include "SYMTAB.H"

/* the number of RECORD in TABLE; the reverse of recordAt() */
int far pascal numberOfRecord(void far *record, int table)
{
	long position = 0;
	unsigned size;

	if (tablesInFile && tableKinds[table].onDisk) {
		long start;

		if (table == T_SYMBOLS || table == T_NAMES)
			start = 0;
		else {
			int field = tableKinds[table].position;

			start = *(long *)((char *)symbolTable + field);
		}
		return numberInFile(table, start, tableKinds[table].size);
	}
#if defined(TDW) || defined(TD286)
	{
		tableBlock *block;

		for (block = tableBlocks[table]; block; block = block->next) {
			if (FP_SEG(record) == FP_SEG(block->memory)) {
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
#if !defined(TDW) && !defined(TD286)
		position = 0;
#endif
	} else {
		int field;

		size = tableKinds[table].size;
#if !defined(TDW) && !defined(TD286)
		field = tableKinds[table].position;
		position -= *(long *)((char *)symbolTable + field);
#endif
	}
	return (unsigned long)position / size + 1;
}
