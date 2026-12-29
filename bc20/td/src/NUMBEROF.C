/* target: ovr087 */
/* tprof: ovr131 */
/* opts: -mm -O -d -Y -Z */
/* NUMBEROF.C: the number of a record of the symbol table */
#include <dos.h>
#include "SYMTAB.H"

/* the number of RECORD in TABLE; the reverse of recordAt() */
int far pascal numberOfRecord(void far *record, register int table)
{
	long position = 0, start;
	register unsigned size;

	if (tablesInFile && tableKinds[table].onDisk) {
		if (table == T_SYMBOLS || table == T_NAMES)
			start = 0;
		else {
			register int field = tableKinds[table].position;

			start = *(long *)((char *)symbolTable + field);
		}
		return numberInFile(table, start, tableKinds[table].size);
	}
	if (!symbolsInEms)
		position = ((long)(FP_SEG(record) - FP_SEG(symbolTable->start)) << 4) + FP_OFF(record) - FP_OFF(symbolTable->start);
	else
		position = ((long)currentPage << 14) + FP_OFF(record);
	if (table == T_SYMBOLS)
		size = sizeof(symbol);
	else if (table == T_NAMES) {
		size = 1;
		position = 0;
	} else {
		register int field;

		size = tableKinds[table].size;
		field = tableKinds[table].position;
		position -= *(long *)((char *)symbolTable + field);
	}
	return (unsigned long)position / size + 1;
}
