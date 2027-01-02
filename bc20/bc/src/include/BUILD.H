/* BUILD.H: making the program from the files of the project (BUILD.C) */
#ifndef BUILD_H
#define BUILD_H

extern char *programFile;		/* the program that was made last */
extern int resourceWanted;			/* the file that is being translated is for the resource compiler */
extern int forImportLibrary;		/* the translator that is wanted makes an import library */
#ifdef BC30
extern char itemFile[];		/* the file that is being made */
#endif
extern char defText[];		/* the project's module definition file, or empty */
extern char resText[];		/* the project's compiled resources */

/* values of an option that the make looks at */
#define DEBUG_INFO_ON	0		/* debugInfo (LINKER.H), Source debugging: on, */
#define DEBUG_INFO_NONE	2		/* none; 1 is standalone */

extern void objectNameOf(char *to, char *name);
extern void resourceNameOf(char *to, char *name);
extern void outputName(char *to, char *name, char *suffix);	/* NAME with SUFFIX, in the output directory */
extern int buildProject(void);
extern int makeExe(int state);		/* STATE: what the user asked for, TO_ (PROGRESS.H); gives the next command, or DONE */

#endif
