/* opts: -ml -O -Z -N -d -v */
/*
 * The symbol table of Microsoft's CodeView debugger (the NB00 format).
 */
#include <alloc.h>
#include <io.h>
#include <stdio.h>
#include <string.h>
#include "TDUMP.H"

#define WORD(p)		(*(unsigned *)(p))
#define LONG(p)		(*(long *)(p))
#define PRIMITIVE	0x200		/* type numbers below this are built in */

struct DIRECTORY {
	char kind;
	char unused;
	int module;
	long offset;			/* from the start of the table */
	int length;
};

struct MODULE {
	unsigned offset;
	unsigned segment;
	long length;
	unsigned unused[2];
	char name[1];			/* with a length byte, as all names here */
};

struct PUBLIC {
	unsigned offset;
	unsigned segment;
	int type;
	char length;
	char name[1];
};

struct PROCEDURE {
	unsigned offset;
	unsigned segment;
	unsigned length;
	unsigned bodyStart;
	unsigned bodyEnd;
	unsigned type;
	char unused;
	char nameLength;
	char name[1];
};

char *tables[] = {
	"Modules", "Publics", "Types", "Symbols (Locals/Scopes)", "Source Lines",
	"Library", "Unknown 2", "Compacted types", "Source line segment indexed"
};

char readBuffer[40];
char nameText[40];
char typeText[80];

char *getText(char *p);
char *typeName(int type);
void dumpType(int kind, int index, unsigned char *p, int length);
long getSize(unsigned char **pp);
void dumpLeaves(unsigned char *p, int length);

