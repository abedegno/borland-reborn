/* opts: -ml -O -Z -N -d -v */
/* opts30: -ml -O -Z -d -v -Y */
/*
 * OBJDUMP.C: object files and libraries, record by record.
 */
#include <alloc.h>
#include <io.h>
#include <stdio.h>
#include <string.h>
#include "TDUMP.H"
#include "DEBUGTAB.H"
#include "OBJREC.H"

#define WORD(p)		(*(unsigned *)(p))
#define LONG(p)		(*(long *)(p))
/* the classes of a COMENT record */
#define COM_TRANSLATOR	0x00
#ifdef BC30
#define COM_COPYRIGHT	0x01
#endif
#define COM_OLD_LIBRARY	0x81
#define COM_DOS_VERSION	0x9C
#define COM_COMPILER	0x9D		/* the processor and the memory model */
#define COM_DOSSEG	0x9E		/* forced order of the segments */
#define COM_LIBRARY	0x9F
#define COM_DLL		0xA0		/* an import or an export */
#define COM_EXTENSIONS	0xA1
#define COM_PASS_TWO	0xA2		/* the linker's first pass need not read on */
#ifdef BC30
#define COM_LIBMOD	0xA3		/* the name of the module in a library */
#define COM_EXESTR	0xA4		/* a text for the program file */
#define COM_INCERR	0xA6		/* the incremental compilation failed */
#define COM_NOPAD	0xA7		/* segments that take no padding */
#define COM_WKEXT	0xA8		/* weak external names */
#define COM_LZEXT	0xA9		/* lazy external names */
#endif
#define COM_EXTERN_TYPE	0xE0		/* from here on Borland's, for the debugger */
#define COM_PUBLIC_TYPE	0xE1
#define COM_MEMBERS	0xE2
#define COM_TYPE	0xE3
#define COM_ENUM	0xE4
#define COM_SCOPE	0xE5
#define COM_LOCALS	0xE6
#define COM_SCOPE_END	0xE7
#define COM_SOURCE	0xE8
#define COM_DEPENDENCY	0xE9
#define COM_PARAMETERS	0xEA		/* the language and the memory model */
#define COM_EXTERN_MATCH	0xEB
#define COM_PUBLIC_MATCH	0xEC
#define COM_CLASS	0xED		/* a C++ class, or overloaded names */
#ifdef BC30
#define COM_COVERAGE	0xEE
#endif
#define COM_LONG_SCOPE	0xF5		/* the same with offsets of 32 bits */
#define COM_LONG_LOCALS	0xF6
#define COM_LONG_SCOPE_END	0xF7
#define COM_MEMBER_FUNCTION	0xF8
#ifdef BC30
#define COM_DEBUG_VERSION	0xF9
#define COM_OPTIMIZATIONS	0xFA

/* the kinds of a COM_DLL */
#define OMF_IMPORT	1
#define OMF_EXPORT	2
#define OMF_INCREMENTAL	3
#define OMF_PROTECTED	4
#define OMF_DIRECTIVES	5

#define OPTIMIZED	8		/* a class of symbol, after TAG: in several places in turn */
#endif

/* the leaves of a TYPDEF record. A leaf below 80h is a number itself. CodeView's have other numbers. */
#define LEAF_NIL		0x80
#define LEAF_WORD		0x81
#define LEAF_STRING		0x82
#define LEAF_INDEX		0x83
#define LEAF_24BITS		0x84
#define LEAF_REPEAT		0x85
#define LEAF_SIGNED_CHAR	0x86
#define LEAF_SIGNED_INT		0x87
#define LEAF_SIGNED_LONG	0x88

/* the kind of a COMDEF's variable; other numbers are Borland's virtual ones, and are a segment */
#define COMDEF_FAR		0x61
#define COMDEF_NEAR		0x62

#define IN_EXTERNAL		0x4000	/* an index from here on is an external name's, not a segment's */
#define PARENT_VIRTUAL		0x8000	/* in a parent's number: a virtual base class */

/* the first byte of a fixup's data */
#define FRAME_THREAD		0x80	/* the frame is a thread's */
#define TARGET_THREAD		8	/* and so is the target */
#define NO_DISPLACEMENT		4	/* no offset follows */
#define BY_EXTERNAL		2	/* the method of a frame or target: an external name */

#ifdef BC30
#define FRAME_FORMAT	"Frame:\t [%04X]"
#else
#define FRAME_FORMAT	"Frame:   [%04X]"
#endif

/* an index takes one more byte when it is larger than 7Fh */
#define SECOND_BYTE(index)	(index > 0x7F ? 1 : 0)

/* bug: no index is checked, so a file with more writes past the end of the tables */
#define ENTRIES		500
#define SEGMENTS	50

#ifdef BC30
int debugVersion = 0;		/* 1 after a COMENT with the version: more comments have a file and line */
static char *registers[] = {
	"AX", "CX", "DX", "BX", "SP", "BP", "SI", "DI", "AL", "CL", "DL", "BL", "AH", "CH", "DH", "BH",
	"ES", "CS", "SS", "DS", "FS", "GS", "EAX", "ECX", "EDX", "EBX", "ESP", "EBP", "ESI", "EDI"
};

/* match: the compiler puts the variables, and the linker the functions, in an order that depends on their
   names. 3.0's order needs other names for these than 2.0's */
#define tableOfLnames		allNamePointers
#define externNamesTable	textExterns
#define segmentName		fixupSegName
#define iterated32		iteratedLong32
#define fixupDatum		printFixupText
#define baseText		printBaseSegment
#define iterated		iteratedBlock
#endif

char *alignments[] = { "ABS", "BYTE", "WORD", "PARA", "PAGE", "DWORD" };
char *combinations[] = { "PRIVATE", NULL, "PUBLIC ", NULL, NULL, "STACK  ", "COMMON " };
char numericLeaf[] = "Numeric Leaf";
char none[] = "<None>";
int externNumber = 1;
int nameNumber = 1;
int segmentNumber = 1;
int typeNumber = 1;
#ifdef BC30
unsigned bufferSize = 0x2000;
char inLibrary = 0;
#endif
int sourceNumber = 0;
char invalid[] = "INVALID";

char **tableOfLnames;			/* the LNAMES */
char **externNamesTable;	/* the names of EXTDEF and COMDEF */
int *segmentNames;		/* the number of each segment's name */
#ifdef BC30
unsigned pageSize;		/* of the library */
unsigned pageMask;
char fullName[70];		/* a name in quotes. match: 66 are used; it may be 66 and another variable */
#else
int pageSize;			/* of the library */
int pageMask;
char quoted[66];
#endif
char baseName[256];
#ifdef BC30
/* the record that is shown */
long recordOffset;		/* in the file. COMDEF uses it for other numbers too */
unsigned recordCount;		/* without the byte of the sum */
unsigned char *recordBuffer;
unsigned char *recordPoint;	/* the part that comes next */
unsigned char *objLimit;	/* the end of the record */
FILE *objStream;
unsigned char objectTag;		/* the type of the record */
#endif

#ifndef BC30
void dumpComment(unsigned char *p, int length);
#endif
char *getName(unsigned char **pp);
#ifdef BC30
void checkSum(int type, unsigned length, unsigned char *p);
#else
void checkSum(int type, int length, unsigned char *p);
#endif
char *baseText(unsigned char **pp);
void iterated(unsigned char *p, int indent);
void iterated32(unsigned char *p, int indent);
#ifdef BC30
int fixupDatum(unsigned char *p, char is32);
#else
void dumpFixups(unsigned char *p, int length);
int fixupDatum(unsigned char *p);
#endif
unsigned long leafNumber(unsigned char **pp);
unsigned getIndex(unsigned char **pp);
#ifdef BC30
char *segmentName(unsigned i);
#else
char *segmentName(int i);
#endif

