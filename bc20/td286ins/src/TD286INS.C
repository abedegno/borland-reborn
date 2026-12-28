/* opts: -ml */
/* TD286INS.C: TD286INS 1.0, which fits TD286.EXE, Turbo Debugger for the 286's protected mode, to
 * the machine it runs on.
 *
 * TD286.EXE has a database of machines, by BIOS checksum, with how each one enables and disables
 * A20 and gets back from protected mode. TD286INS finds that database in TD286.EXE
 * ("!!MACHINE_DB!!"), has ANALYZE.ASM work out this machine's entry, writes it into a free slot, and
 * appends it to a .DB file for Borland. TKINST (../../tkinst) is the next version of the program.
 *
 * TD286INS.EXE keeps no symbols: the names are descriptive. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <fcntl.h>
#include <io.h>
#include <errno.h>

/* in ANALYZE.ASM */
extern int quiet;
extern int switchtime;
extern char machinename[];
extern int analyze(unsigned char *entry, unsigned char *db, int count);
extern int checkcpu(void);
extern long bioschecksum(void);

/* match: the compiler puts the uninitialised variables in the order of a sum over their names */
char copyrighttext[80];		/* the BIOS's copyright message, and its version, from the ROM */
char *romcopyright = copyrighttext;
char versiontext[80];
char dbfile[80];		/* the .DB file's name */
int timeit;			/* -t: report the switch time (ANALYZE.ASM reads it too) */
/* the .DB file name (no extension); 0 for none. ANALYZE.ASM reads it to decide whether to
 * ask for the machine's name, and clears it when the machine is already in the database. */
char *dbname = 0;

/* -h, -? or an unknown option: the help screen, then exit */
void usage(void)
{
	printf("\nSyntax: TD286INS [options]\n\n");
	printf("  -h,-?        Show this help screen\n");
	printf("  -g           Just check the database\n");
	printf("  -a           Analyze only, don't try to configure\n");
	printf("  -v           Verbose mode\n");
	printf("  -x           Don't try to update\n");
	printf("  -t           Report switch time\n");
	printf("  -c           Don't delete checkpoint file\n");
	printf("  -s           Just show the settings for this machine\n");
	printf("  -f<string>   Force characteristic string to TD286\n");
	printf("               (format is ee/dd/ss/ffff/oooo )\n");
	exit(0);
}

/* -X with letter *opt: (char *)-1 when the current argument is not it; else its value
 * (hasarg), or 0. "-ab" is taken as -a, then -b. */
char *option(char ***argvp, int *argcp, char *opt, int hasarg)
{
	if (***argvp != '-' || (**argvp)[1] != *opt)
		return (char *)-1L;
	else if (hasarg) {
		if ((**argvp)[2])
			return **argvp + 2;
		else {
			--*argcp;
			return *++*argvp;
		}
	} else if ((**argvp)[2]) {
		(**argvp)[1] = '-';
		(**argvp)++;
		*argvp -= 1;
		++*argcp;
	}
	return 0;
}

/* a .DB name: quotes dropped, upper case, at most 8 characters. Not called: TKINST's option -d
 * uses it.
 * bug: p[-1] = *p++ copies each character onto itself (the compiler increments p before it stores), so
 * the opening quote stays; the closing one ends the name. */
void fixname(char *s)
{
	char *p;

	if (*s == '"')
		for (p = s + 1; p[-1] != 0; p[-1] = *p++)
			if (p[-2] == '"')
				p[-2] = 0;
	for (p = s; *p != 0; p++)
		*p = toupper(*p);
	if (strlen(s) > 8)
		s[8] = 0;
}

/* the options into the variables main() passes; -v clears *quietp, -c clears *delcheck. -3 is not in
 * the help. kernel and dbnamep are not set: TKINST has options for them. */