void dumpCodeView(FILE *f)
{
	struct DIRECTORY *directory;
	struct MODULE *module;
	struct PUBLIC *public;
	struct PROCEDURE *procedure;
	unsigned char *data;
	unsigned char *p;
	unsigned char *end;
	char *name;
	int i;
	int n;
	int index;
	int entries;
	unsigned segment;
	unsigned offset;
	unsigned line;
	unsigned size;
	int indent;
	long directoryAt;
	long start;
	char buffer[80];
	int length;
	int type;

	out("Microsoft CodeView Symbol Table Present:\n\n");
	start = ftell(f);
	fread(buffer, 8, 1, f);
	directoryAt = LONG(buffer + 4);
	fseek(f, directoryAt + start, SEEK_SET);
	entries = getw(f);
	directory = calloc(sizeof *directory, entries);
	fread(directory, sizeof *directory, entries, f);
	for (i = 0; i < entries; i++) {
		n = directory[i].kind - 1;
		out("Module #%-2d : ", directory[i].module);
		fseek(f, directory[i].offset + start, SEEK_SET);
		length = directory[i].length;
		data = malloc(length);
		fread(data, length, 1, f);
		p = data;
		end = data + length;
		switch (directory[i].kind - 1) {
		case 0:
			module = (struct MODULE *)p;
			name = getText(module->name);
			out("Object File: %s   Base: %04X:%04X   Length: %04X\n", name,
				module->segment, module->offset, module->length);
			break;
		case 1:
			out("%s Table\n", tables[n]);
			while (p < end) {
				public = (struct PUBLIC *)p;
				strncpy(buffer, public->name, public->length);
				buffer[public->length] = 0;
				out("\2%04X:%04X  %-20s  %s\n", public->segment, public->offset,
					buffer, typeName(public->type));
				p += sizeof(struct PUBLIC) + public->length - 1;
			}
			break;
		case 2:
			out("%s Table\n", tables[n]);
			index = 0;
			while (p < end) {
				p++;
				length = WORD(p);
				p += 2;
				type = *p++;
				dumpType(type, index++, p, length - 1);
				p += length - 1;
			}
			break;
		case 3:
			out("%s Table\n", tables[n]);
			indent = 4;
			while (p < end) {
				length = *p++ - 1;
				type = *p++;
				out("%*s", indent, " ");
				switch (type) {
				case 0:
					offset = WORD(p);
					p += 2;
					size = WORD(p);
					p += 2;
					out("Block start  Offset: %04X  Size: %d\n", offset, size);
					indent += 2;
					break;
				case 1:
					procedure = (struct PROCEDURE *)p;
					strncpy(buffer, procedure->name, procedure->nameLength);
					buffer[procedure->nameLength] = 0;
					out("Procedure start   Offset: %04X:%04X   %s\n",
						procedure->segment, procedure->offset, buffer);
					out("\4Size = Total: %04X  Prologue: %04X  Body: %04X\n",
						procedure->length, procedure->bodyStart, procedure->bodyEnd);
					p += sizeof(struct PROCEDURE) + procedure->nameLength - 1;
					indent += 2;
					break;
				case 2:
					out("End record\n");
					indent -= 2;
					break;
				case 3:
					out("Unused record\n");
					p += length;
					break;
				case 4:
					offset = WORD(p);
					p += 2;
					type = WORD(p);
					p += 2;
					name = getText(p);
					out("BP relative symbol [BP%-3d] %-20s %s\n", offset,
						typeName(type), name);
					p += strlen(name) + 1;
					break;
				case 5:
					offset = WORD(p);
					p += 2;
					segment = WORD(p);
					p += 2;
					type = WORD(p);
					p += 2;
					name = getText(p);
					out("Local (data) symbol   %04X:%04X   %-20s %s\n", segment,
						offset, typeName(type), name);
					p += strlen(name) + 1;
					break;
				case 6:
				case 7:
				case 8:
				case 9:
				case 10:
					out("Unused record\n");
					p += length;
					break;
				case 11:
					offset = WORD(p);
					p += 2;
					type = *p++;
					name = getText(p);
					out("Code label  Offset %04X  (%02X)  %s\n", offset, type, name);
					p += strlen(name) + 1;
					break;
				case 12:
					out("With start\n");
					p += length;
					break;
				case 13:
					type = WORD(p);
					p += 2;
					offset = *p++;
					name = getText(p);
					out("Register Symbol  %s %-20s %s\n", offset == 14 ? "SI" : "DI",
						typeName(type), name);
					p += strlen(name) + 1;
					break;
				case 14:
					out("Constant symbol\n");
					p += length;
					break;
				case 15:
					out("FORTRAN entry\n");
					p += length;
					break;
				case 16:
					out("SKIP record\n");
					p += length;
					break;
				case 17:
					out("Change default segment to segment %d\n", WORD(p));
					p += length;
					break;
				default:
					out("Unknown record\n");
					p += length;
				}
			}
			break;
		case 4:
			out("%s Table\n", tables[n]);
			while (p < end) {
				name = getText(p);
				p += strlen(name) + 1;
				out("\2Module Name: %s\n", name);
				n = WORD(p);
				p += 2;
				while (n--) {
					line = WORD(p);
					p += 2;
					offset = WORD(p);
					p += 2;
					out("\4Line #%-4d    Offset: %04X\n", line, offset);
				}
			}
			break;
		case 5:
			out("%s Table\n", tables[n]);
			type = *p++;
			while (p < end) {
				name = getText(p);
				out("\2Library: %s\n", name);
				p += strlen(name) + 1;
			}
			break;
		case 6:
			out("%s Table\n", tables[n]);
			dumpBytes(p, length);
			break;
		case 7:
			out("%s Table\n", tables[n]);
			while (p < end) {
				p++;
				length = WORD(p);
				p += 2;
				type = *p++;
				out("\2Record type: %02X  Length: %d\n", type, length);
				p += length - 1;
			}
			break;
		case 8:
			out("%s Table\n", tables[n]);
			while (p < end) {
				name = getText(p);
				p += strlen(name) + 1;
				index = WORD(p);
				p += 2;
				out("\2Module Name: %s  Segment index: %d\n", name, index);
				n = WORD(p);
				p += 2;
				while (n--) {
					line = WORD(p);
					p += 2;
					offset = WORD(p);
					p += 2;
					out("\4Line #%-4d    Offset: %04X\n", line, offset);
				}
			}
			break;
		}
		farfree(data);
		out("\n");
	}
}

/* reads a name with its length byte */
char *readName(FILE *f)
{
	char *to;
	int n;

	to = readBuffer;
	n = getc(f);
	while (n--)
		*to++ = getc(f);
	*to = 0;
	return readBuffer;
}

/* the name with a length byte at p */
char *getText(char *p)
{
	char *to;
	char *from;
	int n;

	to = nameText;
	from = p;
	n = *from++;
	while (n--)
		*to++ = *from++;
	*to = 0;
	return nameText;
}

char *primitives[] = {
	"char", "int", "long", "?0x83",
	"unsigned char", "unsigned int", "unsigned long", "?0x87",
	"float", "double", "REAL80", "?0x8b",
	"Complex*4", "Complex*8", "CPLX80", "?0x8f"
};
char *pointers[] = { "far pointer ", "near pointer ", "hugh pointer " };

