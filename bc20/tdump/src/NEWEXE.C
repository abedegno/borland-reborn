/* opts: -ml -O -Z -N -d -v */
/* opts30: -ml -O -Z -d -v -Y */
/*
 * The new executable (NE) of OS/2 1.x and Windows.
 */
#include <alloc.h>
#include <io.h>
#include <stdio.h>
#include <stdlib.h>
#include "TDUMP.H"

#define NEW_SIGNATURE		0x454E	/* NE */
#define BY_NUMBER		0x8000
#define NUMBER			0x7FFF
#define MOVABLE			0xFF	/* the segment byte of a bundle of movable entries */
#define ENTRY_EXPORTED		1
#define ENTRY_SINGLE_DATA	2

/* struct NEW_EXE's system */
#define OS2			1
#define WINDOWS			2
#define BOSS			5

#ifdef BC30
#define LAST_SYSTEM		BOSS
#define IS_DATA(type)		((type) & 1)
#define REAL_MODE		4	/* of a segment's type, for BOSS */
#define WHERE(position)		(position)
#define READ_WORD(word)		fread(&word, sizeof word, 1, f)
#define IF_NO_LENGTH(value)	length = (value); if (length == 0)

/* what the texts of 3.0 have in another way */
#define SIZE_END		". )\n"
#define TABLE_OFFSET		"\t\t\toffset: %04lXh\n"
#define SEGMENT_TITLE		"\4Segment Number: %02Xh\n"
#define MOVABLE_TEXT		"Moveable"
#define BIT_9_TEXT		"Conforming  "
#define TYPE_FORMAT		"%s"
#define TYPE_TEXT		"type"
#define RESOURCE_TITLE		"\10  Identifier: "
#define RESOURCE_NUMBER		"%-5u\t\t"
#define RESOURCE_ATTRIBUTES	"\10  Attributes: "
#define NAMES			"\4"
#define BEFORE_ENTRY		""
#define AT_ENTRY		"\t"
#define RELOCATIONS		"\4"
#define RELOCATION_GAP		"\n"
#define RELOCATION_TITLE	"\4type    offset\ttarget\n"
#define RELOCATION_LINE		"\4%-8s%04Xh\t"
#define ADDRESS			"%04Xh:%04Xh"
#define NO_ENTRY_TYPE		""
#else
#define LAST_SYSTEM		4
#define IS_DATA(type)		(type)
#define WHERE(position)		ftell(f)	/* bug: wrong for the last two tables */
#define READ_WORD(word)		word = getw(f)
#define IF_NO_LENGTH(value)	if ((length = (value)) == 0)

#define SIZE_END		" )\n"
#define TABLE_OFFSET		"\t\toffset: %04lXh\n"
#define SEGMENT_TITLE		"\2Segment Number: %04Xh\n"
#define MOVABLE_TEXT		"Movable"
#define BIT_9_TEXT		"Debug_info  "
#define TYPE_FORMAT		"%-14s"
#define TYPE_TEXT		"Resource type"
#define RESOURCE_TITLE		"\10Resource: "
#define RESOURCE_NUMBER		"%5u\t\t"
#define RESOURCE_ATTRIBUTES	"\10  Attributes : "
#define NAMES			"\2"
#define BEFORE_ENTRY		" "
#define AT_ENTRY		"\2"
#define RELOCATIONS		"\6"
#define RELOCATION_GAP		""
#define RELOCATION_TITLE	"\6type     offset\ttarget\n"
#define RELOCATION_LINE		"\6%s\t%04Xh\t"
#define ADDRESS			"%04X:%04X"
#define NO_ENTRY_TYPE		"?? "
#endif