#ifdef BC30
/* Each function that follows shows the records of one or two types, for the table in RECNAMES.C. They
   work on the globals above. All return 0, except when the last record of a library was shown. */

/* a record of any other type: its bytes */
int printUnknown(void)
{
	out("  Length: %04X\n", recordCount);
	dumpBytes(recordPoint, recordCount);
	return 0;
}

int printRedata(void)
{
	out(" %s", baseText(&recordPoint));
	out("\2Offset: %s\n", WORD(recordPoint));	/* bug: a number is meant */
	recordPoint += 2;
	dumpBytes(recordPoint, objLimit - recordPoint);
	return 0;
}

int printRidata(void)
{
	out(" %s", baseText(&recordPoint));
	out("Offset: %04X\n", WORD(recordPoint));
	iterated(recordPoint + 2, 0);
	return 0;
}

int printPedata(void)
{
	out(" Frame: %04X", WORD(recordPoint));
	recordPoint += 2;
	out("  Offset: %02X\n", *recordPoint++);
	dumpBytes(recordPoint, recordCount - 3);
	return 0;
}

int printPidata(void)
{
	out(" Frame: %04X", WORD(recordPoint));
	recordPoint += 2;
	out("  Offset: %02X\n", *recordPoint++);
	iterated(recordPoint, 0);
	return 0;
}

int printEndrec(void)
{
	out(" End of %s\n", *recordPoint ? "Block" : "Overlay");
	return 0;
}

int printBlkdef(void)
{
	unsigned length;
	int returnOffset;
	char *name;
	int index;

	out("\2%s", baseText(&recordPoint));
	name = getName(&recordPoint);
	recordPoint += 2;			/* the offset is not shown */
	length = WORD(recordPoint);
	recordPoint += 2;
	out("\2Name: %s  Length: %d\n", name, length);
	index = *recordPoint;
	recordPoint++;
	if (0x80 & index) {
		returnOffset = WORD(recordPoint);
		recordPoint += 2;
		out("%s Procedure Return [BP%+d]", index & 0x40 ? "Far " : "Near", returnOffset);
	} else
		out("Block");
	if (recordPoint < objLimit) {
		index = getIndex(&recordPoint);
		out("\4Type: %02X\n", index);
	} else
		outChar('\n');
	return 0;
}

int printTheadr(void)
{
	out("  %s\n", pascalString(recordPoint));
	return 0;
}

int printLheadr(void)
{
	unsigned *numbers;

	numbers = (unsigned *)recordPoint;
	out(" Module Count: %4u.", *numbers++);
	out("\2Names @ Block: %4u.", *numbers++);
	out("\2Offset: %4u.\n", *numbers);
	return 0;
}