void parseargs(int argc, char **argv, char **kernel, int *analyzeonly, int *quietp,
	char **dbnamep, int *showset, int *reporttimep, int *delcheck, char **force,
	int *noupdate, int *opt3, int *checkdb)
{
	char *s;

	*analyzeonly = *reporttimep = *noupdate = *opt3 = *showset = *checkdb = 0;
	*quietp = *delcheck = 1;
	while (argv++, --argc) {
		if (option(&argv, &argc, "a", 0) != (char *)-1L)
			*analyzeonly = 1;
		else if (option(&argv, &argc, "v", 0) != (char *)-1L)
			*quietp = 0;
		else if (option(&argv, &argc, "t", 0) != (char *)-1L)
			*reporttimep = 1;
		else if (option(&argv, &argc, "s", 0) != (char *)-1L)
			*showset = 1;
		else if (option(&argv, &argc, "g", 0) != (char *)-1L)
			*checkdb = 1;
		else if (option(&argv, &argc, "c", 0) != (char *)-1L)
			*delcheck = 0;
		else if (option(&argv, &argc, "x", 0) != (char *)-1L)
			*noupdate = 1;
		else if ((s = option(&argv, &argc, "f", 1)) != (char *)-1L)
			*force = s;
		else if (option(&argv, &argc, "3", 0) != (char *)-1L)
			*opt3 = 1;
		else
			usage();
	}
}

/* the file position just past "!!MACHINE_DB!!" in TD286.EXE, or -1.
 * bug: a character that breaks off a match is not looked at as the first of a new one, so the marker is
 * missed behind another '!'. */
long finddb(int fd)
{
	char *p;
	char *marker = "!!MACHINE_DB!!";
	char *m;
	char buf[256];
	int n;

	m = marker;
	while ((n = read(fd, buf, 256)) > 0)
		for (p = buf; n--; p++)
			if (*p == *m) {
				m++;
				if (*m == 0)
					return lseek(fd, 0L, SEEK_CUR) - n;
			} else
				m = marker;
	return -1L;
}

/* words that a BIOS copyright message and a version string start near, the best ones first */
char *copyrightwords[] = {
	"Copyright", "COPYRIGHT", "IBM", "Phoenix", "Award", "AMI", "CHIPS", "DTK", "Version",
	"version", "BIOS", "\0"
};
char *versionwords[] = {
	"Version", "version", "BIOS", "Copyright", "COPYRIGHT", "IBM", "Phoenix", "Award", "AMI",
	"CHIPS", "DTK", "\0"
};

/* copies the printable text around the first key in the BIOS ROM (segment F000) into out */
void findrom(char *key, char *out)
{
	unsigned long p;
	char *q;
	char *start;

	*out = 0;
	start = out;
	for (p = 0xF0000000L; p < 0xF000FFFFL; ) {
		if ((q = strstr((char *)p, key)) == 0) {
			if (*(char *)p == 0)
				p++;
			else
				p += strlen((char *)p);
		} else {
			while (q[-1] >= ' ' && q[-1] <= '~')
				q--;
			while (*q >= ' ' && *q <= '~' && (long)(unsigned)out - (unsigned)start < 80)
				*out++ = *q++;
			break;
		}
	}
	*out = 0;
}

/* the BIOS's copyright message: the text around the first of copyrightwords[] in the ROM */
void findcopyright(char *out)
{
	char **n;

	for (n = copyrightwords; **n != 0; n++) {
		findrom(*n, out);
		if (*out != 0)
			break;
	}
}

/* the BIOS's version: the text around the first of versionwords[] in the ROM */
void findversion(char *out)
{
	char **n;

	for (n = versionwords; **n != 0; n++) {
		findrom(*n, out);
		if (*out != 0)
			break;
	}
}

/* A database entry (16 bytes): A20 enable and disable methods, the shutdown method, two
 * words of flags, the BIOS checksum (7), and three more fields (11, 12, 14). */
