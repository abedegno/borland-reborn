/* CONFIG.C: reads and writes sections of the configuration file. CONFIG.H has the format. */
/* opts: -mc -N -d -K -O -Z -G -y */
/* opts101: -mc -d -K -O -Z -G */
#include <stdio.h>
#include <string.h>
#include <dir.h>
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "TEMC.H"
#include "CONFIG.H"

char signature[] = "Turbo C Configuration File \x1A";
char tempExt[] = ".$$$";
char mark[] = { 1, 0x0D, 0x12, 0x17, 1, 0x1A, 0 };

#define COPY_SIZE 1024

char workFile[80];		/* the name of the new file; see tempName() */
char copyBuffer[2048];		/* only the first COPY_SIZE bytes are used */

/* Copies one section, its header and its data. */
int copySection(int from, int to)
{
	SECHEAD head;
	unsigned n;

	if (read(from, &head, sizeof head) != sizeof head)
		return CFG_READ;
	if (write(to, &head, sizeof head) != sizeof head)
		return CFG_WRITE;
	while (head.size > 0) {
		if (head.size < COPY_SIZE) {
			n = head.size;
			head.size = 0;
		} else {
			n = COPY_SIZE;
			head.size -= COPY_SIZE;
		}
		if (read(from, copyBuffer, n) != n)
			return CFG_READ;
		if (write(to, copyBuffer, n) != n)
			return CFG_WRITE;
	}
	return CFG_OK;
}

/* Copies sections until one with the given id, and leaves from at its header; returns CFG_OK.
 * If there is none, copies the SEC_END too and returns CFG_NONE. The sections inside a
 * SEC_GROUP are copied, and searched, in the same way.
 * bug: a section found inside a SEC_GROUP returns through all levels, and then writeSection()'s
 * second call stops at the SEC_END of the group. The rest of the file is lost. */
int copyUntil(int from, int to, int id)
{
	SECHEAD head;
	int status;

	if (read(from, &head, sizeof head) != sizeof head)
		return CFG_READ;
	while (head.id != id && head.id != SEC_END) {
		if (head.id == SEC_GROUP) {
			if (write(to, &head, sizeof head) != sizeof head)
				return CFG_WRITE;
			if ((status = copyUntil(from, to, id)) != CFG_NONE)
				return status;
		} else {
			lseek(from, -(long)sizeof(SECHEAD), SEEK_CUR);
			if ((status = copySection(from, to)) != CFG_OK)
				return status;
		}
		if (read(from, &head, sizeof head) != sizeof head)
			return CFG_READ;
	}
	lseek(from, -(long)sizeof(SECHEAD), SEEK_CUR);
	if (head.id != SEC_END && head.id == id)
		return CFG_OK;
	if ((status = copySection(from, to)) != CFG_OK)
		return status;
	return CFG_NONE;
}

/* Goes past one section. */
int skipSection(int file)
{
	SECHEAD head;

	if (read(file, &head, sizeof head) != sizeof head)
		return CFG_READ;
	lseek(file, (long)head.size, SEEK_CUR);
	return CFG_OK;
}

/* Writes a section: its header, and head->size bytes of data. */
int putSection(int file, HEAD_ARG, char *data)
{
	if (write(file, &HEAD, sizeof(SECHEAD)) != sizeof(SECHEAD))
		return CFG_WRITE;
	if (write(file, data, HEAD.size) != HEAD.size)
		return CFG_WRITE;
	return CFG_OK;
}

/* Makes the name of the new file: the same as name, but with the extension .$$$. */
char *tempName(char *name)
{
	char drive[MAXDRIVE], dir[MAXDIR], file[MAXFILE];

	fnsplit(name, drive, dir, file, NULL);
	fnmerge(workFile, drive, dir, file, tempExt);
	return workFile;
}

/* Is it a configuration file of the right version? Leaves file at the first section. */
int checkHeader(int file)
{
	char text[82];
	int version;

	if (read(file, text, sizeof signature) == sizeof signature) {
		if (memcmp(text, signature, sizeof signature) != 0)
			return CFG_FORMAT;
		if (read(file, text, sizeof mark) != sizeof mark)
			return CFG_READ;
		if (memcmp(text, mark, sizeof mark) != 0)
			return CFG_FORMAT;
		if (read(file, &version, sizeof version) != sizeof version)
			return CFG_READ;
		if ((version & 0xFF00) != CONFIG_VERSION)
			return CFG_FORMAT;
	} else
		return CFG_FORMAT;
	return CFG_OK;
}

