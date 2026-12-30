/* opts: -ms -O -Z */
/* BGIOBJ.C: BGIOBJ 2.0, which wraps a graphics driver (.BGI) or a stroked font (.CHR) in an object
 * file, so that it can be linked into a program and handed to registerbgidriver() or registerbgifont().
 * The whole program. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <io.h>
#include <fcntl.h>
#include <dir.h>
#include <sys\stat.h>

#define CHUNK		1024		/* data bytes in one LEDATA record */
#define RECORD_EXTRA	7		/* the rest of an LEDATA record: type, length, segment, offset, checksum */
#define NAME_LENGTH	30		/* of a segment or class name from the command line */

/* record types of an object file */
#define LNAMES	0x96
#define PUBDEF	0x90
#define LEDATA	0xA0

char segname[NAME_LENGTH + 1] = "_TEXT";
char classname[NAME_LENGTH + 1] = "CODE";

/* the files BGIOBJ knows by name */
struct known {
	char *name;
	char *ext;
	char *public;
} known[] = {
	{ "CGA",	".BGI",	"_CGA_driver" },
	{ "EGAVGA",	".BGI",	"_EGAVGA_driver" },
	{ "IBM8514",	".BGI",	"_IBM8514_driver" },
	{ "HERC",	".BGI",	"_Herc_driver" },
	{ "ATT",	".BGI",	"_ATT_driver" },
	{ "PC3270",	".BGI",	"_PC3270_driver" },
	{ "TRIP",	".CHR",	"_triplex_font" },
	{ "LITT",	".CHR",	"_small_font" },
	{ "SANS",	".CHR",	"_sansserif_font" },
	{ "GOTH",	".CHR",	"_gothic_font" }
};
#define KNOWN	(sizeof(known) / sizeof(known[0]))

/* The three records of fixed length; write_record() fills in the checksum. */
char theadr[] = { 0x80, 4, 0, 2, ':', ':', 6 };		/* the module's name is "::" */
char modend[] = { 0x8A, 2, 0, 0, 0x74 };
struct {
	char type;
	int length;
	char attributes;		/* 68h: paragraph aligned, public */
	unsigned size;
	char segment;			/* these three are indexes of names in the LNAMES record */
	char class;
	char overlay;
	char checksum;
} segdef = { 0x98, 7, 0x68, 0, 2, 3, 1, 0 };

/* The compiler puts these in the order of a key made from the name. The names are descriptive and
 * were chosen to give the original's order. */
char *message;
char *buffer;				/* the record being made */
unsigned filesize;			/* of the driver or font */
int inhandle;
int outhandle;

/* ends the program after a write that failed; errno is 0 when the disk is full */
void write_error(void)
{
	if (errno)
		message = strerror(errno);
	else
		message = "out of disk space";
	printf("Error writing output file : %s\n", message);
	exit(1);
}

/* writes a record of LENGTH bytes, its last byte the checksum, which is set here */
void write_record(char *record, int length)
{
	int written;

	asm	mov	si, record
	asm	mov	cx, length
	asm	dec	cx
	asm	xor	ah, ah
add:
	asm	lodsb
	asm	add	ah, al
	asm	loop	add
	asm	neg	ah
	asm	mov	[si], ah
	if ((written = write(outhandle, record, length)) != length) {
		if (written != -1)
			errno = 0;
		write_error();
	}
}

void write_theadr(void)
{
	write_record(theadr, sizeof(theadr));
}

/* the names: an empty one, the segment's and, when it is another, the class's */
void write_lnames(void)
{
	int length;
	char *p;
	int size;

	*buffer = LNAMES;
	p = buffer + 3;
	*p++ = 0;
	length = strlen(segname);
	*p++ = length;
	memcpy(p, segname, length);
	p += length;
	size = length + 3;
	if (strcmp(segname, classname)) {
		length = strlen(classname);
		*p++ = length;
		memcpy(p, classname, length);
		p += length;
		size += length + 1;
	}
	*(int *)(buffer + 1) = size;
	write_record(buffer, size + 3);
}

/* the segment. An empty class name is the empty name, 1; one that is the segment's name is 2 */
void write_segdef(void)
{
	segdef.size = filesize;
	if (!classname[0])
		segdef.class = 1;
	else if (!strcmp(segname, classname))
		segdef.class = 2;
	write_record((char *)&segdef, sizeof(segdef));
}

/* the public name, at offset 0 of the segment */
void write_pubdef(char *name)
{
	int length;
	char *p;

	length = strlen(name);
	p = buffer;
	*p++ = PUBDEF;
	*((int *)p)++ = length + 7;
	*p++ = 0;			/* no group */
	*p++ = 1;			/* the segment */
	*p++ = length;
	memcpy(p, name, length);
	p += length;
	*((int *)p)++ = 0;		/* offset */
	*p = 0;				/* type */
	write_record(buffer, length + 10);
}

/* the file itself, in records of 1,024 bytes */
void write_data(void)
{
	unsigned left;
	unsigned offset;
	char *p;
	int count;

	left = filesize;
	offset = 0;
	while (left > 0) {
		count = left < CHUNK ? left : CHUNK;
		p = buffer;
		*p++ = LEDATA;
		*((int *)p)++ = count + 4;
		*p++ = 1;		/* the segment */
		*((int *)p)++ = offset;
		if (read(inhandle, p, count) != count) {
			message = strerror(errno);
			printf("Error reading input file : %s\n", message);
			exit(1);
		}
		write_record(buffer, count + RECORD_EXTRA);
		left -= count;
		offset += count;
	}
}

void write_modend(void)
{
	write_record(modend, sizeof(modend));
}