struct NEW_EXE {
	unsigned signature;
	unsigned char linkerVersion;
	unsigned char linkerRevision;
	unsigned entryTable;		/* offsets from the header */
	unsigned entryLength;
	long crc;
	unsigned flags;
	unsigned autoData;
	unsigned heap;
	unsigned stack;
	void far *entryPoint;
	void far *stackPointer;
#ifdef BC30
	unsigned segments;
	unsigned modules;
#else
	int segments;
	int modules;
#endif
	unsigned nonresidentLength;
	unsigned segmentTable;
	unsigned resourceTable;
	unsigned residentNames;
	unsigned moduleTable;
	unsigned importedNames;
	long nonresidentNames;		/* from the start of the file */
	unsigned movableEntries;
	unsigned alignShift;
	unsigned resourceSegments;
	unsigned char system;
	unsigned char otherFlags;
	unsigned gangload;
	unsigned gangloadLength;
	unsigned swapArea;
	unsigned windowsVersion;
};

struct SEGMENT_ENTRY {
	unsigned sector;
	unsigned length;
	unsigned type:3;
	unsigned iterated:1;
	unsigned movable:1;
	unsigned sharable:1;
	unsigned preloaded:1;
	unsigned readOnly:1;
	unsigned relocations:1;
	unsigned debugInfo:1;		/* 3.0 takes it for "conforming" */
	unsigned dpl:2;
	unsigned discardable:1;
	unsigned priority:3;
	unsigned allocate;
};

struct RELOCATION {
	unsigned char type;
	unsigned char flags;
	unsigned offset;
	union {
		unsigned module;
		unsigned char segment;
	} to;
	unsigned target;
};

struct MOVABLE_ENTRY {
	unsigned char flags;
	unsigned int3F;
	unsigned char segment;
	unsigned offset;
};

struct FIXED_ENTRY {
	unsigned char flags;
	unsigned offset;
};

struct RESOURCE_TYPE {
	unsigned id;
	unsigned count;
	long reserved;
};

struct RESOURCE {
	unsigned offset;
	unsigned length;
	unsigned unknown:4;
	unsigned movable:1;
	unsigned sharable:1;
	unsigned preload:1;
	unsigned unknown2:5;
	unsigned priority:4;
	unsigned id;
	long reserved;
};

#ifdef BC30
char *systems[] = { "Unknown", "OS/2", "Windows", "MS-DOS 4.x", "Windows 386", "BOSS" };
#else
char *systems[] = { "Unknown", "OS/2", "Windows", "MS-DOS 4.x", "Windows 386" };
#endif
char *resourceTypes[] = {
	"Unknown", "Cursor", "Bitmap", "Icon", "Menu", "Dialog", "String Table",
	"Font Directory", "Font", "Accelerator", "RC Data", "Error Table",
	"Group Cursor", "Unknown", "Group Icon", "Name Table"
};
char *dataGroups[] = { "none", "single (shared)", "multiple (unshared)" };
unsigned char *entryTable = NULL;

void outEntry(unsigned number);

