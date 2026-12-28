/* NEWEXE.H: the parts of a Windows New Executable (.EXE or .DLL) that hold its exported names.
 *
 * The file starts with a DOS program's header. When the byte at 18h is 40h or more, the long
 * at 3Ch is the file position of the New Executable header. Two tables list the exported
 * names: the resident names, which Windows keeps in memory, and the nonresident names, which
 * it reads when it needs them. A table is a list of entries: a length byte, that many
 * characters, and a word with the entry's ordinal. A zero length byte ends it. The first
 * entry of the resident table is the module's name, and the first of the nonresident table
 * is its description, both with ordinal 0. */

/* the DOS header, 40h bytes: the fields a New Executable needs */
struct doshdr {
	char magic[2];			/* 00h "MZ" */
	int other[11];
	char reloc[2];			/* 18h position of the relocations; 40h in a New Executable */
	int more[17];
	long newhdr;			/* 3Ch position of the New Executable header */
};

/* the New Executable header, 40h bytes */
struct newhdr {
	char magic[2];			/* 00h "NE" */
	int other[18];
	unsigned resnames;		/* 26h resident-name table, from the start of this header */
	int more[2];
	long nonresnames;		/* 2Ch nonresident-name table, from the start of the file */
	int rest[8];
};
