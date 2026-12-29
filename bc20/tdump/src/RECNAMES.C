/* opts: -ml -O -Z -N -d -v */
/*
 * RECNAMES.C: the names of the object records, for -oi and -ox.
 */
#include <stdio.h>
#include <string.h>
#include "TDUMP.H"
#include "OBJREC.H"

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
