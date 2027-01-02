/* in 3.0: 68 at 0000 */
/* cc in 3.0: BC20 */
/* opts in 3.0: -mm -2 -p -Y- -O -Z -d- -y */
/* LIBIO.C: small functions for the files, the messages and the file names of the librarian. TLIB has the last two in ERROR.C and FNAME.C */
#include "LIBRARY.H"

byte readByte(int file)
{
	byte value;
	farText place = &value;

	readBuffered(file, place, 1);
	return value;
}

word readWord(int file)
{
	word value;
	farText place = (farText)&value;

	readBuffered(file, place, 2);
	return value;
}

void writeString(farText text, int file)
{
	writeBuffered(file, text, STRING_LENGTH(text));
}

void writeByte(char c, int file)
{
	farText place = &c;

	writeBuffered(file, place, 1);
}

void writeWord(word w, int file)
{
	farText place = (farText)&w;

	writeBuffered(file, place, 2);
}

/* Puts a message in the message window. WARNING goes on; the others end in runLibrarian() (LIBCMD.C), at failed */
void cdecl libraryMessage(int level, int number, ...)
{
	char far *arguments = (char far *)(&number + 1);

	if (level) ERROR_TOTAL++;
	reportedCount++;
	showToolProgress(NULL);
	putMessage(arguments, number, NULL, 0, 0);
	if (level) LONG_JUMP(failed, 1);
}

/* Appends EXTENSION to NAME when its last part has none, but keeps NAME within 63 characters. */
void addext(farText name, farText extension)
{
	farText p;

	if ((p = RTL_STRRCHR(name, '\\')) == NULL)
		p = name;
	if (FINDCHARACTER(p, '.') == NULL)
		STRING_APPEND_N(p, extension, 63 - STRING_LENGTH(name));
}

/* A new text: NAME with EXTENSION in the place of its own, or without one when EXTENSION is "". */
farText basename(farText name, farText extension)
{
	farText p;
	unsigned n;

	if ((p = RTL_STRRCHR(name, '\\')) == NULL)
		p = name;
	n = (p = FINDCHARACTER(p, '.')) != NULL ? p - name : STRING_LENGTH(name);
	if ((p = getMemory(n + STRING_LENGTH(extension) + 1, ZEROED)) == NULL)
		libraryMessage(DOS_ERROR, LM_NO_MEMORY);
	RTL_MEMCPY(p, name, n);
	STRING_COPY(p + n, extension);
	return p;
}

farText sameText(farText text)
{
	return text;
}