int printComent(void)
{
	unsigned char class;
	char *text;
	unsigned n;
	int kind;
	int parent;
	unsigned char *p;
	int length;
	int flags;

	class = recordBuffer[1];
	p = recordBuffer;
	length = recordCount;
	out("  Purge: %s, List: %s, Class: %-3d (0%02Xh)\n",
		yesNo(!(*p & 0x80)), yesNo(!(*p & 0x40)), class, class);
	p += 2;
	length -= 2;
	if (verbose) {
		dumpBytes(p, length);
		return 0;
	}
	switch (class) {
	case COM_TRANSLATOR:
		out("\4Translator: %s\n", pascalString(p));
		break;
	case COM_COPYRIGHT:
		out("\4Copyright: %s\n", pascalString(p));
		break;
	case COM_OLD_LIBRARY:
		p[length] = 0;
		out("\4Default Library: %s\n", p);
		break;
	case COM_DOS_VERSION:
		out("\4DOS Version: %xh\n", WORD(p));
		break;
	case COM_COMPILER:
		out("\4Compiler Options -\n");
		n = (*p - '0') * 100 + 86;
		out("\6Code Generation: 80%d Processor\n", n);
		out("\6Memory Model:\t  %c\n", p[1]);
		break;
	case COM_DOSSEG:
		out("\4Forced Segment Ordering Flag (DOSSEG).\n");
		break;
	case COM_LIBRARY:
		p[length] = 0;
		out("\4Default Library: '%s'\n", p);
		break;
	case COM_DLL:
		kind = *p;
		switch (kind) {
		case OMF_IMPORT:
			out("\4Dnyamic link import (IMPDEF)\n");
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
			break;
		case OMF_EXPORT:
			out("\4Dynamic link export (EXPDEF)\n");
			flags = p[1];
			out("\6Exported by: %s\n", flags & 0x80 ? "ordinal" : "name");
			out("\6Exported Name: %s\n", pascalString(p + 2));
			p += p[2] + 3;
			if (*p)
				out("\6Internal Name: %s\n", pascalString(p));
			p += *p + 1;
			if (flags & 0x80)
				out("\6Name Index:\t%04x\n", WORD(p));
			break;
		case OMF_INCREMENTAL:
			out("\4Incremental compilation (INCDEF)\n");
			out("\6EXTDEF delta: %d\n", WORD(p + 1));
			out("\6LINNUM delta: %d\n", WORD(p + 3));
			break;
		case OMF_PROTECTED:
			out("\4Protected memory library\n");
			break;
		case OMF_DIRECTIVES:
			out("\4C++ Linker directives (LNKDIR)\n");
			out("\6Run MPC:      %s\n", yesNo(p[1] & 4));
			out("\6Omit Publics: %s\n", yesNo(p[1] & 2));
			out("\6New EXE:      %s\n", yesNo(p[1] & 1));
			out("\6PCode version: %d\n", p[2]);
			out("\6CV version:    %d\n", p[3]);
			break;
		default:
			out("\4Unknown OMF extension\n");
		}
		break;
	case COM_EXTENSIONS:
		out("\4Object Module Extensions Present.\n");
		break;
	case COM_PASS_TWO:
		out("\4Linker - Pass Two Marker.\n");
		break;
	case COM_LIBMOD:
		out("\4LIBMOD\n");
		out("Name: %s\n", pascalString(p));
		break;
	case COM_EXESTR:
		out("\4EXESTR\n");
		dumpBytes(p, length);
		break;
	case COM_INCERR:
		out("\4INCERR\n");
		break;
	case COM_NOPAD:
		out("\4NOPAD\n");
		while (p < objLimit)
			out("\6Segment: %s\n", segmentName(getIndex(&p)));
		break;
	case COM_WKEXT:
	case COM_LZEXT:
		/* bug: kind has no value here; class is meant, so WKEXT
		   is shown only by accident */
		out("\4%s\n", kind == COM_WKEXT ? "WKEXT" : "LZEXT");
		while (p < objLimit) {
			out("\6Index: %u\t", getIndex(&p));
			out("Default: %u\n", getIndex(&p));
		}
		break;
	case COM_EXTERN_TYPE: {
		int type, file;

		type = getIndex(&p);
		out("\4External Symbol Type Index: %02X\n", type);
		if (debugVersion) {
			file = getIndex(&p);
			out("\2File index: %d", file);
			if (file) {
				out("\2Line number: %d", WORD(p));
				p += 2;
			}
			outChar('\n');
		}
		break;
	}
	case COM_PUBLIC_TYPE: {
		int type, file;

		type = getIndex(&p);
		out("\4Public Symbol Type: %02X", type);
		if (*p & 8)
			out("\4Function Return Offset: %02X bytes", (*p >> 4) * 2);
		p++;
		if (debugVersion) {
			file = getIndex(&p);
			outChar('\n');
			out("\2File index: %d", file);
			if (file) {
				out("\2Line number: %u", WORD(p));
				p += 2;
			}
		}
		outChar('\n');
		break;
	}
	case COM_MEMBERS:
		out("\4Struct Member Record\n");
		while (p < objLimit) {
			flags = *p++;
			if (flags == M_SPECIAL || flags == (M_LAST | M_SPECIAL)) {
				out("\6New Offset: %06lx", LONG(p));
				p += 4;
			} else {
				if ((flags & (M_SPECIAL | M_STATIC)) == (M_SPECIAL | M_STATIC))
					out("\6Static data member:    ");
				else if ((flags & (M_SPECIAL | M_STATIC_FUNCTION)) == (M_SPECIAL | M_STATIC_FUNCTION))
					out("\6Static member func:    ");
				else if ((flags & (M_SPECIAL | M_FUNCTION)) == (M_SPECIAL | M_FUNCTION)) {
					if (flags & M_VIRTUAL)
						out("\6Virtual ");
					else
						out("\6\t  ");
					switch (flags & M_KIND) {
					case 0:
						out("Member\t Function:\t");
						break;
					case M_DESTRUCTOR:
						out("Destructor:\t");
						break;
					case M_CONSTRUCTOR:
						out("Constructor:\t");
						break;
					case M_CONVERSION:
						out("Conversion:\t");
						break;
					}
				} else
					out("\6Name:\t\t ");
				out("%-15s", pascalString(p));
				p += *p + 1;
				out("\2Type: %02X", getIndex(&p));
				if (flags & M_BITS && !(flags & M_SPECIAL))
					out("\2BitField Width: %2d.", flags & M_BITS);
			}
			outChar('\n');
		}
		break;
	case COM_TYPE:
		out("\4Type Definition\n");
		out("\6Index: %2X", getIndex(&p));
		if (*p)
			out("\2Name: %-20s", pascalString(p));
		p += *p + 1;
		out("\2Size: %-3d", WORD(p));
		out("\2TID: %02X\n", p[2]);
		break;
	case COM_ENUM:
		out("\4ENUM Member List\n");
		while (p < objLimit) {
			flags = *p++;
			out("\6Name: %-25s", pascalString(p));
			p += *p + 1;
			out("\2Value: %04X\n", WORD(p));
			p += 2;
			if (flags)
				out("\6End of ENUM List.\n");
		}
		break;
	case COM_SCOPE: {
		int segment, offset;

		segment = getIndex(&p);
		offset = WORD(p);
		out("\4Begin Scope   Segment: %04x  Offset: %04X\n", segment, offset);
		break;
	}
	case COM_LOCALS:
		out("\4Local Definitions\n");
		while (p < objLimit) {
			out("\6Name: %-20s", pascalString(p));
			p += *p + 1;
			out("\2Type: %02X", getIndex(&p));
			n = *p;
			p++;
			if (n > OPTIMIZED)
				n &= 7;
			switch (n & 15) {
			case STATIC:
				out("\2Index: %04X", getIndex(&p));
				out("\2Index: %04X", getIndex(&p));
				out("\2Word: %04X", WORD(p));
				p += 2;
				break;
			case ABSOLUTE:
				out("\2Index: %04X", getIndex(&p));
				out("\2Word: %04X", WORD(p));
				p += 2;
				break;
			case AUTO:
			case PASCAL_VAR:
				out("\2BP: %04X", WORD(p));
				p += 2;
				break;
			case REGISTER:
				out("\2Reg: %02X", *p++);
				break;
			case CONSTANT:
				out("\2Value: %06ld", LONG(p));
				p += 4;
				break;
			case TYPEDEF:
			case TAG:
				break;
			case OPTIMIZED: {
				int start, end, count;

				count = getIndex(&p);
				out("\n");
				out("\4    Optimized:");
				while (count--) {
					out("\n");
					start = WORD(p);
					p += 2;
					end = WORD(p);
					p += 2;
					out("\6    Live range [%04X, %04X] in ", start, end);
					if ((*p++ & 7) == REGISTER)
						out(" %s", registers[*p++]);
					else {
						out(" [BP - %d]", -WORD(p));
						p += 2;
					}
				}
				break;
			}
			default:
				out("\2Word: %04X", WORD(p));
				p += 2;
			}
			if (debugVersion) {
				int file;

				file = getIndex(&p);
				outChar('\n');
				out("\10File Index: %d", file);
				if (file) {
					out("\2Line number: %d", WORD(p));
					p += 2;
				}
			}
			outChar('\n');
		}
		break;
	case COM_SCOPE_END:
		out("\4End of scope - Offset: %04X\n", WORD(p));
		break;
	case COM_SOURCE:
		n = getIndex(&p);
		if (p == objLimit)
			out("\4Source File %d: [continued]\n", n);
		else {
			text = pascalString(p);
			p += *p + 1;
			out("\4Source File %d: %-20s  %s\n", ++sourceNumber, text,
				timeText((struct ftime *)p));
		}
		break;
	case COM_DEPENDENCY:
		if (length) {
			text = pascalString(p + 4);
			out("\4Dependency File: %-20s  %s\n", text,
				timeText((struct ftime *)p));
		} else
			out("\4End of Dependency List\n");
		break;
	case COM_PARAMETERS:
		out("\4Compiler Parameters\n");
		out("\6Source Language:     %s\n", languages[*p]);
		out("\6Leading Underscores: %s\n", yesNo(p[1] & 8));
		out("\6Memory Model:\t      %s\n", memoryModels[p[1] & 7]);
		break;
	case COM_EXTERN_MATCH:
		out("\4Extern Symbol Matched type\n");
		out("\6Name: %-20s  Type:", pascalString(p));
		p += *p + 1;
		out(" %02X", getIndex(&p));
		out(" %02X", *p++);
		if (debugVersion) {
			int file;

			file = getIndex(&p);
			outChar('\n');
			out("\2File index: %d", file);
			if (file) {
				out("\2Line number: %d", WORD(p));
				p += 2;
			}
		}
		outChar('\n');
		break;
	case COM_PUBLIC_MATCH:
		out("\4Public Symbol Matched Type\n");
		out("\6Name: %-20s  Type:", pascalString(p));
		p += *p + 1;
		out(" %02X", getIndex(&p));
		out(" %02X", *p++);
		if (debugVersion) {
			int file;

			file = getIndex(&p);
			outChar('\n');
			out("\2File index: %d", file);
			if (file) {
				out("\2Line number: %d", WORD(p));
				p += 2;
			}
		}
		outChar('\n');
		break;
	case COM_CLASS:
		if (*p++ == 0) {
			int count;

			out("\4Class Description:\n");
			out("\6Class Index:\t  %-5u ", getIndex(&p));
			out("Virtual Offset: %-5u    ", WORD(p));
			p += 2;
			out("Member Index: %02x\n", getIndex(&p));
			out("\6Info: %02x\n", *p++);
			out("\6Parent Indices(%d): ", count = *p++);
			if (count == 0)
				outChar('\n');
			while (count--) {
				parent = WORD(p);
				p += 2;
				out(" %-5u %s\n", parent & ~PARENT_VIRTUAL, parent & PARENT_VIRTUAL ? "(Virtual)" : "");
			}
		} else {
			int count;

			out("\4Overload Decription:\n");
			count = *p++;
			while (count--) {
				out("\6File index:\t %-5u  ", *p++);
				out("Line Number: %-5u\n", *((unsigned *)p)++);
				out("\6Line Offset: %-5u  ", *p++);
				out("Name called: %s\n", pascalString(p));
				p += *p + 1;
			}
		}
		break;
	case COM_COVERAGE: {
		unsigned segment;

		segment = getIndex(&p);
		out("\4Coverage offsets:\n");
		out("\6Segment: ");
		if (segment > IN_EXTERNAL) {	/* bug: the first external name has this number itself */
			segment &= IN_EXTERNAL - 1;
			out("Virtual ");
		}
		out("%d\n", segment);
		while (p != objLimit) {
			out("\6  Offset:  %04x\n", WORD(p));
			p += 2;
		}
		break;
	}
	case COM_LONG_SCOPE:
		out("\4Begin Long Scope  Index: %d  Offset: %08lx\n", *p, LONG(p + 1));
		break;
	case COM_LONG_LOCALS:
		out("\4Large Offset Local Def\n");
		dumpBytes(p, length);
		break;
	case COM_LONG_SCOPE_END:
		out("\4Large End of scope\n");
		dumpBytes(p, length);
		break;
	case COM_MEMBER_FUNCTION:
		out("\4Member function\n");
		out("\6Name: %-20s\n", pascalString(p));
		p += *p + 1;
		break;
	case COM_DEBUG_VERSION: {
		int major = (char)*p++;
		int minor = (char)*p++;

		out("\4Debug information version %d.%d", major, minor);
		outChar('\n');
		p++;
		debugVersion = 1;
		break;
	}
	case COM_OPTIMIZATIONS: {
		long optimizations;

		optimizations = LONG(p);
		p += 4;
		out("\4Module optimization flags:\n");
		out("\4%-22s : %s\n", "Global CSEs", longYesNo(optimizations & 1));
		out("\4%-22s : %s\n", "Local CSEs", longYesNo(optimizations & 2));
		out("\4%-22s : %s\n", "Induction variables", longYesNo(optimizations & 4));
		out("\4%-22s : %s\n", "Code motion", longYesNo(optimizations & 8));
		out("\4%-22s : %s\n", "Register allocation", longYesNo(optimizations & 0x10));
		out("\4%-22s : %s\n", "Load optimization", longYesNo(optimizations & 0x20));
		out("\4%-22s : %s\n", "Loop optimization", longYesNo(optimizations & 0x40));
		out("\4%-22s : %s\n", "Intrinsics", longYesNo(optimizations & 0x80));
		out("\4%-22s : %s\n", "Dead store elimination", longYesNo(optimizations & 0x100));
		out("\4%-22s : %s\n", "Copy propagation", longYesNo(optimizations & 0x200));
		out("\4%-22s : %s\n", "Jump optimizations", longYesNo(optimizations & 0x400));
		out("\4%-22s : %s\n", "Speed/Size", longYesNo(optimizations & 0x800));
		out("\4%-22s : %s\n", "noAliasing", longYesNo(optimizations & 0x1000));
		break;
	}
	default:
		dumpBytes(p, length);
	}
	return 0;
}

