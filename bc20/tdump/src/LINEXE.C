/* opts30: -ml -O -Z -d -v -Y */
/*
 * LINEXE.C: the linear executable (LE) of OS/2 2.0 and of Windows 3.x's 386 enhanced mode.
 *
 * TDUMP 3.0 is the first that has it. It takes everything as it stands in the file; the two marks for the
 * order of the bytes are shown, but not obeyed.
 */
#include <alloc.h>
#include <stdio.h>
#include "TDUMP.H"

#define NAME_LENGTH		0x7F	/* of the length byte of a name */
#define MAX_ENTRY_TABLE		0xFC00L

struct LINEAR_EXE {
	unsigned signature;		/* LE */
	unsigned char bigEndianBytes;
	unsigned char bigEndianWords;
	unsigned long level;
	unsigned cpu;
	unsigned system;
	unsigned long moduleVersion;
	unsigned long flags;
	unsigned long pages;
	unsigned long eipObject;
	unsigned long eip;
	unsigned long espObject;
	unsigned long esp;
	unsigned long pageSize;
	unsigned long lastPageSize;	/* not shown */
	unsigned long fixupSize;
	unsigned long fixupChecksum;
	unsigned long loaderSize;
	unsigned long loaderChecksum;
	unsigned long objectTable;	/* offsets from the header, unless noted */
	unsigned long objects;
	unsigned long pageMap;
	unsigned long iteratedMap;
	unsigned long resourceTable;
	unsigned long resources;
	unsigned long residentNames;
	unsigned long entryTable;
	unsigned long directives;
	unsigned long directiveCount;
	unsigned long fixupPageTable;
	unsigned long fixupRecords;
	unsigned long moduleTable;
	unsigned long modules;
	unsigned long procedureNames;
	unsigned long pageChecksums;
	unsigned long dataPages;	/* from the start of the file */
	unsigned long preloadPages;
	unsigned long nonresidentNames;	/* from the start of the file */
	unsigned long nonresidentLength;
	unsigned long nonresidentChecksum;
	unsigned long autoData;		/* not shown */
	unsigned long debugInfo;
	unsigned long debugLength;
};

struct OBJECT {
	unsigned long size;
	unsigned long base;
	unsigned long flags;
	unsigned long firstPage;
	unsigned long pages;
	unsigned long reserved;
};

/* the entries of a bundle, which starts with a count and one of these types */
enum { UNUSED_ENTRIES, ENTRIES_16, CALL_GATES, ENTRIES_32 };

#define ENTRY_EXPORTED		1

struct ENTRY_16 {
	unsigned object;
	unsigned char flags;
	unsigned offset;
};

struct CALL_GATE {
	unsigned object;
	unsigned char flags;
	unsigned offset;
	unsigned gate;
};

struct ENTRY_32 {
	unsigned object;
	unsigned char flags;
	unsigned long offset;
};

static char field[] = "%-*s";
static char yes[] = "Yes";
static char no[] = "No";

/* match: nothing uses these 168 bytes. They are as many as the three variables after them take, so another file
   of the original may have had the same declarations */
char notUsedHere[168];
static unsigned long linPos;	/* where the header is in the file */
static FILE *linFile;
static struct LINEAR_EXE linHeader;

