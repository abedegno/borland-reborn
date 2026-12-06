/* target: PRJFILE */
/* opts: -ml */
/* PRJFILE.CPP: PrjFile, a project file read and written through stdio, which keeps count of
 * where it is. Each read or write returns 0, or 1 when it fell short. */
#include <stdio.h>
#include "PRJFILE.H"

/* Opens name with fopen mode, at position 0. Returns the stream, or NULL. */
FILE *PrjFile::open(char *name, char *mode)
{
	pos = 0;
	return fp = fopen(name, mode);
}

/* Reads n bytes into buf. */
int PrjFile::read(void *buf, unsigned n)
{
	unsigned got;

	if ((got = fread(buf, 1, n, fp)) < n)
		return 1;
	pos += n;
	return 0;
}

/* Writes n bytes from buf. */
int PrjFile::write(void *buf, unsigned n)
{
	unsigned put;

	if ((put = fwrite(buf, 1, n, fp)) < n)
		return 1;
	pos += n;
	return 0;
}

/* Goes back to the start of the file. */
void PrjFile::rewind()
{
	::rewind(fp);
	pos = 0;
}

/* Skips n bytes forward. Returns fseek's result. */
int PrjFile::skip(unsigned n)
{
	pos += n;
	return fseek(fp, n, SEEK_CUR);
}

/* Goes to offset where. Returns fseek's result. */
int PrjFile::seek(unsigned where)
{
	pos = where;
	return fseek(fp, where, SEEK_SET);
}

/* Closes the file. Returns fclose's result. */
int PrjFile::close()
{
	pos = 0;
	return fclose(fp);
}