int printModend(void)
{
	char data;
	long rest;
	int segment;

	data = *recordPoint;
	recordPoint++;
	if (!(data & 0xC0))
		outChar('\n');
	else {
		out("(Main Module) ");
		if (data & 1) {
			recordPoint += fixupDatum(recordPoint, objectTag & 1);
			outChar('\n');
		} else {
			segment = WORD(recordPoint);
			recordPoint += 2;
			out("Starting address: ");
			/* bug: the segment was skipped already, so the 2 is too much */
			if (objectTag == REC_MODE32)
				out("%04X:%08lX\n", segment, LONG(recordPoint + 2));
			else
				out("%04X:%04X\n", segment, WORD(recordPoint + 2));
		}
	}
	if (inLibrary) {
		out("\n===============\n\n");
		recordOffset = ftell(objStream);
		rest = recordOffset & pageMask;
		if (rest)
			recordOffset += pageSize - rest;
		fseek(objStream, recordOffset, SEEK_SET);
		externNumber = nameNumber = segmentNumber = typeNumber = 1;
	}
	return 0;
}

/* EXTDEF and LEXTDEF */
int printExtdef(void)
{
	char *name;
	int type;
	int i;

	i = 0;
	while (recordPoint < objLimit) {
		name = getName(&recordPoint);
		type = getIndex(&recordPoint);
		if (i++)
			out("\7");
		out(" %-2d: %-20s  Type: %-3d\n", externNumber, name, type);
		externNamesTable[externNumber] = strdup(name);
		externNumber++;
	}
	return 0;
}

int printTypdef(void)
{
	char *text;
	int n;
	unsigned i;

	outChar('\n');
	out(" %-2d: ", typeNumber++);
	text = pascalString(recordPoint);
	recordPoint += strlen(text) + 1;
	if (*text)
		out(" Name: '%s'", text);
	outChar('\n');
	i = 0;
	while (recordPoint < objLimit) {
		if (i++ % 8 == 0)
			out("\4Flags: %02X\n", *recordPoint++);
		if (*recordPoint < 0x80)
			out("\4%s: %04X\n", numericLeaf, *recordPoint++);
		else
			switch (*recordPoint++) {
			case LEAF_NIL:
				out("\4NIL Leaf\n");
				break;
			case LEAF_WORD:
				out("\4%s: %04X\n", numericLeaf, WORD(recordPoint));
				recordPoint += 2;
				break;
			case LEAF_STRING:
				text = pascalString(recordPoint);
				out("\4String Leaf:  %s\n", text);
				recordPoint += strlen(text) + 1;
				break;
			case LEAF_INDEX:
				out("\4Index Leaf:   %04X\n", WORD(recordPoint));
				recordPoint += 2;
				break;
			case LEAF_24BITS:
				n = *recordPoint;
				recordPoint++;
				out("\4%s: %02X%04X\n", numericLeaf, n, WORD(recordPoint));
				recordPoint += 2;
				break;
			case LEAF_REPEAT:
				out("\4Repeat Leaf:\n");
				break;
			case LEAF_SIGNED_CHAR:
				out("\4Signed %s: %d.\n", numericLeaf, *recordPoint++);
				break;
			case LEAF_SIGNED_INT:
				out("\4Signed %s: %d.\n", numericLeaf, WORD(recordPoint));
				recordPoint += 2;
				break;
			case LEAF_SIGNED_LONG:
				out("\4Signed %s: %ld\n", numericLeaf, LONG(recordPoint));
				recordPoint += 4;
				break;
			}
	}
	return 0;
}

/* PUBDEF and LPUBDEF, and LOCSYM.
   bug: only for PUBD32, and not for LPUBD32, are the offsets taken as 32 bits */
int printPubdef(void)
{
	char *text;
	char *name;
	int offset;
	long offset32;
	int type;
	int i;

	text = baseText(&recordPoint);
	i = 0;
	while (recordPoint < objLimit) {
		if (i)
			out("\7PUBDEF");
		name = getName(&recordPoint);
		if (objectTag == REC_PUBD32) {
			offset32 = LONG(recordPoint);
			recordPoint += 4;
		} else {
			offset = WORD(recordPoint);
			recordPoint += 2;
		}
		type = getIndex(&recordPoint);
		out("\2%-20s  %s:", name, text);
		if (objectTag == REC_PUBD32)
			out("%08lX", offset32);
		else
			out("%04X", offset);
		if (type)
			out("\tType: %-3d", type);
		outChar('\n');
		i = 1;
	}
	return 0;
}

