/* PRJFILE.H: the project file (.PRJ) of the Borland C++ 2.0 environment, and the compiler
 * options that are both in it and in a BCC configuration file (.CFG).
 *
 * A project file is
 *
 *	0	"Turbo C Project File \x1a", with its zero byte (23 bytes)
 *	23	the mark 01 0D 12 17 01 1A 00 (7 bytes)
 *	30	the version (an int; 0701h here, and any 07xxh is accepted)
 *	32	sections, one after the other
 *
 * and each section is a header (an int id and an int size) and then size bytes of data.
 * The section SEC_END, which has no data, is the last. The first section is SEC_OPTIONS,
 * whose data is itself a run of sections, one for each setting, closed by its own SEC_END
 * (its size counts that too). The sections of the transfer items, the files of the project
 * and the like come after it; PRJCFG neither reads nor makes those.
 *
 * A configuration file is text: BCC options, each starting with a '-', with white space
 * between them. */

#define PRJ_SIG_LEN	23
#define PRJ_MARK_LEN	7
#define PRJ_HEADER	32L	/* where the sections start */

/* a section, as the tables in PRJDATA.C describe it; its first SEC_HEADER bytes are the
 * header in the file */
typedef struct {
	int id;
	unsigned size;
	void *data;
} SECTION;

typedef struct {
	int id;
	unsigned size;
} SECHEAD;

#define SEC_OPTIONS	0x32
#define SEC_END		(-1)

/* settings of the environment. What they are for is known from the menus of BCINST, which changes the
 * same settings by the same numbers. */
#define SEC_BREAKMAKE	0xC9	/* what ends Make */
#define SEC_SAVEMSGS	0xCA	/* save old messages */
#define SEC_AUTODEP	0xCB	/* check what the object files depend on */
#define SEC_SWAP	0xCC	/* display swapping, in the debugger */
#define SEC_DEBUGINFO	0xCD	/* debug information in the .EXE; 2: none */
#define SEC_GRAPHICS	0xCE	/* link GRAPHICS.LIB */
#define SEC_EMSPAGES	0xCF	/* EMS memory pages */
#define SEC_EXTSTART	0xD0	/* extended memory: the start address in KB, */
#define SEC_EXTSIZE	0xD1	/* and the size */
#define SEC_INHERITED	0xD2	/* inspector: show inherited, */
#define SEC_METHODS	0xD3	/* show methods, */
#define SEC_INTEGERS	0xD4	/* show integers as */
#define SEC_HEAP	0xD6	/* program heap, KB */
#define SEC_IMPLIB	0xD7	/* a DLL's import library: 1 from the DLL, 2 from the .DEF file */

/* the settings that are compiler options; the option is in the comment */
#define SEC_MODEL	0xFC	/* -m */
#define SEC_CPU		0xFD	/* -1 -2 */
#define SEC_F		0xFE	/* -F */
#define SEC_ALIGN	0xFF	/* -a */
#define SEC_FLOAT	0x100	/* -f */
#define SEC_FASTFLOAT	0x101	/* -ff */
#define SEC_KEYWORDS	0x103	/* -A */
#define SEC_UCHAR	0x104	/* -K */
#define SEC_NESTED	0x105	/* -C */
#define SEC_WARN	0x106	/* -w */
#define SEC_MAXERR	0x107	/* -j */
#define SEC_MAXWARN	0x108	/* -g */
#define SEC_IDLEN	0x109	/* -i */
#define SEC_CHKSTACK	0x10D	/* -N */
#define SEC_DEBUG	0x10E	/* -v */
#define SEC_LINENOS	0x10F	/* -y */
#define SEC_SPEED	0x110	/* -G */
#define SEC_JUMPOPT	0x111	/* -O */
#define SEC_REGOPT	0x112	/* -Z */
#define SEC_PASCAL	0x113	/* -p */
#define SEC_FRAME	0x114	/* -k */
#define SEC_REGVARS	0x115	/* -r */
#define SEC_MERGESTR	0x116	/* -d */
#define SEC_OVERLAY	0x117	/* -Y, and the Windows options -W */
#define SEC_FASTHUGE	0x118	/* -h */
#define SEC_SSDS	0x119	/* -Fs, and the ! of -mt! -ms! -mm! */
#define SEC_ASMOUT	0x11A	/* -S */
#define SEC_VIAASM	0x11B	/* -B */
#define SEC_UNDERBAR	0x11C	/* -u */
#define SEC_11D		0x11D	/* no option; see OPTTABLE.C */
#define SEC_VTABLES	0x11E	/* -V */
#define SEC_ENUMINT	0x11F	/* -b */
#define SEC_NOINLINE	0x120	/* -vi */
#define SEC_PRECOMP	0x122	/* -H */
#define SEC_FARVT	0x123	/* -Vf */
#define SEC_COMDEF	0x124	/* -Fc */
#define SEC_FARDATA	0x125	/* -Ff */
#define SEC_THRESH	0x126	/* the size in -Ff=size */
#define SEC_FM		0x127	/* -Fm: -Fc, -Ff and -Fs; always empty in the file */
#define SEC_CPLUS	0x12B	/* -P */
#define SEC_OUTDIR	0x12D	/* -n */
#define SEC_INCDIRS	0x12E	/* -I */
#define SEC_LIBDIRS	0x12F	/* -L */
#define SEC_STRIDLEN	0x130	/* the numbers of -i, -j and -g again, as strings */
#define SEC_STRMAXERR	0x131
#define SEC_STRMAXWARN	0x132
#define SEC_DEFINES	0x133	/* -D */
#define SEC_ZC		0x134	/* -zC to -zH: the segments' names */
#define SEC_ZP		0x135
#define SEC_ZA		0x136
#define SEC_ZR		0x137
#define SEC_ZS		0x138
#define SEC_ZT		0x139
#define SEC_ZD		0x13A
#define SEC_ZG		0x13B
#define SEC_ZB		0x13C
#define SEC_ZE		0x13D
#define SEC_ZF		0x13E
#define SEC_ZH		0x13F
#define SEC_ARGS	0x140	/* the command line of the program that is run */
#define SEC_CPPEXT	0x143	/* the extension in -Pext */

/* the settings that are TLINK options */
#define SEC_LMAP	0xF1	/* /x /m /s */
#define SEC_LINITSEG	0xF2	/* /i */
#define SEC_LNODEFLIB	0xF3	/* /n */
#define SEC_LCASE	0xF4	/* /c */
#define SEC_LDUPWARN	0xF5	/* /d */
#define SEC_LOUTPUT	0xF6	/* /o /Twe /Twd */
#define SEC_LNOSTACK	0xF7	/* no "No stack" warning */
#define SEC_LPACK	0xF8	/* /P */
#define SEC_LCASEEXP	0xF9	/* /C */
#define SEC_LPACKSIZE	0xFA	/* the size in /P=size */
#define SEC_LALIGN	0x4B0	/* /A */

/* the warnings, -w and three letters, start here */
#define SEC_WARNINGS	0x259
