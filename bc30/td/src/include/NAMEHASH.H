/* NAMEHASH.H: names and symbols found by a hash of the name (NAMEHASH.C). Turbo Debugger 2.x searched sorted tables instead */
#ifndef NAMEHASH_H
#define NAMEHASH_H

#include "SYMTAB.H"

unsigned far chooseBuckets(unsigned names);		/* how many buckets the table gets for so many names: symbolTable->buckets */
int far clearNameHash(void);				/* empties the tables for a new program. 0 when there is no room */
unsigned far hashOfName(char *name);			/* its bucket, from 1 on */
void far pascal cutParameters(char *name);		/* of a mangled name of C++ */
void far pascal addNameToHash(int number, char *name);	/* adds name NUMBER, which cutParameters() cuts */
void far addAllSymbols(void);				/* the global ones, or in a program of Turbo Pascal those of the units */
int far nameNumbered(char *name);			/* the number of NAME, or 0 */
int far symbolsNamed(char *name, list *numbers);	/* adds the numbers of all symbols called NAME; gives how many there are */

#endif
