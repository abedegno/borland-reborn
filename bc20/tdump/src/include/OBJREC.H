/* OBJREC.H: the types of the records in an object file or a library

   A record is its type, a word with the length of the rest, the contents, and a byte that makes the sum
   of all bytes 0. A type with 32 in its name has offsets of 32 bits, and is the normal one plus 1. */

enum {
	REC_RHEADR = 0x6E, REC_REGINT = 0x70, REC_REDATA = 0x72, REC_RIDATA = 0x74, REC_OVLDEF = 0x76,
	REC_ENDREC = 0x78, REC_BLKDEF = 0x7A, REC_BLKEND = 0x7C, REC_DEBSYM = 0x7E, REC_THEADR = 0x80,
	REC_LHEADR = 0x82, REC_PEDATA = 0x84, REC_PIDATA = 0x86, REC_COMENT = 0x88, REC_MODEND = 0x8A,
	REC_MODE32 = 0x8B, REC_EXTDEF = 0x8C, REC_TYPDEF = 0x8E, REC_PUBDEF = 0x90, REC_PUBD32 = 0x91,
	REC_LOCSYM = 0x92, REC_LINNUM = 0x94, REC_LINN32 = 0x95, REC_LNAMES = 0x96, REC_SEGDEF = 0x98,
	REC_SEGD32 = 0x99, REC_GRPDEF = 0x9A, REC_FIXUPP = 0x9C, REC_FIXU32 = 0x9D, REC_LEDATA = 0xA0,
	REC_LEDA32 = 0xA1, REC_LIDATA = 0xA2, REC_LIDA32 = 0xA3, REC_LIBHED = 0xA4, REC_LIBNAM = 0xA6,
	REC_LIBLOC = 0xA8, REC_LIBDIC = 0xAA, REC_COMDEF = 0xB0, REC_LPUBDF = 0xB6, REC_MSLIBR = 0xF0,
	REC_MSLEND = 0xF1
};

#ifdef BC30
#define FIRST_TYPE	REC_RHEADR
#define LAST_TYPE	REC_MSLEND

/* RECNAMES.C: one for each type from the first to the last */
struct RECORD {
	char *name;
	int (*print)(void);		/* OBJDUMP.C; not 0 ends the dump */
	char wanted;
};

extern struct RECORD records[];
#endif
