/* BUILD.H: making the program from the files of the project (0074) */
#ifndef BUILD_H
#define BUILD_H

extern char *programFile;		/* the program that was made last */
extern int resourceWanted;			/* the file that is being translated is for the resource compiler */
extern int forImportLibrary;		/* the translator that is wanted makes an import library */
extern char defText[];		/* the project's module definition file, or empty */
extern char resText[];		/* the project's compiled resources */

extern void objectNameOf(char *to, char *name);
extern void resourceNameOf(char *to, char *name);
extern void outputName(char *to, char *name, char *suffix);	/* 0074:01DC: NAME with SUFFIX, in the output directory */
extern int buildProject(void);
extern int makeExe(int purpose);

#endif