void usage(void)
{
	printf("\n");
	printf("Syntax:   BGIOBJ  [/F]  <source>  <destination[.OBJ]>  <public name>\n");
	printf("                        <segment-name>  <segment-class>\n");
	printf("\n");
	printf("The <source> parameter is required, the rest is optional.\n");
	printf("/F selects 'far' version (please read the documentation before using /F).\n");
	printf("\n");
	printf("Examples:\n");
	printf("          BGIOBJ        GOTH\n");
	printf("          BGIOBJ   /F   CGA\n");
	printf("          BGIOBJ        HERC.BGI  HERCDRV  _HERC_fdriver  HERC_TEXT\n");
	printf("\n");
	exit(2);
}

/* BGIOBJ [/F] source [destination [public-name [segment-name [segment-class]]]] */
void main(int argc, register char **argv)
{
	char outpath[MAXPATH];
	char inpath[MAXPATH];
	char drive[MAXDRIVE];
	char dir[MAXDIR];
	char outname[MAXFILE];
	char ext[MAXEXT];
	long size;
	int far_version;
	char public[50];
	char name[MAXFILE];
	int first;			/* 1 when argv[1] is an option */

#if defined(BC30)		/* as long as 1.01's: probably changed in the program itself */
	printf("BGI to OBJ Converter  Version 3.0  Copyright (c) 1991  Borland International     \n");
#elif defined(TC101)
	printf("BGI to OBJ Converter  Version 3.0  Copyright (c) 1987, 1990 Borland International\n");
#else
	printf("BGI to OBJ Converter  Version 2.0  Copyright (c) 1987,1988 Borland International\n");
#endif
	if (argc < 2)
		usage();
	first = 0;
	far_version = first;
	if (*argv[1] == '-' || *argv[1] == '/') {
		char option;

		option = argv[1][1];
		if (option != 'f' && option != 'F')
			usage();
		first++;
		far_version++;
		argc--;
	}
	if (argc > 6)
		usage();
	strcpy(inpath, argv[first + 1]);
	strupr(inpath);
	fnsplit(inpath, drive, dir, name, ext);
	if (!ext[0] || argc < 4) {
		int i;
		struct known *k;

		/* bug: a source with an extension is compared by its extension with the known name, so it
		 * is never found: BGIOBJ CGA.BGI ends with "Unknown source filename" */
		for (i = 0; i < KNOWN; i++) {
			k = &known[i];
			if (!strcmp(k->name, name))
				if (!ext[0] || !strcmp(k->name, ext))	/* bug: should be k->ext; see above */
					break;
		}
		if (i == KNOWN) {
			printf("\nUnknown source filename '%s'.\n", argv[first + 1]);
			printf("Please correct, or specify full source filename and public name.\n\n");
			printf("Enter BGIOBJ with no parameters to receive help.\n\n");
			exit(2);
		}
		if (!ext[0])
			fnmerge(inpath, drive, dir, name, k->ext);
		/* without a destination argv[first + 2] is NULL, and the byte at address 0 is 0 */
		if (!*argv[first + 2]) {
			argv[first + 2] = k->name;
			/* bug: "F" goes behind a string constant, over the "." of the ".BGI" or ".CHR" that
			 * follows it. That constant is not used after this. */
			if (far_version)
				strcat(argv[first + 2], "F");
		}
		if (argc < 4) {
			strcpy(public, k->public);
			if (far_version)
				strcat(public, "_far");
		} else
			strcpy(public, argv[first + 3]);
	} else {
		strupr(argv[first + 2]);
		strcpy(public, argv[first + 3]);
	}
	if ((inhandle = open(inpath, O_RDONLY | O_BINARY)) == -1) {
		printf("'%s' : unable to open file\n", inpath);
		exit(1);
	}
	size = filelength(inhandle);
	if (size >= 65536L) {
		printf("Input file is too large. Maximum size = 65535 bytes.\n");
		exit(1);
	}
	filesize = size;
	fnsplit(argv[first + 2], drive, dir, outname, ext);
	if (ext[0])
		strcpy(outpath, argv[first + 2]);
	else
		fnmerge(outpath, drive, dir, outname, ".OBJ");
	if ((outhandle = open(outpath, O_WRONLY | O_CREAT | O_TRUNC | O_BINARY, S_IREAD | S_IWRITE)) == -1) {
		printf("'%s' : unable to open file\n", outpath);
		exit(1);
	}
	if ((buffer = malloc(CHUNK + RECORD_EXTRA)) == NULL) {
		printf("Not enough memory to run BGIOBJ.\n");
		exit(1);
	}
	if (argc > 4) {
		strncpy(segname, argv[first + 4], NAME_LENGTH);
		segname[strlen(segname)] = 0;	/* no effect; the array's last byte is 0 already */
		strupr(segname);
		if (argc > 5) {
			strncpy(classname, argv[first + 5], NAME_LENGTH);
			classname[strlen(classname)] = 0;
			strupr(classname);
		}
	} else if (far_version) {
		char temp[32];

		strcpy(temp, name);
		strcat(temp, segname);
		strcpy(segname, temp);
	}
	write_theadr();
	write_lnames();
	write_segdef();
	if (public[0])
		write_pubdef(public);
	write_data();
	write_modend();
	close(inhandle);
	if (close(outhandle))
		write_error();
	/* bug: %d for an unsigned size: 40,000 bytes are shown as -25536 */
	printf("\n%d bytes from '%s' converted into '%s',\n", filesize, inpath, outpath);
	printf("public name = '%s'", public);
	if (far_version)
		printf(", segment name = '%s'", segname);
	printf(".\n\n");
	exit(0);
}
