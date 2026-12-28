/* opts: -ml -O -Z -N -d -v */
/*
 * RECNAMES.C: the names of the object records, for -oi and -ox.
 */
#include <stdio.h>
#include <string.h>
#include "TDUMP.H"

#define FIRST_TYPE	0x60		/* the object records have types from 60h to 0FFh */
#define TYPES		160

/* whether to show the records of each type; not the LNAMES, 96h */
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
	{ "BLKDEF", 0x7A }, { "BLKEND", 0x7C }, { "COMDEF", 0xB0 }, { "LPUBDF", 0xB6 },
	{ "COMENT", 0x88 }, { "DEBSYM", 0x7E }, { "ENDREC", 0x78 }, { "EXTDEF", 0x8C },
	{ "FIXUPP", 0x9C }, { "GRPDEF", 0x9A }, { "LEDATA", 0xA0 }, { "LHEADR", 0x82 },
	{ "LIBDIC", 0xAA }, { "LIBHED", 0xA4 }, { "LIBLOC", 0xA8 }, { "LIBNAM", 0xA6 },
	{ "LIDATA", 0xA2 }, { "LINNUM", 0x94 }, { "LNAMES", 0x96 }, { "LOCSYM", 0x92 },
	{ "MODEND", 0x8A }, { "MSLEND", 0xF1 }, { "MSLIBR", 0xF0 }, { "OVLDEF", 0x76 },
	{ "PEDATA", 0x84 }, { "PIDATA", 0x86 }, { "PUBDEF", 0x90 }, { "REDATA", 0x72 },
	{ "REGINT", 0x70 }, { "RHEADR", 0x6E }, { "RIDATA", 0x74 }, { "SEGDEF", 0x98 },
	{ "THEADR", 0x80 }, { "TYPDEF", 0x8E }
};
#define NAMES		(sizeof recordNames / sizeof recordNames[0])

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

int recordWanted(unsigned char type)
{
	return wantedRecords[type - FIRST_TYPE];
}

void setAllRecords(int wanted)
{
	int i;

	i = TYPES;
	while (i--)
		wantedRecords[i] = wanted;
}
