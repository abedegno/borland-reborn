/* PRJFILE.H: the project files PRJCNVT writes, as the IDE of Borland C++ 2.0 reads them.
 *
 *	23 bytes	"Turbo C Project File \x1a" and its NUL
 *	 7 bytes	1, 13, 18, 23, 1, 26, 0
 *	 2 bytes	the version, 0701h; only the high byte is ever checked
 *	sections	each a SECTION and its data, up to one with the id END_ID
 *
 * Section 32h (SECT_OPTIONS) is a mark with no data: the options follow it as sections of their
 * own, one for each OPTION, and an END_ID ends them. Section 35h (SECT_FILES) holds the files of
 * the project, one FILEREC each, and a last one with the flag FILE_LAST.
 *
 * A Turbo C 1.5 or 2.0 configuration file (.TC, .CFG) is built the same way: 29 bytes
 * "Turbo C Configuration File \x1a" and a NUL, the same 7 bytes, a version, and its options as
 * sections up to END_ID. It numbers the options differently.
 *
 * A Turbo C 1.0 to 2.0 project file is plain text: file names, each with the files it depends
 * on after it in parentheses. */

#ifdef TC101
#define PRJ_VERSION	0x0700
#else
#define PRJ_VERSION	0x0701
#endif
#define CFG_VERSION	0x0100

#define SECT_OPTIONS	0x32
#define SECT_FILES	0x35
#define END_ID		-1		/* ends the sections, and a table of OPTIONs */

/* what stands before the data of a section */
typedef struct {
	int id;
	unsigned size;
} SECTION;

/* where the value of an option is kept; the first two members are the SECTION written for it */
typedef struct {
	int id;
	unsigned size;
	void *data;
} OPTION;

#define FILE_ADDED	0x0002		/* flags of every file PRJCNVT writes */
#define FILE_LAST	0x8000		/* the record after the last file */

/* one file of a project */
typedef struct {
	int flags;
	int unused1;			/* always 0 here, as unused2 and unused3 */
	long stamp1;			/* three time stamps, -1: not known */
	long stamp2;
	long stamp3;
	int unused2;
	int unused3;
	char name[80];
	int strings[4];			/* places in the project's table of names (section 37h): 0, none */
} FILEREC;