/* Checks the header of from, and writes a new one to to. */
int copyHeader(int from, int to)
{
	int version;

#ifdef TC101
	/* bug: a return is missing. It does no harm, as readSection() has refused such a file. */
	if (checkHeader(from) != CFG_OK)
		CFG_FORMAT;
#else
	if (checkHeader(from) != CFG_OK)
		return CFG_FORMAT;
#endif
	if (write(to, signature, sizeof signature) != sizeof signature)
		return CFG_WRITE;
	if (write(to, mark, sizeof mark) != sizeof mark)
		return CFG_WRITE;
	version = CONFIG_VERSION;
	if (write(to, &version, sizeof version) != sizeof version)
		return CFG_WRITE;
	return CFG_OK;
}

/* Gives up: closes both files and deletes the new one. */
void abandon(int from, int to, char *name)
{
	close(from);
	close(to);
	unlink(tempName(name));
}

/* Puts a section into the file, in place of the one with the same id: writes a new file next to
 * the old one, and then gives it the old one's name.
 * bug: in a file without such a section, the new one goes after the SEC_END, as copyUntil()
 * has copied that already. Nothing that reads the file up to its SEC_END finds it, readSection()
 * included, and each run adds another.
 * bug: errors before the section are not looked at. After a CFG_READ or CFG_WRITE from the first
 * copyUntil(), the section is written all the same. */
int writeSection(char *name, HEAD_ARG, char *data)
{
	int from;
	int mode;
	int status;		/* match: before to, or BCC gives them each other's places */
	int to;

	mode = _fmode;
	_fmode = O_BINARY;
	from = open(name, O_RDONLY);
	if ((to = creat(tempName(name), S_IREAD | S_IWRITE)) == -1) {
		_fmode = mode;
		return CFG_OPEN;
	}
	_fmode = mode;
	if ((status = copyHeader(from, to)) != CFG_OK) {
		abandon(from, to, name);
		return status;
	}
	if ((status = copyUntil(from, to, HEAD.id)) == CFG_OK) {
		if ((status = skipSection(from)) != CFG_OK) {
			abandon(from, to, name);
			return status;
		}
	}
	if ((status = putSection(to, section, data)) != CFG_OK) {
		abandon(from, to, name);
		return status;
	}
	if ((status = copyUntil(from, to, SEC_END)) != CFG_OK && status != CFG_NONE) {
		if (status == CFG_READ) {	/* no SEC_END in the old file */
			HEAD.size = 0;
			HEAD.id = SEC_END;
			putSection(to, section, NULL);
		} else {
			abandon(from, to, name);
			return status;
		}
	}
	close(from);
	close(to);
	unlink(name);
	rename(tempName(name), name);
	return CFG_OK;
}

/* Reads the data of a section into memory. If that cannot be done, returns NULL, with the
 * reason in *status. It does not look inside a SEC_GROUP.
 * bug: read() is not checked. At the end of a file without a SEC_END, head keeps what it had.
 * bug: a section that is larger than the rest of the file leaves the file open.
 * bug: does not put _fmode back. */
char *readSection(char *name, ID_ARG, int *status)
{
#ifdef TC101
	int mode;		/* never used again */
#endif
	SECHEAD head;
	char *data;
	long length;
	int file;

#ifdef TC101
	mode = _fmode;
#endif
	_fmode = O_BINARY;
	if ((file = open(name, O_RDONLY)) == -1) {
		*status = CFG_OPEN;
		return NULL;
	}
	length = lseek(file, 0L, SEEK_END);
	lseek(file, 0L, SEEK_SET);
	if (checkHeader(file) != CFG_OK) {
		close(file);
		*status = CFG_FORMAT;
		return NULL;
	}
	do {
		read(file, &head, sizeof head);
		if (lseek(file, 0L, SEEK_CUR) + head.size > length) {
			*status = CFG_FORMAT;
			return NULL;
		}
		if (head.id == WANTED) {
			data = allocate(head.size);
			read(file, data, head.size);
			close(file);
			*status = CFG_OK;
			return data;
		}
		lseek(file, (long)head.size, SEEK_CUR);
	} while (head.id != SEC_END);
	*status = CFG_NONE;
	close(file);
	return NULL;
}

#ifndef TC101
/* Makes a new file that has only the header: not even a SEC_END. */
void createConfig(char *name)
{
	int file;
	int mode;
	int version;

	mode = _fmode;
	_fmode = O_BINARY;
	if ((file = creat(name, S_IREAD | S_IWRITE)) == -1) {
		_fmode = mode;
		return;
	}
	_fmode = mode;
	write(file, signature, sizeof signature);
	write(file, mark, sizeof mark);
	version = CONFIG_VERSION;
	write(file, &version, sizeof version);
	close(file);
}
#endif
