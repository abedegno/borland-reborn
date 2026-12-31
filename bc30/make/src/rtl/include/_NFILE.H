/* _NFILE.H: what the library of the protected-mode MAKE.EXE has beside _IO.H of ../../../../../bc20/rtl */
extern unsigned int _cdecl _openfd[];	/* the O_ flags of each handle */
extern unsigned int _cdecl _nfile;	/* how many handles there are */
char *_stpcpy(char *dest, const char *src);	/* stpcpy() for the library itself */

/* in the start-up code */
void _cleanup(void);			/* the functions of #pragma exit */
void _restorezero(void);		/* puts the interrupts back */
void _checknull(void);
void _terminate(int status);
