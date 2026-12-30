/* opts: -ml -O -Z -N -d -v */
/* opts30: -ml -O -Z -d -v -Y */
/*
 * RECNAMES.C: the names of the object records, for -oi and -ox.
 */
#include <stdio.h>
#include <string.h>
#include "TDUMP.H"
#include "OBJREC.H"

#ifdef BC30
/* OBJDUMP.C */
int printUnknown(void); int printRedata(void); int printRidata(void); int printPedata(void);
int printPidata(void); int printEndrec(void); int printBlkdef(void); int printTheadr(void);
int printLheadr(void); int printComent(void); int printModend(void); int printExtdef(void);
int printTypdef(void); int printPubdef(void); int printLinnum(void); int printLnames(void);
int printSegdef(void); int printGrpdef(void); int printFixupp(void); int printLedata(void);
int printLidata(void); int printComdef(void); int printBakpat(void); int printComdat(void);
int printLinsym(void); int printAlias(void); int printNbkpat(void); int printMslibr(void);
int printMslend(void);

#define UNKNOWN		{ "UNKNOWN", printUnknown, 1 }

/* the records from FIRST_TYPE on. An odd type is the form with offsets of 32 bits of the one before it */
struct RECORD records[LAST_TYPE - FIRST_TYPE + 1] = {
	{ "RHEADR", printUnknown, 1 }, UNKNOWN,				/* 6E */
	{ "REGINT", printUnknown, 1 }, UNKNOWN,				/* 70 */
	{ "REDATA", printRedata, 1 }, UNKNOWN,				/* 72 */
	{ "RIDATA", printRidata, 1 }, UNKNOWN,				/* 74 */
	{ "OVLDEF", printUnknown, 1 }, UNKNOWN,				/* 76 */
	{ "ENDREC", printEndrec, 1 }, UNKNOWN,				/* 78 */
	{ "BLKDEF", printBlkdef, 1 }, UNKNOWN,				/* 7A */
	{ "BLKEND", printUnknown, 1 }, UNKNOWN,				/* 7C */
	{ "DEBSYM", printUnknown, 1 }, UNKNOWN,				/* 7E */
	{ "THEADR", printTheadr, 1 }, UNKNOWN,				/* 80 */
	{ "LHEADR", printLheadr, 1 }, UNKNOWN,				/* 82 */
	{ "PEDATA", printPedata, 1 }, UNKNOWN,				/* 84 */
	{ "PIDATA", printPidata, 1 }, UNKNOWN,				/* 86 */
	{ "COMENT", printComent, 1 }, UNKNOWN,				/* 88 */
	{ "MODEND", printModend, 1 }, { "MODE32", printModend, 1 },		/* 8A */
	{ "EXTDEF", printExtdef, 1 }, UNKNOWN,				/* 8C */
	{ "TYPDEF", printTypdef, 1 }, UNKNOWN,				/* 8E */
	{ "PUBDEF", printPubdef, 1 }, { "PUBD32", printPubdef, 1 },		/* 90 */
	{ "LOCSYM", printPubdef, 1 }, UNKNOWN,				/* 92 */
	{ "LINNUM", printLinnum, 1 }, { "LINN32", printLinnum, 1 },		/* 94 */
	{ "LNAMES", printLnames, 1 }, UNKNOWN,				/* 96 */
	{ "SEGDEF", printSegdef, 1 }, { "SEGD32", printSegdef, 1 },		/* 98 */
	{ "GRPDEF", printGrpdef, 1 }, UNKNOWN,				/* 9A */
	{ "FIXUPP", printFixupp, 1 }, { "FIXU32", printFixupp, 1 },		/* 9C */
	UNKNOWN, UNKNOWN,							/* 9E */
	{ "LEDATA", printLedata, 1 }, { "LEDA32", printLedata, 1 },		/* A0 */
	{ "LIDATA", printLidata, 1 }, { "LIDA32", printLidata, 1 },		/* A2 */
	{ "LIBHED", printUnknown, 1 }, UNKNOWN,				/* A4 */
	{ "LIBNAM", printUnknown, 1 }, UNKNOWN,				/* A6 */
	{ "LIBLOC", printUnknown, 1 }, UNKNOWN,				/* A8 */
	{ "LIBDIC", printUnknown, 1 }, UNKNOWN,				/* AA */
	UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN,					/* AC */
	{ "COMDEF", printComdef, 1 }, UNKNOWN,				/* B0 */
	{ "BAKPAT", printBakpat, 1 }, { "BAKP32", printBakpat, 1 },		/* B2 */
	{ "LEXTDEF", printExtdef, 1 }, UNKNOWN,				/* B4 */
	{ "LPUBDEF", printPubdef, 1 }, { "LPUBD32", printPubdef, 1 },	/* B6 */
	{ "LCOMDEF", printComdef, 1 }, UNKNOWN,				/* B8 */
	{ "COMFIX", printUnknown, 1 }, { "COMF32", printUnknown, 1 },	/* BA */
	UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN,					/* BC */
	{ "SELDEF", printUnknown, 1 }, UNKNOWN,				/* C0 */
	{ "COMDAT", printComdat, 1 }, { "COMD32", printComdat, 1 },		/* C2 */
	{ "LINSYM", printLinsym, 1 }, { "LINS32", printLinsym, 1 },		/* C4 */
	{ "ALIAS", printAlias, 1 }, UNKNOWN,				/* C6 */
	{ "NBKPAT", printNbkpat, 1 }, { "NBKP32", printNbkpat, 1 },		/* C8 */
	UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN,	/* CA */
	UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN,	/* D2 */
	UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN,	/* DA */
	UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN,	/* E2 */
	UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN, UNKNOWN,		/* EA */
	{ "MSLIBR", printMslibr, 1 }, { "MSLEND", printMslend, 1 }		/* F0 */
};

