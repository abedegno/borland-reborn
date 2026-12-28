/* opts: -ml -O -Z -N -d -v */
/*
 * OBJDUMP.C: object files and libraries, record by record.
 */
#include <alloc.h>
#include <io.h>
#include <stdio.h>
#include <string.h>
#include "TDUMP.H"

#define WORD(p)		(*(unsigned *)(p))
#define LONG(p)		(*(long *)(p))
/* bug: no index is checked, so a file with more writes past the end of the tables */
#define ENTRIES		500
#define SEGMENTS	50

char *alignments[] = { "ABS", "BYTE", "WORD", "PARA", "PAGE", "DWORD" };
char *combinations[] = { "PRIVATE", NULL, "PUBLIC ", NULL, NULL, "STACK  ", "COMMON " };
char numericLeaf[] = "Numeric Leaf";
char none[] = "<None>";
int externNumber = 1;
int nameNumber = 1;
int segmentNumber = 1;
int typeNumber = 1;
int sourceNumber = 0;
char invalid[] = "INVALID";

char **tableOfLnames;			/* the LNAMES */
char **externNamesTable;	/* the names of EXTDEF and COMDEF */
int *segmentNames;		/* the number of each segment's name */
int pageSize;			/* of the library */
int pageMask;
char quoted[66];
char baseName[256];

void dumpComment(unsigned char *p, int length);
char *getName(unsigned char **pp);
void checkSum(int type, int length, unsigned char *p);
char *baseText(unsigned char **pp);
void iterated(unsigned char *p, int indent);
void iterated32(unsigned char *p, int indent);
void dumpFixups(unsigned char *p, int length);
int fixupDatum(unsigned char *p);
unsigned long leafNumber(unsigned char **pp);
unsigned getIndex(unsigned char **pp);
char *segmentName(int i);

