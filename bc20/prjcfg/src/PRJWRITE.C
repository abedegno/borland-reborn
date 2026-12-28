/* PRJWRITE.C: writes the settings to the project file, a new one or one that exists. */
/* opts: -ml -d */
#include <stdio.h>
#include <string.h>
#include "PRJCFG.H"

/* Writes the project file's header: the signature, the mark and the version. Returns 1.
 * bug: the middle test says !fwrite(...) == EOF, which is never true, so a mark that did
 * not fit on the disk is not seen here. */
static int near putHeader(char *sig, int version)
{
	int n = strlen(sig) + 1;

	if (!fwrite(sig, n, 1, prjStream) || !fwrite(prjMark, PRJ_MARK_LEN, 1, prjStream) == EOF ||
	    !fwrite(&version, sizeof(version), 1, prjStream))
		error(msgDiskFull);
	return 1;
}

/* The bytes a run of sections takes in the file, with its SEC_END. */
static int near sectionsSize(SECTION *s)
{
	int size = 0;

	for (;;) {
		size = s->size + size + sizeof(SECHEAD);
		if (s->id == SEC_END)
			return size;
		s++;
	}
}

/* Writes a run of sections, with its SEC_END. Returns 1 if the last header could not be
 * written, or 0. */
static int near putSections(SECTION *s)
{
	int failed = 0;

	while (!failed && s->id != SEC_END) {
		failed = !fwrite(s, sizeof(SECHEAD), 1, prjStream) ||
			 !fwrite(s->data, s->size, 1, prjStream);
		if (failed)
			error(msgDiskFull);
		s++;
	}
	failed = !fwrite(s, sizeof(SECHEAD), 1, prjStream);
	return failed;
}

/* Counts the bytes of the sections in the file up to SEC_END, and puts the count in the
 * header they come after; start is where that header is. */
static void near putSize(fpos_t start)
{
	SECHEAD sec = { 0, 0 };
	SECHEAD head;
	int size = 0;

	fsetpos(prjStream, &start);
	fread(&head, sizeof(head), 1, prjStream);
	while (sec.id != SEC_END) {
		fread(&sec, sizeof(sec), 1, prjStream);
		fseek(prjStream, sec.size, SEEK_CUR);
		size = sec.size + size + sizeof(sec);
	}
	fsetpos(prjStream, &start);
	head.size = size;
	fwrite(&head, sizeof(head), 1, prjStream);
}

/* Writes the sections of the table s to the project file. In a file that exists, the
 * settings go over the old ones. Returns 1.
 * bug: in a file that exists this also writes the table's SEC_END after the settings, over
 * the header of the section that follows them, and so cuts off the rest of the project: the
 * transfer items and the project's files. */
static int near putTable(SECTION *s)
{
	fpos_t start;
	fpos_t end;
	int done = 0;

	while (!done) {
		if (s->id == SEC_END) {
			done = !fwrite(s, sizeof(SECHEAD), 1, prjStream);
			break;
		}
		switch (s->id) {
		case SEC_OPTIONS:
			if (!prjExists) {
				s->size = sectionsSize(s->data);
				if (!fwrite(s, sizeof(SECHEAD), 1, prjStream))
					error(msgDiskFull);
				putSections(s->data);
			} else {
				fgetpos(prjStream, &start);
				start -= sizeof(SECHEAD);
				putSections(s->data);
				fgetpos(prjStream, &end);
				putSize(start);
				fsetpos(prjStream, &end);
			}
			break;
		default:
			done = !fwrite(s, sizeof(SECHEAD), 1, prjStream) ||
			       !fwrite(s->data, s->size, 1, prjStream);
			break;
		}
		s++;
	}
	return 1;
}

/* Writes the project file. All the settings are written, those that the configuration file
 * did not have with their values for a new project; the old ones in the file are not read.
 * match: -92 is the value in the code. Nothing uses it. */
int writeProject(void)
{
	int first = 0;

	if (prjExists) {
		if (!checkProject(prjStream))
			error(msgBadProject);
		fseek(prjStream, 4L, SEEK_CUR);	/* past the header of SEC_OPTIONS */
	}
	if (!prjExists)
		putHeader(prjSig, prjVersion);
	putTable(&sections[first]);
	return -92;
}