char *typeName(int type)
{
	int n;

	typeText[0] = 0;
	if (type < PRIMITIVE) {
		sprintf(typeText, "Type: ");
		if ((n = (type & 0x70) >> 4) != 0)
			strcat(typeText, pointers[n - 1]);
		n = type & 0xF;
		strcat(typeText, primitives[n]);
	} else
		sprintf(typeText, "Type Index: %04X", type - PRIMITIVE);
	return typeText;
}

void dumpType(int kind, int index, unsigned char *p, int length)
{
	unsigned char *end;
	long size;

	end = p + length;
	if (kind == 0x80)
		return;
	out("\2Type Index: %04X  ", index);
	switch (kind) {
	case 0x5C:
		out("Bitfield: %02X bits  Shift Count: %02X\n", p[0], p[2]);
		break;
	case 0x5D:
		out("Typedef: %02X %s\n", p[0], getText(p + 1));
		dumpLeaves(p, length);
		break;
	case 0x72:
		out("PROC:  %02X  %02X\n", p[0], p[1]);
		dumpLeaves(p, length);
		break;
	case 0x75:
		out("Function  ");
		dumpLeaves(p, length);
		break;
	case 0x78:
		out("Array:\n");
		dumpLeaves(p, length);
		break;
	case 0x79:
		size = getSize(&p);
		out("Struct/Union  Fields: %3d  Length: %lx bits (%ld. Bytes)\n", *p++, size,
			size / 8);
		length = end - p - 1;
		dumpLeaves(p, length);
		break;
	case 0x7A:
		out("Pointer:\n");
		dumpLeaves(p, length);
		break;
	case 0x7B:
		out("ENUM List\n");
		dumpLeaves(p, length);
		break;
	case 0x7F:
		out("Structure or ENUM Member ");
		out(*p == 0x82 ? "Names\n" : "Fields\n");
		dumpLeaves(p, length);
		break;
	case 0x80:
		out("Void reference\n");
		dumpLeaves(p, length);
		break;
	default:
		out("Unknown type\n");
		dumpBytes(p, length);
	}
}

/* the number at *pp; -1 if it is none */
long getSize(unsigned char **pp)
{
	unsigned char *p;
	long n;

	p = *pp;
	if (*p < 0x80) {
		n = *p++;
		*pp = p;
		return n;
	} else if (*p == 0x85) {
		p++;
		n = *(int *)p;
		*pp = p + 2;
		return n;
	} else if (*p == 0x86) {
		p++;
		n = LONG(p);
		*pp = p + 4;
		return n;
	}
	return -1;
}

void dumpLeaves(unsigned char *p, int length)
{
	unsigned char *end;
	unsigned char leaf;
	char *name;
	long size;
	int type;

	end = p + length;
	while (p < end) {
		leaf = *p++;
		switch (leaf) {
		case 0x5E:
			out("\4huge * pointer\n");
			break;
		case 0x73:
			out("\4far * pointer\n");
			break;
		case 0x74:
			out("\4near * pointer\n");
			break;
		case 0x80:
			out("\4Return Type:     ");
			if (*p == 0x81) {
				out("Void Function\n");
				p++;
			} else {
				if (*p++ == 0x82) {
					name = getText(p);
					out("\4Field Name: %s\n", name);
					p += strlen(name) + 1;
				} else {
					type = WORD(p);
					out("\4%s\n", typeName(type));
					p += 2;
				}
			}
			leaf = *p++;
			out("\4Attributes:      %s %s Function\n", (leaf & 0xF) == 3 ? "Near" : "Far",
				(leaf & 0xF0) == 0x60 ? "C" : "Pascal");
			out("\4Parameter Count: %d\n", *p++);
			break;
		case 0x82:
			name = getText(p);
			p += strlen(name) + 1;
			if (strlen(name)) {
				out("\4Field Name: %-20s", name);
				if (p >= end)
					outChar('\n');
			}
			break;
		case 0x83:
			type = WORD(p);
			out("\4%s\n", typeName(type));
			p += 2;
			break;
		case 0x85:
			size = *(int *)p;
			out("\4Size: %ld Bits (%ld. Bytes)\n", size, size / 8);
			p += 2;
			break;
		case 0x86:
			size = LONG(p);
			out("\4Size: %ld Bits (%ld. Bytes)\n", size, size / 8);
			p += 4;
			break;
		case 0x88:
			type = *p++;
			out("\4Offset: %02X\n", type);
			break;
		case 0x89:
			type = WORD(p);
			p += 2;
			out("\4Offset: %02X\n", type);
			break;
		default:
			out("\4Size: %d. Bits (%d. Bytes)\n", leaf, leaf / 8);
		}
	}
}
