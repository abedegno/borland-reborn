/* opts: -ms -O -Z -k- -y -d */
/* COPY.C: copies files. They are read into memory, as many as fit, and written later, so that the user need
   not change disks for each file */
#include <string.h>
#include <alloc.h>
#include <io.h>
#include "INSTALL.H"
#include "MESSAGES.H"
#include "DOSIO.H"

/* called with the name of a file before it is read, and before it is written */
void (*reading)(char *) = 0;
void (*writing)(char *) = 0;

#define PARTDRIVE	3
#define PARTDIR		80
#define PARTNAME	9
#define PARTEXT		5
char tempfilename[82];		/* temporaryname()'s result */

/* the files in memory */
#define MAXFILES 40
#define NAMESIZE 64
struct file {
	char	name[NAMESIZE];	/* where to write it */
	struct ftime time;
	long	size;
	char far *data;
	long	start;		/* where in the file the data go */
	char	create;		/* the file is new */
	char	part;		/* the bits of the parts of the file that are still to come after this one */
};
int count;			/* how many there are */

/* the files that are being put together from parts */
#define MAXPARTED 8
struct parted {
	char	name[NAMESIZE];
	unsigned char missing;	/* a bit for each part that is not there yet; 0: the entry is free */
};
int freeentry;			/* a free entry that findparted() saw, or -1 */
int full;			/* the files in memory must be written now */
struct parted parteds[MAXPARTED];
int newpart;			/* addparted() made an entry */
struct file heldfiles[MAXFILES];

/* the size of a read or write */
#define CHUNK 0x7c00

#define NO_MEMORY (-9)		/* copyfile() */
#define RESERVED 80		/* memory that is not used for files */

/* throw away the files without data */
void packfiles(void)
{
	register int from, to;

	for (from = 0, to = 0; from < MAXFILES; from++)
		if (heldfiles[from].size > 0)
			heldfiles[to++] = heldfiles[from];
		else if (heldfiles[from].data) {
			farfree(heldfiles[from].data);
			heldfiles[from].data = 0;
		}
	count = to;
}

/* set the functions to call with the name of each file, before it is read and before it is written */
int copyhooks(void (*reader)(char *), void (*writer)(char *))
{
	writing = writer;
	reading = reader;
	return 0;
}

/* throw away all files */
void forgetfiles(void)
{
	register int i;

	for (i = 0; i < MAXFILES; i++)
		if (heldfiles[i].size) {
			farfree(heldfiles[i].data);
			heldfiles[i].size = 0;
		}
	count = 0;
}

/* the entry of the file name, or -1; freeentry gets a free one */
int findparted(char *name)
{
	register int i;

	freeentry = -1;
	for (i = 0; i < MAXPARTED; i++)
		if (parteds[i].missing) {
			if (stricmp(name, parteds[i].name) == 0)
				return i;
		} else if (freeentry == -1)
			freeentry = i;
	return -1;
}

/* note that the file name comes in parts, if it is not noted yet. Returns the bits of the parts that are
   missing, or -1: too many files are in parts */
int addparted(register char *name)
{
	int i;

	newpart = 0;
	if ((i = findparted(name)) != -1)
		return parteds[i].missing;
	if (freeentry == -1)
		return -1;
	newpart = 1;
	strcpy(parteds[freeentry].name, name);
	return parteds[freeentry].missing = 0xff;
}

/* a part of the file has been written. Returns what is still missing; 0: the file is complete */
int partwritten(char *name, int part)
{
	int i;

	if ((i = findparted(name)) == -1)
		return 0;
	return parteds[i].missing &= part;
}

/* the name a file has until it is complete */
char *temporaryname(char *path)
{
	char drive[PARTDRIVE];
	char name[PARTNAME];
	char dir[PARTDIR];

	fnsplit(path, drive, dir, name, 0);
	fnmerge(tempfilename, drive, dir, name, ".$$$");
	return tempfilename;
}

/* copy a file. When part is set, from starts with four bytes: which part it is, and where its data go in the
   file to. Without names, write the files that are still in memory. Returns 0, or NO_MEMORY. heldfiles[count]
   is the entry that is being filled */
