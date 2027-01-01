/* _WINRTL.H: what the modules of the library for Windows share */
#ifndef ___WINRTL_H
#define ___WINRTL_H

#ifdef __cplusplus
extern "C" {
#endif

/* A message box titled with the program's file name; _errorExitBox then ends the program. */
void _errorBox(char *message);
void _errorExitBox(char *message, int code);

/* What C0W leaves for the library */
extern int _hInstance;                  /* the program's instance */
extern unsigned _pszCmdline;            /* the command line's offset in the segment _psp */
extern int _protected;                  /* not 0: Windows runs in protected mode */

extern char *_argv0;                    /* the program's path; SETARGV0.C finds it */

/* What SETENV.C finds */
extern unsigned _envLng;                /* the environment's length */
extern unsigned _envseg;                /* its segment */
extern unsigned _envSize;               /* the bytes that environ's pointers take */

extern unsigned _WinAllocFlag;          /* for GlobalAlloc; GMEM_SHARE in some DLLs */

#ifdef __cplusplus
}
#endif

#endif
