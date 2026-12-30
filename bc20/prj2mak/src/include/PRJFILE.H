/* PRJFILE.H: the project files of the IDE of Borland C++ 2.0, as PRJ2MAK reads them.
 *
 *	23 bytes	"Turbo C Project File \x1a" and its NUL
 *	 7 bytes	1, 13, 18, 23, 1, 26, 0
 *	 2 bytes	the version; its high byte must be 7
 *	sections	each a SECTION and its data, up to one with the id END_ID
 *
 * The sections PRJ2MAK reads:
 *
 *	0Ah	the Transfer menu: TRANSFER records, the last of them an end mark
 *	32h	a mark with no data. More sections follow it, up to an END_ID of their own; the
 *		options are kept there, each as a section with the option's number as its id
 *	35h	the files: FILEREC records, the last with the flag FILE_LAST
 *	37h	the strings of the files: an int for each string, its offset in the section, then
 *		the strings */

#define PRJ_VERSION	0x0700

#define SECT_TRANSFER	0x0A
#define SECT_OPTIONS	0x32
#define SECT_FILES	0x35
#define SECT_STRINGS	0x37
#define END_ID		-1		/* ends the sections, and the tables of options */

/* what stands before the data of a section */
typedef struct {
	int id;
	unsigned size;
} SECTION;

/* flags of a file */
#define FILE_OVERLAY	0x0008		/* overlay this module */
#ifdef TC101
#define FILE_OPTIONS	0x0010		/* it has command line options of its own */
#endif
#define FILE_NODEBUG	0x0020		/* exclude debug information */
#define FILE_NOLINK	0x0040		/* exclude from link */
#define FILE_LAST	0x8000		/* the record after the last file */

/* one file of a project. strings[] are places in section 37h (0: none) of the options for the
 * translator, its title in the Transfer menu, the name of the output file, and one that
 * PRJ2MAK does not use */
typedef struct {
	int flags;
	char unused[18];
	char name[80];
	int strings[4];
} FILEREC;

/* one program of the Transfer menu */
#define TRANS_TRANSLATOR 1		/* flags: it may be given to a file as its translator */

typedef struct {
	char flags;
	char title[40];			/* with ~ before the highlighted letter */
	char program[80];
	char options[200];		/* the command line, with the macros expand() knows */
	int hotkey;
} TRANSFER;