/* prints the header */
void dumpLinearHeader(void)
{
	char *text;
	unsigned long flags;
	int width = 50;
	int flagWidth = 30;

	out("IBM format linear executable\n\n");
	out("%-*s%s endian\n", width, "Byte Order", linHeader.bigEndianBytes ? "Big" : "Little");
	out("%-*s%s endian\n", width, "Word Order", linHeader.bigEndianWords ? "Big" : "Little");
	out("%-*s%08lX\n", width, "Format level", linHeader.level);
	out(field, width, "CPU type");
	switch (linHeader.cpu) {
	case 1:
		text = "80286";
		break;
	case 2:
		text = "80386";
		break;
	case 3:
		text = "80486";
		break;
	case 4:
		text = "80586";
		break;
	case 0x20:
		text = "i860 (N10)";
		break;
	case 0x21:
		text = "i? (N11)";
		break;
	case 0x40:
		text = "MIPS Mark I (R2000, R3000)";
		break;
	case 0x41:
		text = "MIPS Mark II (R6000)";
		break;
	case 0x42:
		text = "MIPS Mark III (R4000)";
		break;
	default:
		text = "Unknown";
	}
	out(text);
	outChar('\n');
	out("%-*s", width, "Operating system");
	switch (linHeader.system) {
	case 1:
		text = "OS/2";
		break;
	case 4:
		text = "WINDOWS";
		break;
	default:
		text = "Unknown";
	}
	out(text);
	outChar('\n');
	out("%-*s%08lX\n", width, "Module version", linHeader.moduleVersion);
	out("%-*s%08lX\n", width, "Module flags", linHeader.flags);
	flags = linHeader.flags;
	out("\t%-*s: %s\n", flagWidth, "Instance init", flags & 4 ? yes : no);
	out("\t%-*s: %s\n", flagWidth, "Internal fixups removed", flags & 0x10 ? yes : no);
	out("\t%-*s: %s\n", flagWidth, "External fixups removed", flags & 0x20 ? yes : no);
	switch ((flags & 0x300) >> 8) {
	case 0:
		text = "Unknown";
		break;
	case 1:
		text = "Incompatible with windowing API";
		break;
	case 2:
		text = "Compatible with windowing API";
		break;
	case 3:
		text = "Uses windowing API";
		break;
	}
	out("\t%-*s: %s\n", flagWidth, "API", text);
	out("\t%-*s: %s\n", flagWidth, "Errors in module", flags & 0x2000 ? yes : no);
	out("\t%-*s: %s\n", flagWidth, "Library module", flags & 0x8000 ? yes : no);
	out("%-*s%08lXh\n", width, "Page count", linHeader.pages);
	out("%-*s%08lXh\n", width, "Starting EIP object number", linHeader.eipObject);
	out("%-*s%08lXh\n", width, "Starting EIP", linHeader.eip);
	out("%-*s%08lXh\n", width, "Starting ESP object number", linHeader.espObject);
	out("%-*s%08lXh\n", width, "Starting ESP", linHeader.esp);
	out("%-*s%08lXh\n", width, "Page size", linHeader.pageSize);
	out("%-*s%08lXh\n", width, "Fixup size", linHeader.fixupSize);
	out("%-*s%08lXh\n", width, "Page checksum", linHeader.fixupChecksum);
	out("%-*s%08lXh\n", width, "Loader section size", linHeader.loaderSize);
	out("%-*s%08lXh\n", width, "Loader section checksum", linHeader.loaderChecksum);
	out("%-*s%08lXh\n", width, "Object table offset", linHeader.objectTable);
	out("%-*s%08lXh\n", width, "Object count", linHeader.objects);
	out("%-*s%08lXh\n", width, "Object page map table offset", linHeader.pageMap);
	out("%-*s%08lXh\n", width, "Object iterate data map offset", linHeader.iteratedMap);
	out("%-*s%08lXh\n", width, "Resource table offset", linHeader.resourceTable);
	out("%-*s%08lXh\n", width, "Resource count", linHeader.resources);
	out("%-*s%08lXh\n", width, "Resident names table offset", linHeader.residentNames);
	out("%-*s%08lXh\n", width, "Entry table offset", linHeader.entryTable);
	out("%-*s%08lXh\n", width, "Module directives offset", linHeader.directives);
	out("%-*s%08lXh\n", width, "Module directives count", linHeader.directiveCount);
	out("%-*s%08lXh\n", width, "Fixup page table offset", linHeader.fixupPageTable);
	out("%-*s%08lXh\n", width, "Fixup record table offset", linHeader.fixupRecords);
	out("%-*s%08lXh\n", width, "Import module table offset", linHeader.moduleTable);
	out("%-*s%08lXh\n", width, "Import module entry count", linHeader.modules);
	out("%-*s%08lXh\n", width, "Import procedure names table offset", linHeader.procedureNames);
	out("%-*s%08lXh\n", width, "Per-page checksum table offset", linHeader.pageChecksums);
	out("%-*s%08lXh\n", width, "Data pages offset", linHeader.dataPages);
	out("%-*s%08lXh\n", width, "Preload page count", linHeader.preloadPages);
	out("%-*s%08lXh\n", width, "Non-resident names table offset", linHeader.nonresidentNames);
	out("%-*s%08lXh\n", width, "Non-resident names table length", linHeader.nonresidentLength);
	out("%-*s%08lXh\n", width, "Non-resident names table checksum", linHeader.nonresidentChecksum);
	out("%-*s%08lXh\n", width, "Debug info offset", linHeader.debugInfo);
	out("%-*s%08lXh\n", width, "Debug info length", linHeader.debugLength);
}