int copyfile(char *from, char *to, int part)
{
	int out;
	long left;
	long writeleft;
	unsigned chunk;
	unsigned writechunk;
	char huge *data;
	long position;		/* where in the file to we are */
	char more;		/* the file from does not fit in memory; there is more of it */
	long first;		/* where in the file to from starts */
	register int in;

	in = 0;
	out = 0;
	position = 0;
	more = 0;
	/* a part of a file: what it says about itself is in front of the data */
	if (part) {
		if (guarded()) {
			if (in != -1)
				dosclose(in);
			ask(err_read, from, 0, key_continue, key_abort_esc);
			heldfiles[count].size = 0;
			packfiles();
			return 0;
		}
		in = dosopen(from, OPEN_READ);
		dosread(in, &heldfiles[count].part, 1);
		dosread(in, &position, 3);
		dosclose(in);
		first = position - 4;
		addparted(to);
		heldfiles[count].create = newpart;
		unguard();
	} else {
		first = 0;
		heldfiles[count].start = 0;
		heldfiles[count].create = 1;
		heldfiles[count].part = 0;
	}
	do {
		full = 0;
		/* read the file, or as much of it as there is memory for */
		if (from) {
			long memory;

			in = -1;
			if (reading && !more)
				(*reading)(from);
			if (guarded()) {
				if (in != -1)
					dosclose(in);
				ask(err_read, from, 0, key_continue, key_abort_esc);
				heldfiles[count].size = 0;
				packfiles();
				return 0;
			}
			in = dosopen(from, OPEN_READ);
			if (more || part) {
				dosseek(in, position - first, FROM_START);
				heldfiles[count].start = position;
				if (more)
					heldfiles[count].create = 0;
			}
			more = 0;
			strcpy(heldfiles[count].name, to);
			heldfiles[count].size = filelength(in) - position + first;
			memory = farcoreleft() - RESERVED;
			if (heldfiles[count].size > memory) {
				heldfiles[count].size = memory < 0 ? 0 : memory;
				full = 1;
				more = 1;
				heldfiles[count].start = position;
			}
			if ((heldfiles[count].data = farmalloc(heldfiles[count].size + 1)) == 0)
				return NO_MEMORY;
			left = heldfiles[count].size;
			data = heldfiles[count].data;
			do {
				if (left < CHUNK) {
					chunk = left;
					left = 0;
				} else {
					chunk = CHUNK;
					left -= CHUNK;
				}
				dosread(in, data, chunk);
				data += chunk;
			} while (left);
			if (getftime(in, &heldfiles[count].time) == -1)
				rethrow();
			dosclose(in);
			unguard();
		} else {
			full = 1;
			count--;
		}
		/* write the files when memory or the table is full, or when the caller wants it */
		if (++count >= MAXFILES)
			full = 1;
		if (full) {
			register int i;

			for (i = 0; i < count; i++) {
				int mode;
				int missing;

				if (writing && (more == 0 || count - 1 != i))
					(*writing)(heldfiles[i].name);
				out = -1;
				if (guarded()) {
					if (out != -1) {
						if (out)
							dosclose(out);
						dosdelete(temporaryname(heldfiles[i].name));
					}
					if (guarded()) {
						heldfiles[i].size = 0;
						farfree(heldfiles[i].data);
						heldfiles[i].data = 0;
						rethrow();
					}
					ask(err_write, filepart(heldfiles[i].name) + 1, 0, key_continue, key_abort_esc);
					unguard();
					heldfiles[i].size = 0;
					farfree(heldfiles[i].data);
					heldfiles[i].data = 0;
					continue;
				}
				makepath(heldfiles[i].name);
				if (heldfiles[i].create)
					mode = OPEN_CREATE;
				else
					mode = OPEN_WRITE;
				out = dosopen(temporaryname(heldfiles[i].name), mode);
				if (dosseek(out, heldfiles[i].start, FROM_START) != heldfiles[i].start)
					rethrow();
				/* the last file goes on: keep its entry for the rest */
				if (count - 1 == i && more) {
					position += heldfiles[i].size;
					heldfiles[0] = heldfiles[i];
				}
				writeleft = heldfiles[i].size;
				data = heldfiles[i].data;
				do {
					if (writeleft < CHUNK) {
						writechunk = writeleft;
						writeleft = 0;
					} else {
						writechunk = CHUNK;
						writeleft -= CHUNK;
					}
					if (doswrite(out, data, writechunk) != writechunk)
						ask(err_diskfull, 0, key_esc, 0, 0);
					data += writechunk;
				} while (writeleft);
				if (setftime(out, &heldfiles[i].time) == -1)
					rethrow();
				dosclose(out);
				missing = partwritten(heldfiles[i].name, heldfiles[i].part);
				/* a file that is complete gets its name; an old one makes room for it */
				if ((count - 1 != i || !more) && missing == 0) {
					out = 0;
					if (!guarded()) {
						dosdelete(heldfiles[i].name);
						unguard();
					}
					dosrename(heldfiles[i].name, temporaryname(heldfiles[i].name));
				}
				out = -1;
				heldfiles[i].size = 0;
				farfree(heldfiles[i].data);
				heldfiles[i].data = 0;
				unguard();
			}
			count = 0;
		}
	} while (more);
	return 0;
}