void showchar(unsigned char *c)
{
	if (quiet == 0) {
		printf("\n\tEnable A20 method:      %02X\n", c[0]);
		printf("\tDisable A20 method:     %02X\n", c[1]);
		printf("\tShutdown method:        %02X\n", c[2]);
		printf("\tShutdown flags:       %04X\n", *(int *)(c + 3));
		printf("\tOther flags:          %04X\n", *(int *)(c + 5));
		printf("\tBIOS checksum:    %08lX\n", *(long *)(c + 7));
		printf("\n");
	}
}

/* -t: the time of one switch. switchtime is the seconds that 32,000 switches took. */
void showtime(void)
{
	long ticks = 32000L;

	printf("\n  Protected mode switch time: %ld usec\n", switchtime * 1000000L / ticks);
	printf("  (For comparison only.  Your actual switch time may vary.)\n");
}

/* -f: an entry's methods and flags from "ee/dd/ss/ffff/oooo" (hex) */
void parsechar(char *s, unsigned char *c)
{
	int e, d, sh, f, o;

	if (sscanf(s, "%2x/%2x/%2x/%4x/%4x", &e, &d, &sh, &f, &o) < 5) {
		printf("Invalid characteristic string.\n");
		exit(1);
	} else {
		c[0] = e;
		c[1] = d;
		c[2] = sh;
		*(int *)(c + 3) = f;
		*(int *)(c + 5) = o;
	}
}

/* opens the kernel file (TD286.EXE; there is no option for another name) for update; -1 on failure */
int openkernel(char **name)
{
	int fd;

	if (*name == 0)
		*name = "TD286.EXE";
	fd = open(*name, O_RDWR | O_BINARY);
	return fd;
}

/* writes the entry to NAME.DB, with the machine's name and the texts from its BIOS.
 * bug: < 0 compares fopen's pointer by its offset as unsigned, so it is never true, and a failure
 * goes on to write through NULL. */
void writedb(char *name, char *machine, unsigned char *c, int first, char *copyright, char *version)
{
	FILE *f;

	dbfile[0] = 0;
	if ((f = fopen(strupr(strcat(strcpy(dbfile, name), ".DB")), "w")) < 0) {
		printf("Can't open .db file.\n");
		exit(1);
	}
	fprintf(f, "; %s\n", machine);
	fprintf(f, "db_entry 0%02Xh 0%02Xh 0%02Xh 0%04Xh 0%04Xh 0%08lXh 0%02Xh 0%04Xh 0%04Xh\n",
		c[0], c[1], c[2], *(int *)(c + 3), *(int *)(c + 5), *(long *)(c + 7), c[11],
		*(int *)(c + 12), *(int *)(c + 14));
	fprintf(f, "; %s\n", copyright);
	fprintf(f, "; %s\n", version);
	fclose(f);
}

/* writes the database (count 16-byte entries) back into TD286.EXE at pos, and closes it */
void writekernel(int fd, long pos, unsigned char *db, int count)
{
	if (lseek(fd, pos, SEEK_SET) == -1L)
		printf("\nSeek error %d\n", errno);
	if (write(fd, db, count << 4) == -1)
		printf("\nWrite error %d\n", errno);
	if (close(fd) == -1) {
		printf("\nError closing TD286.EXE: %d.\n", errno);
		exit(1);
	}
}

/* -a analyzes only. Otherwise TD286INS finds the database in TD286.EXE and this machine's
 * slot (its checksum or the first free entry), then shows it (-s), checks it (-g),
 * forces it (-f), or analyzes the machine and writes the entry to TD286.EXE and to
 * <checksum>.DB.
 * bug: -x (don't update) counts only with -a. */