int printLinnum(void)
{
	unsigned *lines;
	unsigned i;

	out("%s\n", baseText(&recordPoint));
	lines = (unsigned *)recordPoint;
	i = 0;
	while ((unsigned char *)lines < objLimit) {
		if (objectTag == REC_LINN32) {
			out("\4%4d:%08lXh", lines[0], LONG(lines + 1));
			lines += 3;
		} else {
			out("\4%4d:%04Xh", lines[0], lines[1]);
			lines += 2;
		}
		i++;
		if (i % 5 == 0 && recordCount)	/* bug: always, so the last line can be empty */
			outChar('\n');
	}
	outChar('\n');
	return 0;
}

int printLnames(void)
{
	char *text;

	outChar('\n');
	while (recordPoint < objLimit) {
		text = pascalString(recordPoint);
		out("\4Name %2d: '%s'\n", nameNumber, text);
		tableOfLnames[nameNumber] = strdup(text);
		nameNumber++;
		recordPoint += strlen(text) + 1;
	}
	return 0;
}

int printSegdef(void)
{
	char align;
	char n;				/* bug: too small for the number of a class name from 128 on */
	char big;
	char use32;
	unsigned length;
	long length32;
	char *text;
	int nameIndex;

	align = *recordPoint >> 5 & 7;
	n = *recordPoint >> 2 & 7;
	big = *recordPoint >> 1 & 1;
	use32 = *recordPoint & 1;
	recordPoint++;
	if (objectTag == REC_SEGD32) {
		length32 = LONG(recordPoint);
		recordPoint += 4;
	} else {
		length = WORD(recordPoint);
		recordPoint += 2;
	}
	nameIndex = getIndex(&recordPoint);
	out(" %-2d: %-15s %-5s %s", segmentNumber, tableOfLnames[nameIndex],
		alignments[align], combinations[n]);
	if (use32)
		out(" USE32");
	n = getIndex(&recordPoint);
	text = tableOfLnames[n];
	if (*text)
		out(" Class '%s'\t", text);
	else
		out(" \t\t");
	n = getIndex(&recordPoint);
	text = tableOfLnames[n];
	if (*text && text != none)
		out(" Overlay: '%s'\t", text);
	if (objectTag == REC_SEGD32)
		out(" %s %08lx\n", align ? "Length:" : "At:\t ",
			big ? 0xFFFFFFFF : length32);
	else
		out(" %s %04lx\n", align ? "Length:" : "At:\t ",
			big ? 0x10000L : length);
	segmentNames[segmentNumber] = nameIndex;
	segmentNumber++;
	return 0;
}

int printGrpdef(void)
{
	int name;
	int i;

	i = getIndex(&recordPoint);
	out(" Group: %s\n", tableOfLnames[i]);
	while (recordPoint < objLimit) {
		recordPoint++;
		i = getIndex(&recordPoint);
		name = segmentNames[i];
		out("\4Segment: %-15s\n", tableOfLnames[name]);
	}
	return 0;
}

/* bug: two are missing, the last two of the 16 that a fixup has room for */
char *locations[] = {
	"LoByte8", "Offset16", "Base", "Pointer16", "HiByte8", "CodeOffset16", invalid, invalid,
	invalid, "Offset32", invalid, "Pointer32", invalid, "CodeOffset32"
};
char *frames[] = {
	"SI[%d] ", "GI[%d] ", "EI[%d] ", "FI[%d] ", "LOC\t ", "TARGET"
};
char *targets[] = {
	"SI[%d]", "GI[%d]", "EI[%d]", "FI[%d]", "LOC\t", "GI[%d]", "EI[%d]", "FI[%d]"
};
char thread[] = "THD %-2d";

struct THREAD {
	unsigned number:2;
	unsigned method:3;
	unsigned:1;
	unsigned isFrame:1;
	unsigned isFixup:1;
};

/* each fixup, and each thread, which is a frame or target that later fixups use by its number */
int printFixupp(void)
{
	struct THREAD *start;
	int low;
	int location;
	unsigned offset;
	unsigned high;

	outChar('\n');
	if (debugSelf)
		dumpBytes(recordPoint, recordCount);
	while (recordPoint < objLimit) {
		if (*recordPoint & 0x80) {
			high = *recordPoint;
			recordPoint++;
			low = *recordPoint;
			recordPoint++;
			offset = (high << 8) + low & 0x3FF;
			out("\4FixUp: %03x", offset);
			out("\2Mode: %s", 0x40 & high ? "Seg " : "Self");
			location = high >> 2 & 15;
			out(" Loc: %-10s", locations[location]);
			recordPoint += fixupDatum(recordPoint, objectTag & 1);
		} else {
			start = (struct THREAD *)recordPoint;
			out("\4Thread:%s[%d] =  ", start->isFrame ? "  Frame" : " Target",
				start->number);
			recordPoint++;
			offset = getIndex(&recordPoint);
			if (offset >= IN_EXTERNAL) {
				out("V");
				offset -= IN_EXTERNAL;
				start->method = BY_EXTERNAL;
			}
			out(targets[start->method], offset);
		}
		outChar('\n');
	}
	return 0;
}

int printLedata(void)
{
	unsigned index;

	index = getIndex(&recordPoint);
	recordCount -= index > 0x7F ? 2 : 1;
	recordCount -= objectTag & 1 ? 4 : 2;
	out("  Segment: %-15s", segmentName(index));
	if (objectTag == REC_LEDA32) {
		out("Offset: %08lX  Length: %04X\n", LONG(recordPoint), recordCount);
		dumpBytes(recordPoint + 4, recordCount);
	} else {
		out("Offset: %04X  Length: %04X\n", WORD(recordPoint), recordCount);
		dumpBytes(recordPoint + 2, recordCount);
	}
	return 0;
}

int printLidata(void)
{
	unsigned index;

	outChar('\n');
	index = getIndex(&recordPoint);
	recordCount -= SECOND_BYTE(index) + 3;
	out("  Segment: %-15s", segmentName(index));
	if (objectTag == REC_LIDA32) {
		out("Offset: %08lX\n", LONG(recordPoint));
		iterated32(recordPoint + 4, 0);
	} else {
		out("Offset: %04X\n", WORD(recordPoint));
		iterated(recordPoint + 2, 0);
	}
	return 0;
}

/* COMDEF and LCOMDEF */
int printComdef(void)
{
	char *name;
	long size;
	int type;

	outChar('\n');
	while (recordPoint < objLimit) {
		name = getName(&recordPoint);
		out("\4Name: %2d: %-20s", externNumber, name);
		externNamesTable[externNumber] = strdup(name);
		externNumber++;
		type = getIndex(&recordPoint);
		if (type)
			out("\2Type: %02X", type);
		recordOffset = *recordPoint;
		recordPoint++;
		if (recordOffset != COMDEF_FAR) {
			size = leafNumber(&recordPoint);
			if (recordOffset == COMDEF_NEAR)
				out("\2NEAR");
			else
				out("\2virtual(%s)", tableOfLnames[segmentNames[recordOffset]]);
			out(" Length: %04lx bytes\n", size);
		} else {
			recordOffset = leafNumber(&recordPoint);
			size = leafNumber(&recordPoint);
			out("\2FAR  Elements: %04lx  Length: %04lx bytes\n", recordOffset, size);
		}
	}
	return 0;
}