/* prints the objects, which are what a new executable calls segments */
void dumpLEObject(void)
{
	unsigned long flags;
	struct OBJECT object;
	unsigned i;

	out("Object tables\t\t\t\tFile offset: %08lxh\n\n", linHeader.objectTable + linPos);
	fseek(linFile, linHeader.objectTable + linPos, SEEK_SET);
	for (i = 1; i <= linHeader.objects; i++) {
		fread(&object, sizeof object, 1, linFile);
		out("Object %u\n", i);
		out("\tVirtual size  : %08lXh\tRelocation Base Address: %08lXh\n",
			object.size, object.base);
		out("\tPage map index: %08lXh\tPage map entries       : %08lXh\n",
			object.firstPage, object.pages);
		flags = object.flags;
		out("\tObject flags  : %08lXh\t( ", flags);
		if (flags & 1)
			out("READABLE ");
		if (flags & 2)
			out("WRITEABLE ");
		if (flags & 4)
			out("EXECUTABLE ");
		if (flags & 8)
			out("RESOURCE ");
		if (flags & 0x10)
			out("DISCARDABLE ");
		if (flags & 0x20)
			out("SHARED ");
		if (flags & 0x40)
			out("PRELOAD ");
		if (flags & 0x80)
			out("INVALID ");
		switch (flags & 0x300) {
		case 0x100:
			out("ZERO FILLED ");
			break;
		case 0x200:
			out("RESIDENT ");
			break;
		case 0x300:
			out("RESIDENT/CONTIGUOUS ");
			break;
		}
		if (flags & 0x400)
			out("RESIDENT/LONG_LOCKABLE ");
		if (flags & 0x1000)
			out("16:16_ALIAS ");
		if (flags & 0x2000)
			out("BIG ");
		if (flags & 0x4000)
			out("CONFORMING ");
		if (flags & 0x8000)
			out("OBJECT_I/O_PRIVILEGE_LEVEL ");
		out(")\n");
		out("\n");
	}
}

/* prints the kind of each page and where it is in the file. An entry of the map is a page number of three
   bytes, the highest first, and a byte of flags */
void dumpPageTable(void)
{
	unsigned long i;
	unsigned long entry;
	char *text;
	unsigned long position;
	int type;

	out("Object page map table\t\t\tFile offset: %08lXh\n\n", linHeader.pageMap + linPos);
	fseek(linFile, linHeader.pageMap + linPos, SEEK_SET);
	for (i = 1; i <= linHeader.pages; i++) {
		fread(&entry, sizeof entry, 1, linFile);
		out("\tPage: %08lXh\t\t", i);
		type = (entry & 0xC0000000L) >> 30;
		switch (type) {
		case 0:
			text = "Legal";
			break;
		case 1:
			text = "Iterated";
			break;
		case 2:
			text = "Invalid";
			break;
		case 3:
			text = "Zero filled";
			break;
		}
		out("%s\n", text);
		if (type == 1)
			out("\tIterated data page offset: ");
		else
			out("\tFile offset: ");
		/* bug: takes the flags and the lowest byte of the page number, so only a page
		   below 256 without flags comes out right */
		position = (((entry & 0xFFFF0000L) >> 16) - 1) * linHeader.pageSize +
			linHeader.dataPages;
		out("%08lXh\n", position);
		outChar('\n');
	}
}

/* prints the names at the file's position, up to the empty one */
void dumpNames(void)
{
	unsigned char length;
	int ordinal;
	char name[130];

	out("\tOrdinal\tName\n\n");
	for (;;) {
		fread(&length, 1, 1, linFile);
		if (length == 0)
			break;
		length &= NAME_LENGTH;
		fread(name, length + 2, 1, linFile);
		ordinal = *(int *)(name + length);
		name[length] = 0;
		out("\t%-4d\t\t%s\n", ordinal, name);
	}
	outChar('\n');
}

/* the first of the resident names is the module's */
void dumpResNames(void)
{
	unsigned char length;
	char name[130];

	out("Resident names table\t\t\tFile offset: %08lXh\n\n", linHeader.residentNames + linPos);
	if (linHeader.residentNames == 0)
		out("\4No Resident names table present\n");
	else {
		fseek(linFile, linHeader.residentNames + linPos, SEEK_SET);
		fread(&length, 1, 1, linFile);
		fread(name, length + 2, 1, linFile);
		name[length] = 0;
		out("\tModule name: %s\n\n", name);
		dumpNames();
	}
}

