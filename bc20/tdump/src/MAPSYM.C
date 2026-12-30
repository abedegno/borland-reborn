/* opts30: -ml -O -Z -d -v -Y */
/*
 * MAPSYM.C: the symbol file (.SYM) that MAPSYM makes of a linker's map, for SYMDEB and the Windows debuggers.
 *
 * TDUMP 3.0 is the first that has it; it lost the overlay files of YALTA.C.
 */
#include <alloc.h>
#include <stdio.h>
#include "TDUMP.H"

#define SYMBOLS_32		1	/* the flags of a map and of a segment */
#define ALPHABETIC		2

struct MAP {
	unsigned next;			/* in paragraphs from the start of the file; 0: the last, */
	unsigned char flags;		/* where this is the minor version of MAPSYM, */
	unsigned char version;		/* and this the major one */
	unsigned entrySegment;
	unsigned constants;
	unsigned constantTable;
	unsigned segments;
	unsigned segmentTable;		/* in paragraphs from the start of the file */
	unsigned char maxName;
	unsigned char nameLength;	/* the name follows */
};

struct MAP_SEGMENT {
	unsigned next;			/* in paragraphs from the start of the file */
	unsigned symbols;
	unsigned symbolTable;		/* from the start of this record: the offsets of the symbols */
	unsigned address;
	unsigned unused[3];
	unsigned char flags;
	unsigned char unused2;
	unsigned lines;
	unsigned char unused3[2];
	unsigned char nameLength;	/* the name follows */
};

union MAP_SYMBOL {			/* the name follows */
	struct {
		unsigned offset;
		unsigned char nameLength;
	} s16;
	struct {
		unsigned long offset;
		unsigned char nameLength;
	} s32;
};

/* prints the symbols of the segment at position, in the order of the table */
void dumpSymList(FILE *f, long position, unsigned symbolTable, unsigned address,
	unsigned count, int is32)
{
	unsigned *offsets;
	union MAP_SYMBOL symbol;
	char name[257];
	unsigned i;

	offsets = calloc(count, sizeof(unsigned));
	if (offsets == NULL)
		out("Not enough memory to dump symbols\n");
	else {
		fseek(f, position + symbolTable, SEEK_SET);
		fread(offsets, count, sizeof(unsigned), f);
		for (i = 0; i < count; i++) {
			fseek(f, position + offsets[i], SEEK_SET);
			fread(&symbol, is32 ? sizeof symbol.s32 : sizeof symbol.s16, 1, f);
			if (is32) {
				fread(name, symbol.s32.nameLength, 1, f);
				name[symbol.s32.nameLength] = 0;
				out("\4%04X:%08lX\t%s\n", address, symbol.s32.offset, name);
			} else {
				fread(name, symbol.s16.nameLength, 1, f);
				name[symbol.s16.nameLength] = 0;
				out("\4%04X:%04X\t%s\n", address, symbol.s16.offset, name);
			}
		}
		outChar('\n');
		free(offsets);
	}
}

/* prints the segments of a map, which start at the file's position */
void dumpMapSegments(FILE *f, unsigned count)
{
	long position;
	struct MAP_SEGMENT segment;
	char name[129];
	unsigned i;

	for (i = 0; i < count; i++) {
		position = ftell(f);
		fread(&segment, 1, sizeof segment, f);
		fread(name, 1, segment.nameLength, f);
		name[segment.nameLength] = 0;
		out("Segment: %s\t", name);
		out("%d-bit symbols", segment.flags & SYMBOLS_32 ? 32 : 16);
		if (segment.flags & ALPHABETIC)
			out("\tHas alphabetic symbol table");
		out("\tFile offset: %08lXh\n", position);
		outChar('\n');
		out("\2Symbol count: %u\tSymbols array offset: %04lXh\n", segment.symbols,
			segment.symbolTable + position);
		out("\2Line number offsets: %04X\n", segment.lines);
		outChar('\n');
		dumpSymList(f, position, segment.symbolTable, segment.address, segment.symbols,
			segment.flags & SYMBOLS_32);
		fseek(f, (long)segment.next << 4, SEEK_SET);
	}
}

/* prints the maps of the file, up to the last, which has only the version */
void dumpMapSym(FILE *f)
{
	long position;
	struct MAP map;
	char name[128];

	for (;;) {
		position = ftell(f);
		if (!fread(&map, 1, sizeof map, f))
			break;
		fread(name, map.nameLength, 1, f);
		name[map.nameLength] = 0;
		if (map.next == 0) {
			out("Last MAPDEF - MAPSYM Version %d.%d\tFile offset %08lXh\n", map.version,
				map.flags, position);
			break;
		}
		out("Map: %s\t", name);
		out("%d-bit symbols", map.flags & SYMBOLS_32 ? 32 : 16);
		if (map.flags & ALPHABETIC)
			out("\tHas alphabetic symbol table");
		out("\tFile Offset: %08lXh\n", position);
		outChar('\n');
		out("Segment entry: %04xh\tMax symbol length: %d\n", map.entrySegment, map.maxName);
		out("Constants: %02u\tConstant definitions offset: %04Xh\n", map.constants,
			map.constantTable);
		out("Segments:  %02u\t Segment definitions offset: %04lXh\n", map.segments,
			(long)map.segmentTable << 4);
		outChar('\n');
		fseek(f, (long)map.segmentTable << 4, SEEK_SET);
		dumpMapSegments(f, map.segments);
		fseek(f, (long)map.next << 4, SEEK_SET);
	}
}