/* of these five only the name is shown */
int printBakpat(void)
{
	outChar('\n');
	return 0;
}

int printComdat(void)
{
	outChar('\n');
	return 0;
}

int printLinsym(void)
{
	outChar('\n');
	return 0;
}

int printAlias(void)
{
	outChar('\n');
	return 0;
}

int printNbkpat(void)
{
	outChar('\n');
	return 0;
}

int printMslibr(void)
{
	int blocks;
	long start;

	inLibrary = 1;
	pageSize = recordCount + 4;
	pageMask = recordCount + 3;
	start = LONG(recordBuffer);
	blocks = WORD(recordBuffer + 4);
	out(" Index begins at file offset %lx. Index is %u blocks.\n", start, blocks);
	if (pageSize != 16)
		out("\4Library Page size is %u bytes.\n", pageSize);
	outChar('\n');
	return 0;
}

int printMslend(void)
{
	outChar('\n');
	if (inLibrary)
		return 1;
	return 0;
}

/* prints each record that is wanted. In a library, the numbers of names and segments start again with each
   module */
void dumpObj(FILE *f)
{
	unsigned i;
	int done;

	done = 0;
	objStream = f;
	recordBuffer = malloc(bufferSize);
	tableOfLnames = calloc(ENTRIES, sizeof *tableOfLnames);
	externNamesTable = calloc(ENTRIES, sizeof *externNamesTable);
	segmentNames = calloc(SEGMENTS, sizeof *segmentNames);
	for (i = 0; i < ENTRIES; i++) {
		tableOfLnames[i] = externNamesTable[i] = none;
	}
	outChar('\n');
	while (!done) {
		recordOffset = ftell(objStream);
		objectTag = getc(objStream);
		fread(&recordCount, sizeof recordCount, 1, objStream);
		if (feof(objStream))
			break;
		if (objectTag > LAST_TYPE || objectTag < FIRST_TYPE) {
			out("Invalid data - Aborting dump\n");
			break;
		}
		if (recordCount > bufferSize) {
			/* bug: bufferSize stays the same, so the next long record takes new memory again */
			recordBuffer = realloc(recordBuffer, recordCount);
			checkMemory(recordBuffer, "Disk Buffer");
		}
		outputOn = records[objectTag - FIRST_TYPE].wanted;
		out("%06lX ", recordOffset);
		fread(recordBuffer, recordCount, 1, objStream);
		checkSum(objectTag, recordCount, recordBuffer);
		recordCount--;
		recordPoint = recordBuffer;
		objLimit = recordPoint + recordCount;
		out("%s", records[objectTag - FIRST_TYPE].name);
		done = records[objectTag - FIRST_TYPE].print();
	}
}
#else
/* prints each record that is wanted. In a library, the numbers of names and segments start again with each
   module */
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
		case REC_BLKDEF:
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
		case REC_BLKEND:
			out("BLKEND\n");
			break;
		case REC_COMDEF:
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
				if (number != COMDEF_FAR) {
					size = leafNumber(&p);
					if (number == COMDEF_NEAR)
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
		case REC_COMENT:
			dumpComment(buffer, count);
			break;
		case REC_DEBSYM:
			out("DEBSYM  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case REC_ENDREC:
			out("ENDREC  End of %s\n", *p ? "Block" : "Overlay");
			break;
		case REC_EXTDEF:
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
		case REC_FIXUPP:
		case REC_FIXU32:
			if (type == REC_FIXU32)
				out("FIXU32\n");
			else
				out("FIXUPP\n");
			dumpFixups(buffer, count);
			break;
		case REC_GRPDEF:
			i = getIndex(&p);
			out("GRPDEF  Group: %s\n", tableOfLnames[i]);
			while (p < end) {
				p++;
				i = getIndex(&p);
				n = segmentNames[i];
				out("\4Segment: %-15s\n", tableOfLnames[n]);
			}
			break;
		case REC_LEDATA:
		case REC_LEDA32:
			n = getIndex(&p);
			if (type == REC_LEDA32) {
				out("LEDA32");
				count -= SECOND_BYTE(n) + 5;
			} else {
				out("LEDATA");
				count -= SECOND_BYTE(n) + 3;
			}
			out("  Segment: %-15s", segmentName(n));
			if (type == REC_LEDA32) {
				out("  Offset: %08lX  Length: %04X\n", LONG(p), count);
				dumpBytes(buffer + SECOND_BYTE(n) + 5, count);
			} else {
				out("  Offset: %04X  Length: %04X\n", WORD(p), count);
				dumpBytes(buffer + SECOND_BYTE(n) + 3, count);
			}
			break;
		case REC_LHEADR:
			lines = (unsigned *)p;
			out("LHEADR  Module Count: %4d.", *lines++);
			out("\2Names @ Block: %4d.", *lines++);
			out("\2Offset: %4d.\n", *lines);
			break;
		case REC_LIBDIC:
			out("LIBDIC  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case REC_LIBHED:
			out("LIBHED  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case REC_LIBLOC:
			out("LIBLOC  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case REC_LIBNAM:
			out("LIBNAM  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case REC_LIDATA:
		case REC_LIDA32:
			if (type == REC_LIDA32)
				out("LIDA32");
			else
				out("LIDATA");
			n = getIndex(&p);
			count -= SECOND_BYTE(n) + 3;
			out("  Segment: %-15s", segmentName(n));
			if (type == REC_LIDA32) {
				out("Offset: %08lX\n", LONG(p));
				iterated32(p + 4, 0);
			} else {
				out("Offset: %04X\n", WORD(p));
				iterated(p + 2, 0);
			}
			break;
		case REC_LINNUM:
		case REC_LINN32:
			if (type == REC_LINN32)
				out("LINN32%s\n", baseText(&p));
			else
				out("LINNUM%s\n", baseText(&p));
			lines = (unsigned *)p;
			i = 0;
			count = (count - 2) / 4;	/* bug: 6 for type 95h */
			while (count--) {
				if (type == REC_LINN32) {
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
		case REC_LNAMES:
			out("LNAMES\n");
			while (p < end) {
				text = pascalString(p);
				out("\4Name %2d: '%s'\n", nameNumber, text);
				tableOfLnames[nameNumber] = strdup(text);
				nameNumber++;
				p += strlen(text) + 1;
			}
			break;
		case REC_LOCSYM:
			out("LOCSYM  %s\n", baseText(&p));
			while (p < end) {
				out("\4Name: %-20s", getName(&p));
				out("\2Offset: %04X", WORD(p));
				p += 2;
				out("\2Type: %02x\n", getIndex(&p));
			}
			break;
		case REC_MODEND:
		case REC_MODE32:
			if (type == REC_MODE32)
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
					if (type == REC_MODE32)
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
		case REC_MSLIBR:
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
		case REC_MSLEND:
			out("MSLEND\n");
			if (library)
				return;
			break;
		case REC_OVLDEF:
			out("OVLDEF  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case REC_PEDATA:
			out("PEDATA  Frame: %04X", WORD(p));
			p += 2;
			out("  Offset: %02X\n", *p++);
			dumpBytes(p, count - 3);
			break;
		case REC_PIDATA:
			out("PIDATA  Frame: %04X", WORD(p));
			p += 2;
			out("  Offset: %02X\n", *p++);
			iterated(p, 0);
			break;
		case REC_LPUBDF:
			out("LPUBDF");
			goto publics;
		case REC_PUBDEF:
		case REC_PUBD32:
			if (type == REC_PUBD32)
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
				if (type == REC_PUBD32) {
					offset32 = LONG(p);
					p += 4;
				} else {
					offset = WORD(p);
					p += 2;
				}
				index = getIndex(&p);
				out("\2%-20s  %s:", name, text);
				if (type == REC_PUBD32)
					out("%08lX", offset32);
				else
					out("%04X", offset);
				if (index)
					out("\tType: %-3d", index);
				outChar('\n');
				i = 1;
			}
			break;
		case REC_REDATA:
			out("REDATA  %s", baseText(&p));
			out("\2Offset: %s\n", WORD(p));	/* bug: a number is meant */
			p += 2;
			dumpBytes(p, end - p);
			break;
		case REC_REGINT:
			out("REGINT  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case REC_RHEADR:
			out("RHEADR  Length: %04X\n", count);
			dumpBytes(buffer, count);
			break;
		case REC_RIDATA:
			out("RIDATA  %s", baseText(&p));
			out("Offset: %04X\n", WORD(p));
			iterated(p + 2, 0);
			break;
		case REC_SEGDEF:
		case REC_SEGD32:
			align = *p >> 5 & 7;
			n = *p >> 2 & 7;
			i = *p >> 1 & 1;
			use32 = *p & 1;
			p++;
			if (type == REC_SEGD32) {
				size32 = LONG(p);
				p += 4;
			} else {
				count = WORD(p);
				p += 2;
			}
			nameIndex = getIndex(&p);
			if (type == REC_SEGD32)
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
			if (type == REC_SEGD32)
				out(" %s %08lx\n", align ? "Length:" : "At:    ",
					i ? 0x10000L : size32);
			else
				out(" %s %04lx\n", align ? "Length:" : "At:    ",
					i ? 0x10000L : count);
			segmentNames[segmentNumber] = nameIndex;
			segmentNumber++;
			break;
		case REC_THEADR:
			out("THEADR  %s\n", pascalString(p));
			break;
		case REC_TYPDEF:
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
					case LEAF_NIL:
						out("\4NIL Leaf\n");
						break;
					case LEAF_WORD:
						out("\4%s: %04X\n", numericLeaf, WORD(p));
						p += 2;
						break;
					case LEAF_STRING:
						text = pascalString(p);
						out("\4String Leaf:  %s\n", text);
						p += strlen(text) + 1;
						break;
					case LEAF_INDEX:
						out("\4Index Leaf:   %04X\n", WORD(p));
						p += 2;
						break;
					case LEAF_24BITS:
						n = *p;
						p++;
						out("\4%s: %02X%04X\n", numericLeaf, n, WORD(p));
						p += 2;
						break;
					case LEAF_REPEAT:
						out("\4Repeat Leaf:\n");
						break;
					case LEAF_SIGNED_CHAR:
						out("\4Signed %s: %d.\n", numericLeaf, *p++);
						break;
					case LEAF_SIGNED_INT:
						out("\4Signed %s: %d.\n", numericLeaf, WORD(p));
						p += 2;
						break;
					case LEAF_SIGNED_LONG:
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

/* a COMENT record; p is at its two bytes of flags and class */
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
	case COM_TRANSLATOR:
		dumpBytes(p, length);
		break;
	case COM_OLD_LIBRARY:
		p[length] = 0;
		out("\4Default Library: %s\n", p);
		break;
	case COM_DOS_VERSION:
		out("\4DOS Version: %d\n", WORD(p));
		break;
	case COM_COMPILER:
		out("\4Compiler Options -\n");
		n = (*p - '0') * 100 + 86;
		out("\6Code Generation: 80%d Processor\n", n);
		out("\6Memory Model:    %c\n", p[1]);
		break;
	case COM_DOSSEG:
		out("\4Forced Segment Ordering Flag.\n");
		break;
	case COM_LIBRARY:
		p[length] = 0;
		out("\4Default Library: '%s'\n", p);
		break;
	case COM_DLL:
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
	case COM_EXTENSIONS:
		out("\4Object Module Extensions Present.\n");
		break;
	case COM_PASS_TWO:
		out("\4Linker - Pass Two Marker.\n");
		break;
	case COM_EXTERN_TYPE:
		out("\4External Symbol Type Index: %02X\n", *p);
		break;
	case COM_PUBLIC_TYPE:
		out("\4Public Symbol Type: %02X", *p++);
		if (*p & 8)
			out("\4Function Return Offset: %02X bytes", (*p >> 4) * 2);
		outChar('\n');
		break;
	case COM_MEMBERS:
		out("\4Struct Member Record\n");
		while (p < end) {
			flags = *p++;
			if (flags == M_SPECIAL || flags == (M_LAST | M_SPECIAL)) {
				out("\6New Offset: %06lx", LONG(p));
				p += 4;
			} else {
				if ((flags & (M_SPECIAL | M_STATIC)) == (M_SPECIAL | M_STATIC))
					out("\6Static data member:    ");
				else if ((flags & (M_SPECIAL | M_STATIC_FUNCTION)) == (M_SPECIAL | M_STATIC_FUNCTION))
					out("\6Static member func:    ");
				else if ((flags & (M_SPECIAL | M_FUNCTION)) == (M_SPECIAL | M_FUNCTION)) {
					if (flags & M_VIRTUAL)
						out("\6Virtual ");
					else
						out("\6        ");
					switch (flags & M_KIND) {
					case 0:
						out("Member  Function:\t");
						break;
					case M_DESTRUCTOR:
						out("Destructor:\t");
						break;
					case M_CONSTRUCTOR:
						out("Constructor:\t");
						break;
					case M_CONVERSION:
						out("Conversion:\t");
						break;
					}
				} else
					out("\6Name:             ");
				out("%-15s", pascalString(p));
				p += *p + 1;
				out("\2Type: %02X", getIndex(&p));
				if (flags & M_BITS && !(flags & M_SPECIAL))
					out("\2BitField Width: %2d.", flags & M_BITS);
			}
			outChar('\n');
		}
		break;
	case COM_TYPE:
		out("\4Type Definition\n");
		out("\6Index: %2X", getIndex(&p));
		if (*p)
			out("\2Name: %-20s", pascalString(p));
		p += *p + 1;
		out("\2Size: %-3d", WORD(p));
		out("\2TID: %02X\n", p[2]);
		break;
	case COM_ENUM:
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
	case COM_SCOPE: {
		int segment, offset;

		segment = getIndex(&p);
		offset = WORD(p);
		out("\4Begin Scope   Segment: %04x  Offset: %04X\n", segment, offset);
		break;
	}
	case COM_LOCALS:
		out("\4Local Definitions\n");
		while (p < end) {
			out("\6Name: %-20s", pascalString(p));
			p += *p + 1;
			out("\2Type: %02X", getIndex(&p));
			n = *p++;
			out("\2Class: %3d", n & 7);
			switch (n & 7) {
			case STATIC:
			case ABSOLUTE:
				out("\2Index: %04X", WORD(p));
				p += 2;
				out("\2Word: %04X", WORD(p));
				p += 2;
				break;
			case AUTO:
			case PASCAL_VAR:
				out("\2BP: %04X", WORD(p));
				p += 2;
				break;
			case REGISTER:
				out("\2Reg: %02X", *p++);
				break;
			case CONSTANT:
				out("\2Value: %06ld", LONG(p));
				p += 4;
				break;
			case TYPEDEF:
			case TAG:
				break;
			default:
				out("\2Word: %04X", WORD(p));
				p += 2;
			}
			outChar('\n');
		}
		break;
	case COM_SCOPE_END:
		out("\4End of scope - Offset: %04X\n", WORD(p));
		break;
	case COM_SOURCE:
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
	case COM_DEPENDENCY:
		if (length) {
			text = pascalString(p + 4);
			out("\4Dependency File: %-20s  %s\n", text,
				timeText((struct ftime *)p));
		} else
			out("\4End of Dependency List\n");
		break;
	case COM_PARAMETERS:
		out("\4Compiler Parameters\n");
		out("\6Source Language:     %s\n", languages[*p]);
		out("\6Leading Underscores: %s\n", yesNo(p[1] & 8));
		out("\6Memory Model:        %s\n", memoryModels[p[1] & 7]);
		break;
	case COM_EXTERN_MATCH:
		out("\4Extern Symbol Matched type\n");
		out("\6Name: %-20s  Type:", pascalString(p));
		p += *p + 1;
		while (p < end)
			out(" %02X", *p++);
		outChar('\n');
		break;
	case COM_PUBLIC_MATCH:
		out("\4Public Symbol Matched Type\n");
		out("\6Name: %-20s  Type:", pascalString(p));
		p += *p + 1;
		while (p < end)
			out(" %02X", *p++);
		outChar('\n');
		break;
	case COM_CLASS:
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
				out(" %-5u %s\n", parent & ~PARENT_VIRTUAL, parent & PARENT_VIRTUAL ? "(Virtual)" : "");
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
	case COM_LONG_SCOPE:
		out("\4Begin Long Scope  Index: %d  Offset: %08lx\n", *p, LONG(p + 1));
		break;
	case COM_LONG_LOCALS:
		out("\4Large Offset Local Def\n");
		dumpBytes(p, length);
		break;
	case COM_LONG_SCOPE_END:
		out("\4Large End of scope\n");
		dumpBytes(p, length);
		break;
	case COM_MEMBER_FUNCTION:
		out("\4Member function\n");
		out("\6Name: %-20s\n", pascalString(p));
		p += *p + 1;
		break;
	default:
		dumpBytes(p, length);
	}
}

#endif

/* says so when the bytes of a record do not add up to 0. A library's first and last record are not checked */
#ifdef BC30
void checkSum(int type, unsigned length, unsigned char *p)
#else
void checkSum(int type, int length, unsigned char *p)
#endif
{
	unsigned char sum;

	sum = 0;
	if (!checkCrc || type == REC_MSLEND || type == REC_MSLIBR)
		return;
#ifdef BC30
	sum += (unsigned char)((length & 0xFF00) >> 8);
	sum += (unsigned char)(length & 0xFF);
#else
	_DX = length;
	sum += _DH;
	sum += _DL;
#endif
	sum += type;
	while (length--)
		sum += *p++;
#ifdef BC30
	if (sum == 0)
#else
	if (!sum)
#endif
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
		sprintf(baseName + 2, FRAME_FORMAT, WORD(p));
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

#ifdef BC30
	out("\4Repeat %5u. times, ", ((struct BLOCK *)p)->repeat);
#else
	out("\4Repeat %5u. time%s", ((struct BLOCK *)p)->repeat, ((struct BLOCK *)p)->repeat > 1 ? "s, " : ",  ");
#endif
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

/* the same with a count of 32 bits. The blocks inside are taken for those of iterated() */
void iterated32(unsigned char *p, int indent)
{
	unsigned char *data;
	int n;

#ifdef BC30
	out("\4Repeat %5u. times, ", ((struct BLOCK32 *)p)->repeat);
#else
	out("\4Repeat %5u. time%s", ((struct BLOCK32 *)p)->repeat, ((struct BLOCK32 *)p)->repeat > 1 ? "s, " : ",  ");
#endif
	if (((struct BLOCK32 *)p)->blocks) {
		out("%5lu. Blocks\n", ((struct BLOCK32 *)p)->blocks);
		iterated(((struct BLOCK32 *)p)->data, indent + 2);
	} else {
		data = ((struct BLOCK32 *)p)->data;
		n = *data++;
#ifdef BC30
		out("%5uBytes\n", n);
#else
		out("%5u. Bytes\n", n);
#endif
		dumpBytes(data, n);
	}
}

#ifndef BC30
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

/* each fixup, and each thread, which is a frame or target that later fixups use by its number */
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
			if (offset >= IN_EXTERNAL) {
				out("V");
				offset -= IN_EXTERNAL;
				start->method = BY_EXTERNAL;
			}
			out(targets[start->method], offset);
		}
		outChar('\n');
	}
}

#endif

/* prints the frame and target; returns the length of the fix data */
#ifdef BC30
int fixupDatum(unsigned char *p, char is32)
#else
int fixupDatum(unsigned char *p)
#endif
{
	unsigned frame;
	unsigned target;
	unsigned char *start;
	unsigned index;
#ifdef BC30
	int flags;
#else
	unsigned flags;
#endif

	index = 0;
	start = p;
	flags = *p++;
	target = flags & 3;
	frame = (flags & 0x70) >> 4;
	out("\2Frame: ");
	if (flags & FRAME_THREAD)
		out(thread, frame);
	else {
		if (frame < 4)
			index = getIndex(&p);
		if (index >= IN_EXTERNAL) {
			out("V");
			index -= IN_EXTERNAL;
			frame = BY_EXTERNAL;
		}
		out(frames[frame], index);
	}
	if (index < 100)
		outChar(' ');
	if (index < 10)
		outChar(' ');
	out("Target: ");
	if (flags & TARGET_THREAD)
		out(thread, target);
	else {
		index = getIndex(&p);
		if (index >= IN_EXTERNAL) {
			out("V");
			index -= IN_EXTERNAL;
			target = BY_EXTERNAL;
		}
		out(targets[target], index);
	}
	if (!(flags & NO_DISPLACEMENT)) {
#ifdef BC30
		if (is32) {
			out(", %08lXh", LONG(p));
			p += 4;
		} else
#endif
		{
			out(", %04Xh", WORD(p));
			p += 2;
		}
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
	if (leaf < LEAF_WORD) {
		n = leaf;
		*pp = p;
		return n;
	} else if (leaf == LEAF_WORD) {
		n = WORD(p);
		*pp = p + 2;
		return n;
	} else if (leaf == LEAF_24BITS) {
		n = WORD(p);
		p += 2;
		n += (long)*p++ << 16;
		*pp = p;
		return n;
	} else if (leaf == LEAF_SIGNED_LONG) {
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

/* the name of a segment, or of the external name that data is for */
#ifdef BC30
char *segmentName(unsigned i)
#else
char *segmentName(int i)
#endif
{
	if (i >= IN_EXTERNAL)
		return externNamesTable[i - IN_EXTERNAL];
	return tableOfLnames[segmentNames[i]];
}

#ifdef BC30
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
		unmangle(text, fullName + 1, 64, NULL, NULL, 1);
	else
		strncpy(fullName + 1, text, 64);
	fullName[0] = '\'';
	n = strlen(fullName);
	fullName[n] = '\'';
	fullName[n + 1] = 0;
	*pp = from;
	return fullName;
}
#endif
