/* opts: -mm -O -d */
/* opts30: -mm -O -Z -d */
/* WRITEOPT.C: -w, which writes the options into the program file */
#include <stdio.h>
#include <string.h>
#include <dos.h>
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include "REMOTE.H"

#ifdef BC30
#define MAXPROGRAM	40000U	/* bytes; must be a whole number of paragraphs */
#else
#define MAXPROGRAM	32000
#endif
#define PARAS_64K	0x1000

#ifdef BC30
static unsigned imageSize;	/* match: the compiler puts these two in the opposite order */
static char *image;		/* the program file; a DOS block, reached through ds */
#else
static char *image;		/* the program file; a DOS block, reached through ds */
static unsigned imageSize;
#endif

/* gives the memory for the program file back */
void far release(void)
{
	if (image)
		freemem(((unsigned)image >> 4) + _DS);
}

/* ends the program */
void far writeFailed(char *message)
{
	release();
	fatal(message);
}

/* reads a line of input.
   bug: at the end of the input nothing is read, and the byte before line is changed */
static void near pascal readLine(char *line)
{
	int length;

	length = read(0, line, 80);
	line[length - 1] = 0;
}

/* asks for a file and writes the options into it. If it does not exist it becomes a copy of this
   program first. */
void far pascal writeOptions(char *program)
{
	char matched;
	char *p;
	int length;
	int old;
	char name[128];
	int file;

	length = strlen(options.signature) + 1;
	if (allocmem(MAXPROGRAM / 16, (unsigned *)&old) != -1 || (unsigned)old + MAXPROGRAM / 16 > _DS + PARAS_64K)	/* ds must reach it all */
		writeFailed("Not enough memory");
	image = (char *)(((unsigned)old - _DS) << 4);
	printf("Enter program file name to modify");
	printf(*program ? " [%s]: " : ": ", program);
	readLine(name);
	if (name[0] == 0)
		strcpy(name, program);
	if ((file = open(name, O_RDWR | O_BINARY)) < 0) {
		if ((old = open(program, O_RDONLY | O_BINARY)) < 0)
			writeFailed("Can't open original exe file");
		if ((file = open(name, O_RDWR | O_CREAT | O_TRUNC | O_BINARY, S_IWRITE)) < 0)
			writeFailed("Can't create new exe file");
		if ((imageSize = read(old, image, MAXPROGRAM)) == MAXPROGRAM)
			writeFailed("Program too big");
#ifdef BC30
		if (imageSize == -1)
#else
		if (imageSize <= 0)		/* bug: imageSize is unsigned, so -1 for an error passes */
#endif
			writeFailed("Error reading from old exe file");
		if (write(file, image, imageSize) != imageSize)
			writeFailed("Error writing to new exe file (disk may be full)");
		close(old);
#ifndef BC30
		(void)0;	/* match: keeps this end apart from the other branch's */
#endif
	} else if ((imageSize = read(file, image, MAXPROGRAM)) == MAXPROGRAM)
		writeFailed("Program too big");
	matched = 0;
	p = image;
	while (image + imageSize > p) {
		if (*p++ == options.signature[matched])
			matched++;
		else
			matched = 0;
		if (matched == length) {
			lseek(file, (long)(p - image), SEEK_SET);
			write(file, &options.port, 1);
			write(file, &options.speed, 1);
#ifdef BC30
			write(file, &options.link, 1);
#ifndef REMOTE
			write(file, options.localName, sizeof options.localName);
#endif
			write(file, options.remoteName, sizeof options.remoteName);
#endif
			close(file);
			release();
			quit(0);
		}
	}
	writeFailed("Can't modify exe file");
}