/* and the first of the others is its description */
void dumpNonresNames(void)
{
	unsigned char length;
	char name[130];

	out("Non-resident names table\t\tFile offset: %08lXh\n\n", linHeader.nonresidentNames);
	if (linHeader.nonresidentNames == 0)
		out("\4No Non-resident names table present\n");
	else {
		fseek(linFile, linHeader.nonresidentNames, SEEK_SET);
		fread(&length, 1, 1, linFile);
		fread(name, length + 2, 1, linFile);
		name[length] = 0;
		out("\tModule description: %s\n\n", name);
		dumpNames();
	}
}

/* prints the entry table, which ends where the next table that exists starts.
   bug: first stays 1, so the entries of every bundle are numbered from 1 */
void dumpEntries(void)
{
	unsigned long end;
	unsigned size;
	unsigned char *bundle;
	unsigned char *table;		/* bug: not set when the table is too large, but tested */
	struct ENTRY_16 *entry16;
	struct CALL_GATE *gate;
	struct ENTRY_32 *entry32;
	unsigned char fits;
	int first;
	unsigned i;

	first = 1;
	fits = 1;
	out("Entry table\t\t\t\tFile offset: %08lXh\n\n", linHeader.residentNames + linPos);
	if (linHeader.directives)
		end = linHeader.directives;
	else if (linHeader.pageChecksums)
		end = linHeader.pageChecksums;
	else
		end = linHeader.fixupPageTable;
	if (end - linHeader.entryTable < MAX_ENTRY_TABLE)
		size = end - linHeader.entryTable;
	else
		fits = 0;
	if (fits)
		table = malloc(size);
	if (table == NULL)
		fits = 0;
	if (!fits) {
		out("Entry Table too large\n");
		return;
	}
	fseek(linFile, linHeader.entryTable + linPos, SEEK_SET);
	fread(table, size, 1, linFile);
	bundle = table;
	for (;;) {
		if (bundle[0] == 0)
			break;
		switch (bundle[1]) {
		case UNUSED_ENTRIES:
			out("\tUnused entries %u - %u\n", first, first + bundle[0] - 1);
			bundle += 2;
			break;
		case ENTRIES_16:
			entry16 = (struct ENTRY_16 *)(bundle + 2);
			out("\t%u 16 Bit entries\n", bundle[0]);
			for (i = 0; i < bundle[0]; i++) {
				out("\tEntry: %4u\tObject: %4Xh\tOffset: %04Xh  ", first + i,
					entry16->object, entry16->offset);
				if (entry16->flags & ENTRY_EXPORTED)
					out("EXPORTED");
				outChar('\n');
				entry16++;
			}
			bundle = (unsigned char *)entry16;
			break;
		case CALL_GATES:
			gate = (struct CALL_GATE *)(bundle + 2);
			out("\t%u 16 Bit entries\n", bundle[0]);
			for (i = 0; i < bundle[0]; i++) {
				out("\tEntry: %4u\tObject: %4Xh\tOffset: %04Xh  ", first + i,
					gate->object, gate->offset);
				if (gate->flags & ENTRY_EXPORTED)
					out("EXPORTED");
				outChar('\n');
				gate++;
			}
			bundle = (unsigned char *)gate;
			break;
		case ENTRIES_32:
			entry32 = (struct ENTRY_32 *)(bundle + 2);
			out("\t%u 32 Bit entries\n", bundle[0]);
			for (i = 0; i < bundle[0]; i++) {
				out("\tEntry: %4u\tObject: %4Xh\tOffset: %08lXh  ", first + i,
					entry32->object, entry32->offset);
				if (entry32->flags & ENTRY_EXPORTED)
					out("EXPORTED");
				outChar('\n');
				entry32++;
			}
			bundle = (unsigned char *)entry32;
			break;
		}
		outChar('\n');
	}
}

/* prints the header at base, and then the tables */
void dumpLinFile(FILE *f, unsigned long base)
{
	out("\nLinear Executable File\n\n");
	linPos = base;
	linFile = f;
	fseek(linFile, base, SEEK_SET);
	fread(&linHeader, sizeof linHeader, 1, linFile);
	out("Header base: %08lX\n\n", base);
	dumpLinearHeader();
	outChar('\n');
	dumpLEObject();
	outChar('\n');
	dumpPageTable();
	outChar('\n');
	dumpResNames();
	outChar('\n');
	dumpNonresNames();
	outChar('\n');
	dumpEntries();
	outChar('\n');
}
