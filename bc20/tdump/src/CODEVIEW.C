/* opts: -ml -O -Z -N -d -v */
/* opts30: -ml -O -Z -d -v -Y */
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
	char kind;			/* MODULES... plus 1 */
	char unused;
	int module;
	long offset;			/* from the start of the table */
	int length;
};

#ifdef BC30
typedef unsigned char LENGTH;		/* of a name */
typedef unsigned NUMBER;		/* of a type */
typedef unsigned long BITS;		/* the size of a type */
#else
typedef char LENGTH;
typedef int NUMBER;
typedef long BITS;
#endif

struct MODULE {
#ifdef BC30
	unsigned segment;
	unsigned offset;
#else
	unsigned offset;		/* bug: turned round, the segment is first */
	unsigned segment;
#endif
	long length;
	unsigned unused[2];
	char name[1];			/* with a length byte, as all names here */
};

struct PUBLIC {
	unsigned offset;
	unsigned segment;
	int type;
	LENGTH length;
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
	LENGTH nameLength;
	char name[1];
};

char *tables[] = {
	"Modules", "Publics", "Types", "Symbols (Locals/Scopes)", "Source Lines",
	"Library", "Unknown 2", "Compacted types", "Source line segment indexed"
};

enum {							/* the same */
	MODULES, PUBLICS, TYPES, SYMBOLS, LINES, LIBRARIES, UNKNOWN, PACKED_TYPES, SEGMENT_LINES
};

/* what a record of the symbols is. The other numbers up to 10 are not used. */
enum {
	S_BLOCK, S_PROCEDURE, S_END, S_AUTO = 4, S_DATA, S_LABEL = 11, S_WITH, S_REGISTER,
	S_CONSTANT, S_FORTRAN_ENTRY, S_SKIP, S_SEGMENT
};

/* what a type starts with, and the leaves that follow */
#define LF_HUGE		0x5E
#define LF_BITFIELD	0x5C
#define LF_TYPEDEF	0x5D
#define LF_PROCEDURE	0x72
#define LF_FAR		0x73
#define LF_NEAR		0x74
#define LF_FUNCTION	0x75
#define LF_ARRAY	0x78
#define LF_STRUCTURE	0x79
#define LF_POINTER	0x7A
#define LF_ENUM		0x7B
#define LF_LIST		0x7F
#define LF_NOTHING	0x80		/* a leaf below this is a number itself */
#define LF_NIL		0x81
#define LF_NAME		0x82
#define LF_INDEX	0x83		/* the number of a type */
#define LF_WORD		0x85
#define LF_LONG		0x86
#define LF_CHAR		0x88
#define LF_SHORT	0x89

#define REGISTER_SI	14

char readBuffer[40];
char nameText[40];
char typeText[80];

char *readLeafString(LENGTH *p);
char *typeName(NUMBER type);
void outTypeRecord(int kind, int index, unsigned char *p, int length);
BITS getNumber(unsigned char **pp);
void dumpLeaves(unsigned char *p, int length);

/* prints the tables in the order of the directory. The offsets in it count from the signature, where f is now */
void printCodeView(FILE *f)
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
#ifdef BC30
	int indent;
#endif
	unsigned segment;
	unsigned offset;
	unsigned line;
#ifdef BC30
	unsigned type;
#endif
	unsigned size;
#ifndef BC30
	int indent;
#endif
	long directoryAt;
	long start;
	char buffer[80];
	int length;
#ifndef BC30
	int type;
#endif

	out("Microsoft CodeView Symbol Table Present:\n\n");
	start = ftell(f);
	fread(buffer, 8, 1, f);
	directoryAt = LONG(buffer + 4);
	fseek(f, directoryAt + start, SEEK_SET);
#ifdef BC30
	fread(&entries, sizeof entries, 1, f);
#else
	entries = getw(f);
#endif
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
		case MODULES:
			module = (struct MODULE *)p;
			name = readLeafString(module->name);