void main(int argc, char **argv)
{
	int fd;
	char *kernel;
	int done;
	int count;
	int i;
	int result;
	long dbpos;
	int analyzeonly;
	int delcheck;
	int noupdate;
	int opt3;
	int showset;
	int checkdb;
	char *force;
	unsigned char *db;
	unsigned char *entry;
	long checksum;
	char buf[80];

	printf("TD286INS  Version 1.0  Copyright (c) 1990 Borland International\n");
	kernel = force = 0;
	parseargs(argc, argv, &kernel, &analyzeonly, &quiet, &dbname, &showset, &timeit,
		&delcheck, &force, &noupdate, &opt3, &checkdb);
	if (opt3 && !checkcpu())
		exit(0);
	if (analyzeonly) {
		if (dbname == 0 && !noupdate)
			dbname = "ECSDATA";
		entry = malloc(16);
		if ((result = analyze(entry, db, 0)) == 0)	/* db is not set; with count 0 it is not read */
			showchar(entry);
		else if (result < 0)
			printf("\nUnable to make a conclusive analysis of this machine.\n");
		findcopyright(romcopyright);
		findversion(versiontext);
		if (dbname)
			writedb(dbname, machinename, entry, 0, romcopyright, versiontext);
		if (timeit)
			showtime();
		if (delcheck)
			unlink("__CFGCK.DAT");
		exit(0);
	}
	fd = openkernel(&kernel);
	if (fd == -1) {
		if (showset) {
			printf("BIOS checksum is %8lx.\n", bioschecksum());
			exit(0);
		}
		switch (errno) {
		case EACCES:
			printf("Cannot access %s.\n", kernel);	/* bug: no break: prints the next message too */
		case ENOENT:
			printf("Cannot find %s.\n", kernel);
		}
		exit(1);
	}
	dbpos = finddb(fd);
	if (dbpos == -1L) {
		printf("Cannot find machine database in %s.\n", "TD286.EXE");
		exit(1);
	}
	lseek(fd, dbpos, SEEK_SET);
	read(fd, &count, 2);
	dbpos += 2;
	db = malloc(count << 4);
	if (db)
		read(fd, db, count << 4);
	else {
		printf("Could not allocate memory.\n");
		exit(1);
	}
	checksum = bioschecksum();
	for (i = 0, entry = db; i < count; entry += 16, i++)
		if (*entry == 0 || *(long *)(entry + 7) == checksum)
			break;
	if (i == count) {
		printf("No free entries in database.\n");
		exit(1);
	}
	if (checkdb) {
		if (*(long *)(entry + 7) == checksum) {
			printf("Machine already in TD286's database.\n");
			exit(0);
		} else {
			printf("Machine not in database (%8lx).\n", checksum);
			exit(1);
		}
	}
	if (showset) {
		if (*(long *)(entry + 7) == checksum) {
			printf("Current database entry for this machine:\n");
			quiet = 0;
			showchar(entry);
		} else
			printf("Machine not in database (%8lx).\n", checksum);
		exit(0);
	}
	if (force) {
		parsechar(force, entry);
		*(long *)(entry + 7) = bioschecksum();
		writekernel(fd, dbpos, db, count);
		printf("\n%s updated.\n", kernel);
		exit(0);
	}
	done = analyze(entry, db, count);
	if (delcheck)
		unlink("__CFGCK.DAT");
	if (done == 0) {
		writekernel(fd, dbpos, db, count);
		dbname = ultoa(checksum, buf, 16);
		findcopyright(romcopyright);
		findversion(versiontext);
		writedb(dbname, machinename, entry, 1, romcopyright, versiontext);
		if (timeit)
			showtime();
		showchar(entry);
		printf("%s updated.\n", kernel);
		printf("The file %s contains a copy of this machine's\n", dbfile);
		printf("information that is stored in TD286.EXE.  Please send\n");
		printf("this file to Borland International so that we can include\n");
		printf("this machine's information in later versions of TD286.\n");
		exit(0);
	} else if (done == 1) {
		printf("Machine already in TD286's database.\n");
		exit(0);
	} else if (done == 2)
		exit(0);
	else if (done == -1) {
		printf("\nUnable to make a conclusive analysis of this machine.\n");
		exit(0);
	}
}