void dumpObj(FILE *f)
{
	unsigned bufferSize;
	int type;
	int n;
	int align;
	int use32;
	unsigned *lines;
	int nameIndex;
	unsigned length;
	int index;
	int offset;
	int returnOffset;
	int data;
	long number;
	long size;
	long size32;
	long offset32;
	unsigned char *buffer;
	unsigned char *p;
	unsigned char *end;
	char *name;
	int library;
	char *text;
	unsigned count;
	int i;

	bufferSize = 0x2000;
	library = 0;
	buffer = malloc(bufferSize);
	tableOfLnames = calloc(ENTRIES, sizeof *tableOfLnames);
	externNamesTable = calloc(ENTRIES, sizeof *externNamesTable);
	segmentNames = calloc(SEGMENTS, sizeof *segmentNames);
	for (i = 0; i < ENTRIES; i++) {
		tableOfLnames[i] = externNamesTable[i] = none;
	}
	outChar('\n');
	for (;;) {
		number = ftell(f);
		type = getc(f);
		count = getw(f);
		if (feof(f))
			return;
		if (count > bufferSize) {
			buffer = realloc(buffer, count);
			checkMemory(buffer, "Disk Buffer");
		}
		fread(buffer, count, 1, f);
		checkSum(type, count, buffer);
		outputOn = recordWanted(type);
		out("%06lX ", number);
		count--;
		p = buffer;
		end = p + count;
		switch (type) {
		case 0x7A:
			out("BLKDEF");
			text = baseText(&p);
			out("\2%s", text);
			name = getName(&p);
			offset = WORD(p);
			p += 2;
			length = WORD(p);
			p += 2;
			out("\2Name: %s  Length: %d\n", name, length);
			index = *p;
			p++;
			if (0x80 & index) {
				n = index & 0x40;
				returnOffset = WORD(p);
				p += 2;
				out("%s Procedure Return [BP+%d]", n ? "Far " : "Near", returnOffset);
			} else
				out("Block");
			if (p < end) {
				index = getIndex(&p);
				out("\4Type: %02X\n", index);
			} else
				outChar('\n');
			break;
		case 0x7C:
			out("BLKEND\n");
			break;
		case 0xB0:
			out("COMDEF\n");
			while (p < end) {
				name = getName(&p);
				out("\4Name: %2d: %-20s", externNumber, name);
				externNamesTable[externNumber] = strdup(name);
				externNumber++;
				index = getIndex(&p);
				if (index)
					out("\2Type: %02X", index);
				number = *p;
				p++;
				if (number != 0x61) {
					size = leafNumber(&p);
					if (number == 0x62)
						out("\2NEAR");
					else
						out("\2virtual(%s)", tableOfLnames[segmentNames[number]]);
					out(" Length: %04lx bytes\n", size);
				} else {
					number = leafNumber(&p);
					size = leafNumber(&p);
					out("\2FAR  Elements: %04lx  Length: %04lx bytes\n", number, size);
				}
			}
			break;
		case 0x88:
			dumpComment(buffer, count);
			break;
		case 0x7E:
			out("DEBSYM  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case 0x78:
			out("ENDREC  End of %s\n", *p ? "Block" : "Overlay");
			break;
		case 0x8C:
			i = 0;
			while (p < end) {
				name = getName(&p);
				index = getIndex(&p);
				if (i++)
					out("\7");
				out("EXTDEF %-2d: %-20s  Type: %-3d\n", externNumber, name, index);
				externNamesTable[externNumber] = strdup(name);
				externNumber++;
			}
			break;
		case 0x9C:
		case 0x9D:
			if (type == 0x9D)
				out("FIXU32\n");
			else
				out("FIXUPP\n");
			dumpFixups(buffer, count);
			break;
		case 0x9A:
			i = getIndex(&p);
			out("GRPDEF  Group: %s\n", tableOfLnames[i]);
			while (p < end) {
				p++;
				i = getIndex(&p);
				n = segmentNames[i];
				out("\4Segment: %-15s\n", tableOfLnames[n]);
			}
			break;
		case 0xA0:
		case 0xA1:
			n = getIndex(&p);
			if (type == 0xA1) {
				out("LEDA32");
				count -= (n > 0x7F ? 1 : 0) + 5;
			} else {
				out("LEDATA");
				count -= (n > 0x7F ? 1 : 0) + 3;
			}
			out("  Segment: %-15s", segmentName(n));
			if (type == 0xA1) {
				out("  Offset: %08lX  Length: %04X\n", LONG(p), count);
				dumpBytes(buffer + (n > 0x7F ? 1 : 0) + 5, count);
			} else {
				out("  Offset: %04X  Length: %04X\n", WORD(p), count);
				dumpBytes(buffer + (n > 0x7F ? 1 : 0) + 3, count);
			}
			break;
		case 0x82:
			lines = (unsigned *)p;
			out("LHEADR  Module Count: %4d.", *lines++);
			out("\2Names @ Block: %4d.", *lines++);
			out("\2Offset: %4d.\n", *lines);
			break;
		case 0xAA:
			out("LIBDIC  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case 0xA4:
			out("LIBHED  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case 0xA8:
			out("LIBLOC  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case 0xA6:
			out("LIBNAM  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case 0xA2:
		case 0xA3:
			if (type == 0xA3)
				out("LIDA32");
			else
				out("LIDATA");
			n = getIndex(&p);
			count -= (n > 0x7F ? 1 : 0) + 3;
			out("  Segment: %-15s", segmentName(n));
			if (type == 0xA3) {
				out("Offset: %08lX\n", LONG(p));
				iterated32(p + 4, 0);
			} else {
				out("Offset: %04X\n", WORD(p));
				iterated(p + 2, 0);
			}
			break;
		case 0x94:
		case 0x95:
			if (type == 0x95)
				out("LINN32%s\n", baseText(&p));
			else
				out("LINNUM%s\n", baseText(&p));
			lines = (unsigned *)p;
			i = 0;
			count = (count - 2) / 4;	/* bug: 6 for type 95h */
			while (count--) {
				if (type == 0x95) {
					/* bug: takes the offset for a pointer to it, and a record of 6
					   bytes for one of 8 */
					out("\4%4d:%08lXh", lines[0], *(long *)lines[1]);
					lines += 4;
				} else {
					out("\4%4d:%04Xh", lines[0], lines[1]);
					lines += 2;
				}
				i++;
				if (i % 5 == 0 && count)
					outChar('\n');
			}
			outChar('\n');
			break;
		case 0x96:
			out("LNAMES\n");
			while (p < end) {
				text = pascalString(p);
				out("\4Name %2d: '%s'\n", nameNumber, text);
				tableOfLnames[nameNumber] = strdup(text);
				nameNumber++;
				p += strlen(text) + 1;
			}
			break;
		case 0x92:
			out("LOCSYM  %s\n", baseText(&p));
			while (p < end) {
				out("\4Name: %-20s", getName(&p));
				out("\2Offset: %04X", WORD(p));
				p += 2;
				out("\2Type: %02x\n", getIndex(&p));
			}
			break;
		case 0x8A:
		case 0x8B:
			if (type == 0x8B)
				out("MODE32  ");
			else
				out("MODEND  ");
			data = *p;
			p++;
			if (!(data & 0xC0))
				outChar('\n');
			else {
				out("(Main Module) ");
				if (data & 1) {
					p += fixupDatum(p);
					outChar('\n');
				} else {
					nameIndex = WORD(p);
					if (type == 0x8B)
						out("Starting Address: %04X:%08lX\n", nameIndex, LONG(p + 2));
					else
						out("Starting Address: %04X:%04X\n", nameIndex, WORD(p + 2));
				}
			}
			if (library) {
				out("\n===============\n\n");
				number = ftell(f);
				size = number & pageMask;
				if (size)
					number += pageSize - size;
				fseek(f, number, SEEK_SET);
				externNumber = nameNumber = segmentNumber = typeNumber = 1;
			}
			break;
		case 0xF0:
			library = 1;
			pageSize = count + 4;
			pageMask = count + 3;
			size = LONG(buffer);
			i = WORD(buffer + 4);
			out("MSLIBR  Index begins at file offset %lx. Index is %d blocks.\n",
				size, i);
			if (pageSize != 16)
				out("\4Library Page size is %d bytes.\n", pageSize);
			outChar('\n');
			break;
		case 0xF1:
			out("MSLEND\n");
			if (library)
				return;
			break;
		case 0x76:
			out("OVLDEF  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case 0x84:
			out("PEDATA  Frame: %04X", WORD(p));
			p += 2;
			out("  Offset: %02X\n", *p++);
			dumpBytes(p, count - 3);
			break;
		case 0x86:
			out("PIDATA  Frame: %04X", WORD(p));
			p += 2;
			out("  Offset: %02X\n", *p++);
			iterated(p, 0);
			break;
		case 0xB6:
			out("LPUBDF");
			goto publics;
		case 0x90:
		case 0x91:
			if (type == 0x91)
				out("PUBD32");
			else
				out("PUBDEF");
		publics:
			text = baseText(&p);
			i = 0;
			while (p < end) {
				if (i)
					out("\7PUBDEF");
				name = getName(&p);
				if (type == 0x91) {
					offset32 = LONG(p);
					p += 4;
				} else {
					offset = WORD(p);
					p += 2;
				}
				index = getIndex(&p);
				out("\2%-20s  %s:", name, text);
				if (type == 0x91)
					out("%08lX", offset32);
				else
					out("%04X", offset);
				if (index)
					out("\tType: %-3d", index);
				outChar('\n');
				i = 1;
			}
			break;
		case 0x72:
			out("REDATA  %s", baseText(&p));
			out("\2Offset: %s\n", WORD(p));	/* bug: a number is meant */
			p += 2;
			dumpBytes(p, end - p);
			break;
		case 0x70:
			out("REGINT  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case 0x6E:
			out("RHEADR  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case 0x74:
			out("RIDATA  %s", baseText(&p));
			out("Offset: %04X\n", WORD(p));
			iterated(p + 2, 0);
			break;
		case 0x98:
		case 0x99:
			align = *p >> 5 & 7;
			n = *p >> 2 & 7;
			i = *p >> 1 & 1;
			use32 = *p & 1;
			p++;
			if (type == 0x99) {
				size32 = LONG(p);
				p += 4;
			} else {
				count = WORD(p);
				p += 2;
			}
			nameIndex = getIndex(&p);
			if (type == 0x99)
				out("SEGD32");
			else
				out("SEGDEF");
			out(" %-2d: %-15s %-5s %s", segmentNumber, tableOfLnames[nameIndex],
				alignments[align], combinations[n]);
			if (use32)
				out("  USE32");
			n = getIndex(&p);
			text = tableOfLnames[n];
			if (*text)
				out(" Class '%s'\t", text);
			else
				out(" \t\t");
			n = getIndex(&p);
			text = tableOfLnames[n];
			if (*text && text != none)
				out(" Overlay: '%s'\t", text);
			if (type == 0x99)
				out(" %s %08lx\n", align ? "Length:" : "At:    ",
					i ? 0x10000L : size32);
			else
				out(" %s %04lx\n", align ? "Length:" : "At:    ",
					i ? 0x10000L : count);
			segmentNames[segmentNumber] = nameIndex;
			segmentNumber++;
			break;
		case 0x80:
			out("THEADR  %s\n", pascalString(p));
			break;
		case 0x8E:
			out("TYPDEF %-2d: ", typeNumber++);
			text = pascalString(p);
			p += strlen(text) + 1;
			if (*text)
				out(" Name: '%s'", text);
			outChar('\n');
			i = 0;
			while (p < end) {
				if (i++ % 8 == 0)
					out("\4Flags: %02X\n", *p++);
				if (*p < 0x80)
					out("\4%s: %04X\n", numericLeaf, *p++);
				else
					switch (*p++) {
					case 0x80:
						out("\4NIL Leaf\n");
						break;
					case 0x81:
						out("\4%s: %04X\n", numericLeaf, WORD(p));
						p += 2;
						break;
					case 0x82:
						text = pascalString(p);
						out("\4String Leaf:  %s\n", text);
						p += strlen(text) + 1;
						break;
					case 0x83:
						out("\4Index Leaf:   %04X\n", WORD(p));
						p += 2;
						break;
					case 0x84:
						n = *p;
						p++;
						out("\4%s: %02X%04X\n", numericLeaf, n, WORD(p));
						p += 2;
						break;
					case 0x85:
						out("\4Repeat Leaf:\n");
						break;
					case 0x86:
						out("\4Signed %s: %d.\n", numericLeaf, *p++);
						break;
					case 0x87:
						out("\4Signed %s: %d.\n", numericLeaf, WORD(p));
						p += 2;
						break;
					case 0x88:
						out("\4Signed %s: %ld\n", numericLeaf, LONG(p));
						p += 4;
						break;
					}
			}
			break;
		default:
			out("Warning: Unknown record type %02X\n", type);
			dumpBytes(buffer, count);
		}
	}
}

/* the name at *pp, in quotes */
char *getName(unsigned char **pp)
{
	char *to;
	unsigned char *from;
	unsigned char n;
	char text[64];

	to = text;
	from = *pp;
	n = *from++;
	if (n > 63)
		n = 63;
	while (n--)
		*to++ = *from++;
	*to = 0;
	if (demangle)
		unmangle(text, quoted + 1, 64, NULL, NULL, 1);
	else
		strncpy(quoted + 1, text, 64);
	quoted[0] = '\'';
	n = strlen(quoted);
	quoted[n] = '\'';
	quoted[n + 1] = 0;
	*pp = from;
	return quoted;
}

void dumpComment(unsigned char *p, int length)
{
	unsigned char class;
	unsigned char *end;
	char *text;
	int n;
	int kind;
	int parent;
	int flags;

	class = p[1];
	end = p + length;
	out("COMENT  Purge: %s, List: %s, Class: %-3d (0%02Xh)\n",
		yesNo(!(*p & 0x80)), yesNo(!(*p & 0x40)), class, class);
	p += 2;
	length -= 2;
	if (verbose) {
		dumpBytes(p, length);
		return;
	}
	switch (class) {
	case 0x00:
		dumpBytes(p, length);
		break;
	case 0x81:
		p[length] = 0;
		out("\4Default Library: %s\n", p);
		break;
	case 0x9C:
		out("\4DOS Version: %d\n", WORD(p));
		break;
	case 0x9D:
		out("\4Compiler Options -\n");
		n = (*p - '0') * 100 + 86;
		out("\6Code Generation: 80%d Processor\n", n);
		out("\6Memory Model:    %c\n", p[1]);
		break;
	case 0x9E:
		out("\4Forced Segment Ordering Flag.\n");
		break;
	case 0x9F:
		p[length] = 0;
		out("\4Default Library: '%s'\n", p);
		break;
	case 0xA0:
		out("\4Dynamic Link ");
		kind = *p;
		if (kind == 1) {
			out("Import\n");
			flags = p[1];
			out("\6Imported by: %s\n", flags ? "ordinal" : "name");
			out("\6Internal Name: %s\n", pascalString(p + 2));
			p += p[2] + 3;
			out("\6Module Name: %s\n", pascalString(p));
			p += *p + 1;
			if (flags)
				out("\6ordinal: %u\n", WORD(p));
			else if (*p)
				out("\6Imported name: %s\n", pascalString(p));
		} else if (kind == 2) {
			out("Export\n");
			flags = p[1];
			out("\6Exported by: %s\n", flags & 0x80 ? "ordinal" : "name");
			out("\6Exported Name: %s\n", pascalString(p + 2));
			p += p[2] + 3;
			if (*p)
				out("\6Internal Name: %s\n", pascalString(p));
			p += *p + 1;
			if (flags & 0x80)
				out("\6Name Index:  %04x\n", WORD(p));
		}
		break;
	case 0xA1:
		out("\4Object Module Extensions Present.\n");
		break;
	case 0xA2:
		out("\4Linker - Pass Two Marker.\n");
		break;
	case 0xE0:
		out("\4External Symbol Type Index: %02X\n", *p);
		break;
	case 0xE1:
		out("\4Public Symbol Type: %02X", *p++);
		if (*p & 8)
			out("\4Function Return Offset: %02X bytes", (*p >> 4) * 2);
		outChar('\n');
		break;
	case 0xE2:
		out("\4Struct Member Record\n");
		while (p < end) {
			flags = *p++;
			if (flags == 0x40 || flags == 0xC0) {
				out("\6New Offset: %06lx", LONG(p));
				p += 4;
			} else {
				if ((flags & 0x60) == 0x60)
					out("\6Static data member:    ");
				else if ((flags & 0x50) == 0x50)
					out("\6Static member func:    ");
				else if ((flags & 0x48) == 0x48) {
					if (flags & 4)
						out("\6Virtual ");
					else
						out("\6        ");
					switch (flags & 3) {
					case 0:
						out("Member  Function:\t");
						break;
					case 1:
						out("Destructor:\t");
						break;
					case 2:
						out("Constructor:\t");
						break;
					case 3:
						out("Conversion:\t");
						break;
					}
				} else
					out("\6Name:             ");
				out("%-15s", pascalString(p));
				p += *p + 1;
				out("\2Type: %02X", getIndex(&p));
				if (flags & 0x3F && !(flags & 0x40))
					out("\2BitField Width: %2d.", flags & 0x3F);
			}
			outChar('\n');
		}
		break;
	case 0xE3:
		out("\4Type Definition\n");
		out("\6Index: %2X", getIndex(&p));
		if (*p)
			out("\2Name: %-20s", pascalString(p));
		p += *p + 1;
		out("\2Size: %-3d", WORD(p));
		out("\2TID: %02X\n", p[2]);
		break;
	case 0xE4:
		out("\4ENUM Member List\n");
		while (p < end) {
			flags = *p++;
			out("\6Name: %-25s", pascalString(p));
			p += *p + 1;
			out("\2Value: %04X\n", WORD(p));
			p += 2;
			if (flags)
				out("\6End of ENUM List.\n");
		}
		break;
	case 0xE5: {
		int segment, offset;

		segment = getIndex(&p);
		offset = WORD(p);
		out("\4Begin Scope   Segment: %04x  Offset: %04X\n", segment, offset);
		break;
	}
	case 0xE6:
		out("\4Local Definitions\n");
		while (p < end) {
			out("\6Name: %-20s", pascalString(p));
			p += *p + 1;
			out("\2Type: %02X", getIndex(&p));
			n = *p++;
			out("\2Class: %3d", n & 7);
			switch (n & 7) {
			case 0:
			case 1:
				out("\2Index: %04X", WORD(p));
				p += 2;
				out("\2Word: %04X", WORD(p));
				p += 2;
				break;
			case 2:
			case 3:
				out("\2BP: %04X", WORD(p));
				p += 2;
				break;
			case 4:
				out("\2Reg: %02X", *p++);
				break;
			case 5:
				out("\2Value: %06ld", LONG(p));
				p += 4;
				break;
			case 6:
			case 7:
				break;
			default:
				out("\2Word: %04X", WORD(p));
				p += 2;
			}
			outChar('\n');
		}
		break;
	case 0xE7:
		out("\4End of scope - Offset: %04X\n", WORD(p));
		break;
	case 0xE8:
		n = *p++;
		if (n)
			out("\4Source File %d: [continued]\n", n);
		else {
			text = pascalString(p);
			p += *p + 1;
			out("\4Source File %d: %-20s  %s\n", ++sourceNumber, text,
				timeText((struct ftime *)p));
		}
		break;
	case 0xE9:
		if (length) {
			text = pascalString(p + 4);
			out("\4Dependency File: %-20s  %s\n", text,
				timeText((struct ftime *)p));
		} else
			out("\4End of Dependency List\n");
		break;
	case 0xEA:
		out("\4Compiler Parameters\n");
		out("\6Source Language:     %s\n", languages[*p]);
		out("\6Leading Underscores: %s\n", yesNo(p[1] & 8));
		out("\6Memory Model:        %s\n", memoryModels[p[1] & 7]);
		break;
	case 0xEB:
		out("\4Extern Symbol Matched type\n");
		out("\6Name: %-20s  Type:", pascalString(p));
		p += *p + 1;
		while (p < end)
			out(" %02X", *p++);
		outChar('\n');
		break;
	case 0xEC:
		out("\4Public Symbol Matched Type\n");
		out("\6Name: %-20s  Type:", pascalString(p));
		p += *p + 1;
		while (p < end)
			out(" %02X", *p++);
		outChar('\n');
		break;
	case 0xED:
		if (*p++ == 0) {
			int count;

			out("\4Class Description:\n");
			out("\6Class Index:   %-5u Virtual Offset: %-5u    Info: %02x\n",
				*p, WORD(p + 1), p[3]);
			p += 4;
			out("\6Parent Indices(%d): ", count = *p++);
			if (count == 0)
				outChar('\n');
			while (count--) {
				parent = WORD(p);
				p += 2;
				out(" %-5u %s\n", parent & 0x7FFF, parent & 0x8000 ? "(Virtual)" : "");
			}
		} else {
			int count;

			out("\4Overload Decription:\n");
			count = *p++;
			while (count--) {
				out("\6File index:  %-5u  ", *p++);
				out("Line Number: %-5u\n", *((unsigned *)p)++);
				out("\6Line Offset: %-5u  ", *p++);
				out("Name called: %s\n", pascalString(p));
				p += *p + 1;
			}
		}
		break;
	case 0xF5:
		out("\4Begin Long Scope  Index: %d  Offset: %08lx\n", *p, LONG(p + 1));
		break;
	case 0xF6:
		out("\4Large Offset Local Def\n");
		dumpBytes(p, length);
		break;
	case 0xF7:
		out("\4Large End of scope\n");
		dumpBytes(p, length);
		break;
	case 0xF8:
		out("\4Member function\n");
		out("\6Name: %-20s\n", pascalString(p));
		p += *p + 1;
		break;
	default:
		dumpBytes(p, length);
	}
}

void checkSum(int type, int length, unsigned char *p)
{
	unsigned char sum;

	sum = 0;
	if (!checkCrc || type == 0xF1 || type == 0xF0)
		return;
	_DX = length;
	sum += _DH;
	sum += _DL;
	sum += type;
	while (length--)
		sum += *p++;
	if (!sum)
		return;
	out("\n*** Bad CRC in The Following Record (%02X)***\n\n", sum);
}

/* the group and segment, or the frame, at *pp */
char *baseText(unsigned char **pp)
{
	unsigned char *p;
	int segment;
	int group;

	p = *pp;
	group = getIndex(&p);
	segment = getIndex(&p);
	baseName[0] = baseName[1] = ' ';
	if (group == 0 && segment == 0) {
		sprintf(baseName + 2, "Frame:   [%04X]", WORD(p));
		p += 2;
	}
	if (group)
		if (verbose)
			sprintf(baseName + 2, "Group:   [%02X]", group);
		else
			sprintf(baseName + 2, "Group:   %s", tableOfLnames[group]);
	if (segment)
		if (verbose)
			sprintf(baseName + 2, "Segment: [%02X]", segment);
		else
			sprintf(baseName + 2, "Segment: %s", segmentName(segment));
	*pp = p;
	return baseName;
}

struct BLOCK {
	unsigned repeat;
	unsigned blocks;
	unsigned char data[1];
};

struct BLOCK32 {
	unsigned repeat;
	long blocks;
	unsigned char data[1];
};

/* the first iterated data block of a LIDATA record.
   bug: of blocks inside a block, only the first is shown. The caller's indent is not used. */
void iterated(unsigned char *p, int indent)
{
	unsigned char *data;
	int n;

	out("\4Repeat %5u. time%s", ((struct BLOCK *)p)->repeat, ((struct BLOCK *)p)->repeat > 1 ? "s, " : ",  ");
	if (((struct BLOCK *)p)->blocks) {
		out("%5u. Blocks\n", ((struct BLOCK *)p)->blocks);
		iterated(((struct BLOCK *)p)->data, indent + 2);
	} else {
		data = ((struct BLOCK *)p)->data;
		n = *data++;
		out("%5u. Bytes\n", n);
		dumpBytes(data, n);
	}
}

void iterated32(unsigned char *p, int indent)
{
	unsigned char *data;
	int n;

	out("\4Repeat %5u. time%s", ((struct BLOCK32 *)p)->repeat, ((struct BLOCK32 *)p)->repeat > 1 ? "s, " : ",  ");
	if (((struct BLOCK32 *)p)->blocks) {
		out("%5lu. Blocks\n", ((struct BLOCK32 *)p)->blocks);
		iterated(((struct BLOCK32 *)p)->data, indent + 2);
	} else {
		data = ((struct BLOCK32 *)p)->data;
		n = *data++;
		out("%5u. Bytes\n", n);
		dumpBytes(data, n);
	}
}

char *locations[] = {
	"LoByte", "Offset", "Base", "Pointer", "HiByte", "CodeOffset", invalid, invalid
};
char *frames[] = {
	"SI[%d] ", "GI[%d] ", "EI[%d] ", "FI[%d] ", "LOC   ", "TARGET"
};
char *targets[] = {
	"SI[%d]", "GI[%d]", "EI[%d]", "FI[%d]", "LOC  ", "GI[%d]", "EI[%d]", "FI[%d]"
};
char thread[] = "THD %-2d";

struct THREAD {
	unsigned number:2;
	unsigned method:3;
	unsigned:1;
	unsigned isFrame:1;
	unsigned isFixup:1;
};

void dumpFixups(unsigned char *p, int length)
{
	struct THREAD *start;
	int low;
	int location;
	unsigned char *end;
	unsigned high;
	unsigned offset;

	end = p + length;
	if (debugSelf)
		dumpBytes(p, length);
	while (p < end) {
		if (*p & 0x80) {
			high = *p++;
			low = *p++;
			offset = (high << 8) + low & 0x3FF;
			out("\4FixUp: %03x", offset);
			out("\2Mode: %s", 0x40 & high ? "Seg " : "Self");
			location = high >> 2 & 7;
			out(" Loc: %-10s", locations[location]);
			p += fixupDatum(p);
		} else {
			start = (struct THREAD *)p;
			out("\4Thread:%s[%d] =  ", start->isFrame ? "  Frame" : " Target",
				start->number);
			p++;
			offset = getIndex(&p);
			if (offset >= 0x4000) {
				out("V");
				offset -= 0x4000;
				start->method = 2;
			}
			out(targets[start->method], offset);
		}
		outChar('\n');
	}
}

/* prints the frame and target; returns the length of the fix data */
int fixupDatum(unsigned char *p)
{
	unsigned frame;
	unsigned target;
	unsigned char *start;
	unsigned index;
	unsigned flags;

	index = 0;
	start = p;
	flags = *p++;
	target = flags & 3;
	frame = (flags & 0x70) >> 4;
	out("\2Frame: ");
	if (flags & 0x80)
		out(thread, frame);
	else {
		if (frame < 4)
			index = getIndex(&p);
		if (index >= 0x4000) {
			out("V");
			index -= 0x4000;
			frame = 2;
		}
		out(frames[frame], index);
	}
	if (index < 100)
		outChar(' ');
	if (index < 10)
		outChar(' ');
	out("Target: ");
	if (flags & 8)
		out(thread, target);
	else {
		index = getIndex(&p);
		if (index >= 0x4000) {
			out("V");
			index -= 0x4000;
			target = 2;
		}
		out(targets[target], index);
	}
	if (!(flags & 4)) {
		out(", %04Xh", WORD(p));
		p += 2;
	}
	return p - start;
}

/* the numeric leaf at *pp */
unsigned long leafNumber(unsigned char **pp)
{
	unsigned long n;
	unsigned char *p;
	unsigned char leaf;

	p = *pp;
	leaf = *p++;
	if (leaf < 0x81) {
		n = leaf;
		*pp = p;
		return n;
	} else if (leaf == 0x81) {
		n = WORD(p);
		*pp = p + 2;
		return n;
	} else if (leaf == 0x84) {
		n = WORD(p);
		p += 2;
		n += (long)*p++ << 16;
		*pp = p;
		return n;
	} else if (leaf == 0x88) {
		n = LONG(p);
		*pp = p + 4;
		return n;
	} else
		return 0;
}

/* the index of one or two bytes at *pp */
unsigned getIndex(unsigned char **pp)
{
	unsigned char *p;
	int i;

	p = *pp;
	i = *p++;
	if (i & 0x80) {
		i = (i & 0x7F) << 8;
		i += *p++;
	}
	*pp = p;
	return i;
}

char *segmentName(int i)
{
	if (i >= 0x4000)
		return externNamesTable[i - 0x4000];
	return tableOfLnames[segmentNames[i]];
}