/* prints the header, and then each table that it names. f may be at any place */
#ifdef BC30
void dumpNewExe(FILE *f, long header)		/* the caller has read its signature */
#else
void dumpNewExe(FILE *f)
#endif
{
	struct SEGMENT_ENTRY segment;
	struct RELOCATION relocation;
	struct MOVABLE_ENTRY *movable;
	struct FIXED_ENTRY *fixed;
	unsigned number;
	unsigned char *entries;
	char *names;
	char *nonresident;
	unsigned char *imported;
	unsigned *modules;
	unsigned char *resources;
	struct RESOURCE_TYPE *type;
	struct RESOURCE *resource;
	char *name;
	char *start;
	long size;
	long position;
#ifndef BC30
	long header;
#endif
	int module;
	unsigned unit;
	int j;
	int relocations;
	int count;
	int known;
	int id;
	struct NEW_EXE exe;
#ifdef BC30
	unsigned length;
#else
	int length;
#endif
	int i;

	imported = NULL;
	modules = NULL;
	count = 1;
	out("\nNew Executable header\n");
#ifndef BC30
	fseek(f, 60L, SEEK_SET);
	fread(&header, sizeof header, 1, f);
#endif
	fseek(f, header, SEEK_SET);
	fread(&exe, sizeof exe, 1, f);
#ifndef BC30
	if (exe.signature != NEW_SIGNATURE) {
		out("Invalid signature for a new EXE file - found %04X, expected %04X\n\n",
			exe.signature, NEW_SIGNATURE);
		return;
	}
	outChar('\n');
#endif
	position = ftell(f);
	fseek(f, 0L, SEEK_END);
	size = ftell(f);
	fseek(f, position, SEEK_SET);
	out("%-52s%s\n", "Operating system",
		exe.system >= 0 && exe.system <= LAST_SYSTEM ? systems[exe.system] : "invalid");
	out("%-50s  0%08lXh\n", "File Load CRC", exe.crc);
	out("%-50s  %Fp\n", "Program Entry Point   (CS:IP)", exe.entryPoint);
	out("%-50s  %Fp\n", "Initial Stack Pointer (SS:SP)", exe.stackPointer);
	outWord("Auto Data Segment Index", exe.autoData);
	outWord("Initial Local Heap Size", exe.heap);
	outWord("Initial Stack Size", exe.stack);
	outWord("Segment count", exe.segments);
	outWord("Module reference count", exe.modules);
	outWord("Moveable Entry Point Count", exe.movableEntries);
	outWord("File alignment unit size", 1 << exe.alignShift);
	out("%-48s  %6lXh  (%6ld" SIZE_END, "DOS File Size", size, size);
	out("%-50s  %d.%02d\n", "Linker Version", exe.linkerVersion, exe.linkerRevision);
	out("Program Flags\n");
	out("\4%-22s : %s\n", "DGROUP", dataGroups[exe.flags & 3]);
	out("\4%-22s : %s\n", "Global initializaton", yesNo(exe.flags & 4));
	out("\4%-22s : %s\n", "Protected mode only", yesNo(exe.flags & 8));
#ifndef BC30
	out("\4%-22s : %s\n", "8086 instructions only", yesNo(exe.flags & 0x10));
	out("\4%-22s : %s\n", "80286 instructions", yesNo(exe.flags & 0x20));
	out("\4%-22s : %s\n", "80386 instructions", yesNo(exe.flags & 0x40));
	out("\4%-22s : %s\n", "80x87 instructions", yesNo(exe.flags & 0x80));
#endif
	switch (exe.flags & 0x700) {
#ifdef BC30
	case 0x100:
		name = "Not compatible with windowing API";
		break;
	case 0x200:
		name = "Compatible with windowing API";
		break;
	case 0x300:
		name = "Uses windowing API";
		break;
#else
	case 0x100:
		name = "Full screen";
		break;
	case 0x200:
		name = "Compatible with Windows/P.M. API";
		break;
	case 0x300:
		name = "Uses Windows/P.M. API";
		break;
#endif
	default:
		name = "Unknown";
	}
	out("\4%-22s : %s\n", "Application type", name);
#ifdef BC30
	out("\4%-22s : %s\n", "Self Loading", yesNo(exe.flags & 0x800));
#endif
	out("\4%-22s : %s\n", "Errors in image", yesNo(exe.flags & 0x2000));
	out("\4%-22s : %s\n", "Module type",
		exe.flags & 0x8000 ? "Dynamic link Library (DLL)" : "Application");
#ifdef BC30
	if (exe.system == WINDOWS || exe.system == OS2)
		out("Other EXE Flags\n");
	if (exe.system == WINDOWS) {
#else
	out("Other EXE Flags\n");
	out("\4%-22s : %s\n", "Support for long file names", yesNo(exe.otherFlags & 1));
#endif
	out("\4%-22s : %s\n", "2.X protected mode", yesNo(exe.otherFlags & 2));
	out("\4%-22s : %s\n", "2.X proportional font", yesNo(exe.otherFlags & 4));
	out("\4%-22s : %s\n", "Gangload area", yesNo(exe.otherFlags & 8));
	if (exe.otherFlags & 8) {
		out("%-52s%04lXh\n", "Start of Gangload Area",
			(long)exe.gangload << exe.alignShift);
		out("%-52s%04lXh\n", "Length of Gangload Area",
			(long)exe.gangloadLength << exe.alignShift);
	} else {
		out("%-52s%04Xh\n", "Offset to return thunks", exe.gangload);
		out("%-52s%04Xh\n", "Offset to segment ref thunks", exe.gangloadLength);
	}
	out("%-52s%u\n", "Miminum code swap area size", exe.swapArea);
#ifdef BC30
	}
	if (exe.system == OS2)
		out("\4%-22s : %s\n", "Support for long file names", yesNo(exe.otherFlags & 1));
#endif
	if (exe.system == WINDOWS && exe.windowsVersion)
		out("%-52s%x.%02X\n", "Expected Windows Version",
			exe.windowsVersion >> 8, exe.windowsVersion & 0xFF);
	out("%-40sOffset: %04lXh\tLength: %04Xh\n", "Segment Table",
		header + exe.segmentTable, exe.segments * sizeof(struct SEGMENT_ENTRY));
	out("%-40sOffset: %04lXh\tLength: %04Xh\n", "Resource Table",
		header + exe.resourceTable, exe.residentNames - exe.resourceTable);
	out("%-40sOffset: %04lXh\tLength: %04Xh\n", "Resident Names Table",
		header + exe.residentNames, exe.moduleTable - exe.residentNames);
	out("%-40sOffset: %04lXh\tLength: %04Xh\n", "Module Reference Table",
		header + exe.moduleTable, exe.importedNames - exe.moduleTable);
	out("%-40sOffset: %04lXh\tLength: %04Xh\n", "Imported Names Table",
		header + exe.importedNames, exe.entryTable - exe.importedNames);
	out("%-40sOffset: %04lXh\tLength: %04Xh\n", "Entry Table",
		header + exe.entryTable, exe.entryLength);
	out("%-40sOffset: %04lXh\tLength: %04Xh\n\n", "Nonresident Names Table",
		exe.nonresidentNames, exe.nonresidentLength);

	/* bug: longer than the names, which start at importedNames */
	IF_NO_LENGTH(exe.entryTable - exe.moduleTable)
		imported = NULL;
	else {
		if ((imported = malloc(length)) == NULL)
			abort();
		fseek(f, header + exe.importedNames, SEEK_SET);
		fread(imported, length, 1, f);
	}
	IF_NO_LENGTH(exe.importedNames - exe.moduleTable)
		modules = NULL;
	else {
		if ((modules = malloc(length + 2)) == NULL)
			abort();
		fseek(f, header + exe.moduleTable, SEEK_SET);
		fread(modules + 1, length, 1, f);
	}
	IF_NO_LENGTH(exe.nonresidentNames - exe.entryTable - header)
		entryTable = NULL;
	else {
		fseek(f, header + exe.entryTable, SEEK_SET);
		if ((entryTable = malloc(length)) == NULL)
			abort();
		fread(entryTable, length, 1, f);
	}

	fseek(f, header + exe.segmentTable, SEEK_SET);
	out("\nSegment Table" TABLE_OFFSET "\n", WHERE(header + exe.segmentTable));
	for (i = 1; i <= exe.segments; i++) {
		out(SEGMENT_TITLE, i);
		fread(&segment, sizeof segment, 1, f);
		out("\4Segment Type:   %s\t", IS_DATA(segment.type) ? "DATA" : "CODE");
#ifdef BC30
		if (segment.allocate)
			out("Alloc Size : %04Xh\n", segment.allocate);
		else
			out("Alloc Size : 10000h\n");
#else
		if (segment.allocate)
			out("Alloc Size:       %04Xh\n", segment.allocate);
		else
			out("Alloc Size:      10000h\n");
#endif
		out("\4Sector Offset:  %04Xh\t", segment.sector);
#ifdef BC30
		out("File length: ");
		if (segment.length)
			out("%04Xh\n", segment.length);
#else
		out("File length:     ");
		if (segment.length)
			out(" %04Xh\n", segment.length);
#endif
		else if (segment.sector)
			out("10000h\n");
		else
			out(" 0000h\n");
#ifdef BC30
		if (exe.system != WINDOWS) {
			out("\00480286 DPL Bits: %X\t\t", segment.dpl);
			out("Discard Priority: %02X\n", segment.priority);
		}
#else
		out("\00480286 DPL Bits: %X\t\t", segment.dpl);
		out("Discard Priority: %02X\n", segment.priority);
#endif
		out("\4Attributes: ");
#ifdef BC30
		if (segment.type & REAL_MODE && exe.system == BOSS)
			out("REALMODE  ");
#endif
		if (segment.iterated)
			out("Iterated  ");
		if (segment.movable)
			out(MOVABLE_TEXT "  ");
		if (segment.sharable)
			out("Sharable  ");
		if (segment.preloaded)
			out("Preloaded  ");
		if (segment.readOnly)
			out("%s-Only  ", segment.type ? "Read" : "Execute");
		if (segment.relocations)
			out("Relocations  ");
		if (segment.debugInfo)
			out(BIT_9_TEXT);
		if (segment.discardable)
			out("Discardable ");
		out("\n\n");
	}
	outChar('\n');

	IF_NO_LENGTH(exe.residentNames - exe.resourceTable)
		out("No Resource table present\n");
	else {
		if ((resources = malloc(length)) == NULL)
			abort();
		fseek(f, header + exe.resourceTable, SEEK_SET);
		fread(resources, length, 1, f);
		unit = 1 << *resources;
#ifdef BC30
		out("Resource Table\t\t\toffset: %04lXh\n", header + exe.resourceTable);
		outChar('\n');
		out("\4Sector size: %04Xh\n\n", unit);
#else
		out("Resource Table\t\toffset: %04lXh\n", header + exe.resourceTable);
#endif
		type = (struct RESOURCE_TYPE *)(resources + 2);
		for (;;) {
			known = 1;
			id = type->id & NUMBER;
			if (type->id == 0)
				break;
			if (type->id & BY_NUMBER)
				if (id > 15) {
					name = "Unknown";
					known = 0;
				} else
					name = resourceTypes[id];
			else
				name = pascalString(resources + type->id);
			out("\4" TYPE_FORMAT ": %s", TYPE_TEXT, name);
			if (!known)
				out(" resource #%u", type->id & NUMBER);
			outChar('\n');
			resource = (struct RESOURCE *)(type + 1);
			for (i = 0; i < type->count; i++) {
				out(RESOURCE_TITLE);
				if (resource->id & BY_NUMBER)
					out(RESOURCE_NUMBER, resource->id & NUMBER);
				else
					out("%s\t", pascalString(resources + resource->id));
#ifdef BC30
				if (exe.system != WINDOWS)
					out("Discard priority: %u", resource->priority);
				outChar('\n');
				out("\10      offset: %05lXh\tlength: %04lXh\n",
#else
				out("Discard priority: %u\n", resource->priority);
				out("\10  offset: %05lXh\tlength: %04lXh\n",
#endif
					(long)resource->offset * unit, (long)resource->length * unit);
				out(RESOURCE_ATTRIBUTES);
				if (resource->movable)
					out(MOVABLE_TEXT "\t");
				if (resource->sharable)
					out("Shareable\t");
				if (resource->preload)
					out("Preload");
				outChar('\n');
#ifdef BC30
				outChar('\n');
#endif
				resource++;
			}
			outChar('\n');
			type = (struct RESOURCE_TYPE *)resource;
		}
		farfree(resources);
	}

	length = exe.moduleTable - exe.residentNames;
	if ((names = malloc(length)) == NULL)
		abort();
	start = names;
	fseek(f, header + exe.residentNames, SEEK_SET);
	out("\nResident Name Table\t\toffset: %04lXh\n", WHERE(header + exe.residentNames));
	fread(names, length, 1, f);
	out(NAMES "Module Name: '%s'\n", pascalString(names));
	length -= *names + 3;
	names += *names + 3;
	while (length > 0 && *names) {
		out(NAMES "Name: %-20s" BEFORE_ENTRY, pascalString(names));
		length -= *names + 3;
		names += *names + 1;
		out(AT_ENTRY "Entry: %04X\n", *(unsigned *)names);
		names += 2;
	}
	farfree(start);
	out("\n\n");

	out("Module Reference Table\t\toffset: %04lXh\n", WHERE(header + exe.moduleTable));
	for (i = 1; i <= exe.modules; i++) {
		READ_WORD(module);
		out(NAMES "Module %2d: %-40s\n", i, pascalString(imported + module));
	}
	out("\n\n");

	if (imported == NULL)
		out("No Imported Names table\n\n");
	else {
		out("Imported Names Table\t\toffset: %04lXh\n", header + exe.importedNames);
		length = exe.entryTable - exe.importedNames;
		name = imported;
		while (*name == 0) {
			length--;
			name++;
		}
		out("\4%-35soffset\n", "name");
		while (length > 0) {
			out("\4%-36s%04Xh\n", pascalString(name), name - imported);
			length -= *name + 1;
			name += *name + 1;
		}
		out("\n\n");
	}

	length = exe.nonresidentNames - exe.entryTable - header;
	out("Entry Table" TABLE_OFFSET, WHERE(exe.entryTable + header));
	number = 1;
	entries = entryTable;
	if (debugSelf)
		dumpBytes(entries, length);
	while (count && length > 0) {
		count = *entries++;
		i = *entries++;
		length -= 2;
		if (count == 0)
			break;
		if (i == MOVABLE) {
			out("\2" MOVABLE_TEXT " Segment Records\t(%3d Entries)\n", count);
			movable = (struct MOVABLE_ENTRY *)entries;
			length -= count * sizeof(struct MOVABLE_ENTRY);
			for (i = 1; i <= count; i++) {
				out("\4Entry %4u:  Segment: %02Xh  Offset: %04Xh", number,
					movable->segment, movable->offset);
				if (movable->flags & ENTRY_EXPORTED)
					out("   Exported");
				if (movable->flags & ENTRY_SINGLE_DATA)
					out("   Single data");
				outChar('\n');
				number++;
				movable++;
			}
			entries = (unsigned char *)movable;
		} else if (i == 0) {
			out("\2Null Entries: %d\n", count);
			number += count;
		} else {
			out("\2Fixed Segment Records\t(%3d Entries)\tSegment: %04Xh\n", count, i);
			fixed = (struct FIXED_ENTRY *)entries;
			length -= count * sizeof(struct FIXED_ENTRY);
			for (i = 1; i <= count; i++) {
				out("\4Entry %4u: Offset: %04Xh", number, fixed->offset);
				if (fixed->flags & ENTRY_EXPORTED)
					out("   Exported");
				if (fixed->flags & ENTRY_SINGLE_DATA)
					out("   Single data");
				outChar('\n');
				number++;
				fixed++;
			}
			entries = (unsigned char *)fixed;
		}
		outChar('\n');
	}
	outChar('\n');

	length = exe.nonresidentLength;
	if (length) {
		fseek(f, exe.nonresidentNames, SEEK_SET);
		if ((nonresident = malloc(length)) == NULL)
			abort();
		start = nonresident;
		fread(nonresident, length, 1, f);
		out("Non-Resident Name Table\t\toffset: %04lXh\n", WHERE(exe.nonresidentNames));
		out(NAMES "Module Description: '%s'\n", pascalString(nonresident));
		length -= *nonresident + 3;
		nonresident += *nonresident + 3;
		while (length > 0 && *nonresident) {
			out(NAMES "Name: %-20s" BEFORE_ENTRY, pascalString(nonresident));
			length -= *nonresident + 3;
			nonresident += *nonresident + 1;
			out(AT_ENTRY "Entry: %5u\n", *(unsigned *)nonresident);
			nonresident += 2;
		}
		farfree(start);
		out("\n\n");
	}

	if (showRelocations) {
		out("Segment Relocation Records\n\n");
		fseek(f, header + exe.segmentTable, SEEK_SET);
		for (i = 1; i <= exe.segments; i++) {
			fread(&segment, sizeof segment, 1, f);
			if (segment.relocations) {
				out("\4Segment %04Xh relocations\n" RELOCATION_GAP, i);
				position = ftell(f);
				fseek(f, ((long)segment.sector << exe.alignShift) + segment.length,
					SEEK_SET);
				READ_WORD(relocations);
				out(RELOCATION_TITLE);
				for (j = 1; j <= relocations; j++) {
					fread(&relocation, sizeof relocation, 1, f);
					switch (relocation.type) {
#ifdef BC30
					case 0:
						name = "LOBYTE";
						break;
#endif
					case 2:
						name = "BASE";
						break;
					case 3:
						name = "PTR";
						break;
					case 5:
						name = "OFFS";
						break;
#ifdef BC30
					case 11:
						name = "PTR48";
						break;
					case 13:
						name = "OFFS32";
						break;
#endif
					default:
						name = "...";
					}
					out(RELOCATION_LINE, name, relocation.offset);
					switch (relocation.flags & 3) {
					case 0:
						if (relocation.to.segment != MOVABLE)
							out(ADDRESS, relocation.to.segment, relocation.target);
						else
							outEntry(relocation.target);
						break;
					case 1:
						out("%s.", pascalString(imported + modules[relocation.to.module]));
						out("%-4u", relocation.target);
						break;
					case 2:
						out("%s.", pascalString(imported + modules[relocation.to.module]));
						out("%s", pascalString(imported + relocation.target));
						break;
					case 3:
						out("os #%-4u", relocation.to.module);
						break;
					}
					if (relocation.flags & 4)
						out(" additive");
					outChar('\n');
				}
				out(RELOCATIONS "Relocations: %u\n", relocations);
				fseek(f, position, SEEK_SET);
				outChar('\n');
			}
		}
	}
	if (imported)
		farfree(imported);
	if (entryTable)
		farfree(entryTable);
	if (modules)
		farfree(modules);
}

/* prints the address of an entry of the entry table */
void outEntry(unsigned number)
{
	unsigned char *bundle;		/* count, segment, entries */
	struct MOVABLE_ENTRY *movable;
	struct FIXED_ENTRY *fixed;
	unsigned before;
	unsigned char index;

	bundle = entryTable;
	before = 0;
	while (before + *bundle < number) {
		before += *bundle;
		if (bundle[1] == MOVABLE)
			bundle += *bundle * sizeof(struct MOVABLE_ENTRY) + 2;
		else if (bundle[1])
			bundle += *bundle * sizeof(struct FIXED_ENTRY) + 2;
		else
			bundle += 2;
	}
	index = number - before - 1;
	if (bundle[1] == MOVABLE) {
		movable = (struct MOVABLE_ENTRY *)(bundle + 2);
		out(ADDRESS, movable[index].segment, movable[index].offset);
	} else {
		out("%u\t", number);
		fixed = (struct FIXED_ENTRY *)(bundle + 2);
		out(NO_ENTRY_TYPE ADDRESS, bundle[1], fixed[index].offset);
	}
}
