/* opts: -ms */
/* opts101: -ml */
/* PRJWRITE.C: writes the Borland C++ 2.0 project file. */
#include <stdio.h>
#include <string.h>
#include "PRJFILE.H"
#include "PRJCNVT.H"

static char prjsig[] = "Turbo C Project File \x1a";
static char prjsig2[] = "\x01\r\x12\x17\x01\x1a";

int nostrings[4];		/* the strings[] of every FILEREC: never set, so 0 */
long filespos;			/* where the SECTION of the files is */

/* writes the signature and the version at the start of the file */
void write_header(FILE *fp)
{
	int version;

	fseek(fp, 0L, SEEK_SET);
	if (fwrite(prjsig, sizeof prjsig, 1, fp))
		if (fwrite(prjsig2, sizeof prjsig2, 1, fp)) {
			version = PRJ_VERSION;
			if (fwrite(&version, 1, sizeof version, fp))
				return;
		}
	error(msg_diskfull);
}

/* writes the record of one file; returns 1, or 0 when it could not */
int write_record(char *name, FILE *fp, int flags)
{
	FILEREC rec;

	memset(&rec, 0, sizeof rec);
	rec.flags = flags;
	rec.unused1 = 0;
	rec.stamp1 = -1;
	rec.stamp2 = -1;
	rec.stamp3 = -1;
	rec.unused2 = 0;
	rec.unused3 = 0;
	strcpy(rec.name, name);
	memcpy(rec.strings, nostrings, sizeof rec.strings);
	return fwrite(&rec, sizeof rec, 1, fp);
}

/* begins the section of files, with a size that end_files() corrects */
void begin_files(FILE *fp)
{
	SECTION sect;

	sect.id = SECT_FILES;
	sect.size = 0;
	filespos = ftell(fp);
	fwrite(&sect, sizeof sect, 1, fp);
}

/* adds a file to the project */
void write_file(char *name, FILE *fp)
{
	if (!write_record(name, fp, FILE_ADDED))
		error(msg_diskfull);
}

/* ends the section of files with the last record, and writes its size */
void end_files(FILE *fp)
{
	SECTION sect;
	long pos;

	if (!write_record("", fp, FILE_LAST))
		error(msg_diskfull);
	sect.id = SECT_FILES;
	sect.size = (pos = ftell(fp)) - filespos - sizeof sect;
	fseek(fp, filespos, SEEK_SET);
	fwrite(&sect, sizeof sect, 1, fp);
	fseek(fp, pos, SEEK_SET);
}

/* writes the section that ends the file */
void write_end(FILE *fp)
{
	SECTION sect;

	sect.id = END_ID;
	sect.size = 0;
	if (!fwrite(&sect, sizeof sect, 1, fp))
		error(msg_diskfull);
}

/* writes the options read from the configuration file, and the END_ID after them (the last
 * entry of the table) */
void write_options(FILE *fp)
{
	SECTION sect;
	int i = 0;
	OPTION *opt;

	sect.id = SECT_OPTIONS;
	sect.size = 0;
	fwrite(&sect, sizeof sect, 1, fp);
	do {
		opt = &prjoptions[i];
		fwrite(opt, sizeof(SECTION), 1, fp);
		fwrite(opt->data, opt->size, 1, fp);
		i++;
	} while (opt->id != END_ID);
}