#ifdef BC30
			out("Object File: %-12s   Base: %04X:%04X   Length: %04X\n", name,
#else
			out("Object File: %s   Base: %04X:%04X   Length: %04X\n", name,
#endif
				module->segment, module->offset, module->length);
			break;
		case PUBLICS:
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
		case TYPES:
			out("%s Table\n", tables[n]);
			index = 0;
			while (p < end) {
				p++;
				length = WORD(p);
				p += 2;
				type = *p++;
				outTypeRecord(type, index++, p, length - 1);
				p += length - 1;
			}
			break;
		case SYMBOLS:
			out("%s Table\n", tables[n]);
			indent = 4;
			while (p < end) {
				length = *p++ - 1;
				type = *p++;
				out("%*s", indent, " ");
				switch (type) {
				case S_BLOCK:
					offset = WORD(p);
					p += 2;
					size = WORD(p);
					p += 2;
					out("Block start  Offset: %04X  Size: %d\n", offset, size);
					indent += 2;
					break;
				case S_PROCEDURE:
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
				case S_END:
					out("End record\n");
					indent -= 2;
					break;
				case 3:
					out("Unused record\n");
					p += length;
					break;
				case S_AUTO:
					offset = WORD(p);
					p += 2;
					type = WORD(p);
					p += 2;
					name = readLeafString(p);
#ifdef BC30
					out("BP relative symbol [BP%+-3d] %-20s %s\n", offset,
#else
					out("BP relative symbol [BP%-3d] %-20s %s\n", offset,
#endif
						typeName(type), name);
					p += strlen(name) + 1;
					break;
				case S_DATA:
					offset = WORD(p);
					p += 2;
					segment = WORD(p);
					p += 2;
					type = WORD(p);
					p += 2;
					name = readLeafString(p);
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
				case S_LABEL:
					offset = WORD(p);
					p += 2;
					type = *p++;
					name = readLeafString(p);
					out("Code label  Offset %04X  (%02X)  %s\n", offset, type, name);
					p += strlen(name) + 1;
					break;
				case S_WITH:
					out("With start\n");
					p += length;
					break;
				case S_REGISTER:
					type = WORD(p);
					p += 2;
					offset = *p++;		/* bug: all but SI are shown as DI */
					name = readLeafString(p);
					out("Register Symbol  %s %-20s %s\n", offset == REGISTER_SI ? "SI" : "DI",
						typeName(type), name);
					p += strlen(name) + 1;
					break;
				case S_CONSTANT:
					out("Constant symbol\n");
					p += length;
					break;
				case S_FORTRAN_ENTRY:
					out("FORTRAN entry\n");
					p += length;
					break;
				case S_SKIP:
					out("SKIP record\n");
					p += length;
					break;
				case S_SEGMENT:
					out("Change default segment to segment %d\n", WORD(p));
					p += length;
					break;
				default:
					out("Unknown record\n");
					p += length;
				}
			}
			break;
		case LINES:
			out("%s Table\n", tables[n]);
			while (p < end) {
				name = readLeafString(p);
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
		case LIBRARIES:
			out("%s Table\n", tables[n]);
			type = *p++;
			while (p < end) {
				name = readLeafString(p);
				out("\2Library: %s\n", name);
				p += strlen(name) + 1;
			}
			break;
		case UNKNOWN:
			out("%s Table\n", tables[n]);
			dumpBytes(p, length);
			break;
		case PACKED_TYPES:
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
		case SEGMENT_LINES:
			out("%s Table\n", tables[n]);
			while (p < end) {
				name = readLeafString(p);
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
char *readPascalString(FILE *f)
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
char *readLeafString(LENGTH *p)
{
	char *to;
	LENGTH *from;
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

/* what a type's number says: a type that is built in, perhaps a pointer to it, or a type of the table. bug:
   the kind of pointer is in bits 5 and 6, so it is 2, 4 or 6 here (../tdconvrt has it right). A far or a huge
   pointer gets something from after the end of pointers */
char *typeName(NUMBER type)
{
	NUMBER n;

	typeText[0] = 0;
	if (type < PRIMITIVE) {
		sprintf(typeText, "Type: ");
#ifdef BC30
		n = (int)(type & 0x70) >> 4;	/* match: the shift is a signed one */
		if (n)
#else
		if ((n = (type & 0x70) >> 4) != 0)
#endif
			strcat(typeText, pointers[n - 1]);
		n = type & 0xF;
		strcat(typeText, primitives[n]);
	} else
		sprintf(typeText, "Type Index: %04X", type - PRIMITIVE);
	return typeText;
}

/* one type */
void outTypeRecord(int kind, int index, unsigned char *p, int length)
{
	unsigned char *end;
	BITS size;

	end = p + length;
	if (kind == LF_NOTHING)
		return;		/* so the case for it below is never reached */
	out("\2Type Index: %04X  ", index);
	switch (kind) {
	case LF_BITFIELD:
		out("Bitfield: %02X bits  Shift Count: %02X\n", p[0], p[2]);
		break;
	case LF_TYPEDEF:
		out("Typedef: %02X %s\n", p[0], readLeafString(p + 1));
		dumpLeaves(p, length);
		break;
	case LF_PROCEDURE:
		out("PROC:  %02X  %02X\n", p[0], p[1]);
		dumpLeaves(p, length);
		break;
	case LF_FUNCTION:
		out("Function  ");
		dumpLeaves(p, length);
		break;
	case LF_ARRAY:
		out("Array:\n");
		dumpLeaves(p, length);
		break;
	case LF_STRUCTURE:
		size = getNumber(&p);
		out("Struct/Union  Fields: %3d  Length: %lx bits (%ld. Bytes)\n", *p++, size,
			size / 8);
		length = end - p - 1;
		dumpLeaves(p, length);
		break;
	case LF_POINTER:
		out("Pointer:\n");
		dumpLeaves(p, length);
		break;
	case LF_ENUM:
		out("ENUM List\n");
		dumpLeaves(p, length);
		break;
	case LF_LIST:
		out("Structure or ENUM Member ");
		out(*p == LF_NAME ? "Names\n" : "Fields\n");
		dumpLeaves(p, length);
		break;
	case LF_NOTHING:
		out("Void reference\n");
		dumpLeaves(p, length);
		break;
	default:
		out("Unknown type\n");
		dumpBytes(p, length);
	}
}

/* the number at *pp; -1 if it is none */
BITS getNumber(unsigned char **pp)
{
	unsigned char *p;
	BITS n;

	p = *pp;
	if (*p < LF_NOTHING) {
		n = *p++;
		*pp = p;
		return n;
	} else if (*p == LF_WORD) {
		p++;
		n = *(int *)p;
		*pp = p + 2;
		return n;
	} else if (*p == LF_LONG) {
		p++;
		n = LONG(p);
		*pp = p + 4;
		return n;
	}
	return -1;
}

/* the parts that a type is made of, up to length */
void dumpLeaves(unsigned char *p, int length)
{
	unsigned char *end;
	unsigned char leaf;
	char *name;
	BITS size;
	int type;

	end = p + length;
	while (p < end) {
		leaf = *p++;
		switch (leaf) {
		case LF_HUGE:
			out("\4huge * pointer\n");
			break;
		case LF_FAR:
			out("\4far * pointer\n");
			break;
		case LF_NEAR:
			out("\4near * pointer\n");
			break;
		case LF_NOTHING:
			out("\4Return Type:     ");
			if (*p == LF_NIL) {
				out("Void Function\n");
				p++;
			} else {
				if (*p++ == LF_NAME) {
					name = readLeafString(p);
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
		case LF_NAME:
			name = readLeafString(p);
			p += strlen(name) + 1;
			if (strlen(name)) {
				out("\4Field Name: %-20s", name);
				if (p >= end)
					outChar('\n');
			}
			break;
		case LF_INDEX:
			type = WORD(p);
			out("\4%s\n", typeName(type));
			p += 2;
			break;
		case LF_WORD:
#ifdef BC30
			size = WORD(p);
			out("\4Size: %ld Bits (%lu. Bytes)\n", size, size / 8);
#else
			size = *(int *)p;
			out("\4Size: %ld Bits (%ld. Bytes)\n", size, size / 8);
#endif
			p += 2;
			break;
		case LF_LONG:
			size = LONG(p);
			out("\4Size: %ld Bits (%ld. Bytes)\n", size, size / 8);
			p += 4;
			break;
		case LF_CHAR:
			type = *p++;
			out("\4Offset: %02X\n", type);
			break;
		case LF_SHORT:
			type = WORD(p);
			p += 2;
			out("\4Offset: %02X\n", type);
			break;
		default:
#ifdef BC30
			out("\4Size: %d. Bits (%u. Bytes)\n", leaf, leaf / 8);
#else
			out("\4Size: %d. Bits (%d. Bytes)\n", leaf, leaf / 8);
#endif
		}
	}
}