/* shows the records with this name or not; 0 when no record has it. The name must be complete.
   The 32-bit form of a record has its own name */
int setRecordFilter(char *name, char wanted)
{
	unsigned i;

	for (i = 0; i <= LAST_TYPE - FIRST_TYPE; i++)
		if (stricmp(name, records[i].name) == 0) {
			records[i].wanted = wanted;
			return 1;
		}
	return 0;
}

/* the same for all types */
void setAllRecords(char wanted)
{
	unsigned i;

	for (i = 0; i <= LAST_TYPE - FIRST_TYPE; i++)
		records[i].wanted = wanted;
}
#else
#define FIRST_TYPE	0x60		/* the object records have types from 60h to 0FFh */
#define TYPES		160

/* whether to show the records of each type; not the LNAMES */
char wantedRecords[TYPES] = {
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,	/* 60 */
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,	/* 70 */
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,	/* 80 */
	1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1,	/* 90 */
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,	/* A0 */
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,	/* B0 */
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,	/* C0 */
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,	/* D0 */
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,	/* E0 */
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1	/* F0 */
};

/* the names that -oi and -ox know. A name may be cut short: the last one it fits is taken. */
struct {
	char *name;
	char type;
} recordNames[] = {
	{ "BLKDEF", REC_BLKDEF }, { "BLKEND", REC_BLKEND }, { "COMDEF", REC_COMDEF }, { "LPUBDF", REC_LPUBDF },
	{ "COMENT", REC_COMENT }, { "DEBSYM", REC_DEBSYM }, { "ENDREC", REC_ENDREC }, { "EXTDEF", REC_EXTDEF },
	{ "FIXUPP", REC_FIXUPP }, { "GRPDEF", REC_GRPDEF }, { "LEDATA", REC_LEDATA }, { "LHEADR", REC_LHEADR },
	{ "LIBDIC", REC_LIBDIC }, { "LIBHED", REC_LIBHED }, { "LIBLOC", REC_LIBLOC }, { "LIBNAM", REC_LIBNAM },
	{ "LIDATA", REC_LIDATA }, { "LINNUM", REC_LINNUM }, { "LNAMES", REC_LNAMES }, { "LOCSYM", REC_LOCSYM },
	{ "MODEND", REC_MODEND }, { "MSLEND", REC_MSLEND }, { "MSLIBR", REC_MSLIBR }, { "OVLDEF", REC_OVLDEF },
	{ "PEDATA", REC_PEDATA }, { "PIDATA", REC_PIDATA }, { "PUBDEF", REC_PUBDEF }, { "REDATA", REC_REDATA },
	{ "REGINT", REC_REGINT }, { "RHEADR", REC_RHEADR }, { "RIDATA", REC_RIDATA }, { "SEGDEF", REC_SEGDEF },
	{ "THEADR", REC_THEADR }, { "TYPDEF", REC_TYPDEF }
};
#define NAMES		(sizeof recordNames / sizeof recordNames[0])

/* shows the records with this name or not; 0 when no record has it */
int setRecordFilter(char *name, int wanted)
{
	int i;
	int length;

	i = NAMES;
	length = strlen(name);
	while (i--)
		if (strncmp(name, recordNames[i].name, length) == 0) {
			wantedRecords[(unsigned char)recordNames[i].type - FIRST_TYPE] = wanted;
			return 1;
		}
	return 0;
}

/* whether records of this type are shown */
int recordWanted(unsigned char type)
{
	return wantedRecords[type - FIRST_TYPE];
}

/* the same for all types */
void setAllRecords(int wanted)
{
	int i;

	i = TYPES;
	while (i--)
		wantedRecords[i] = wanted;
}
#endif
