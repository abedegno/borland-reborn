/* Constants that differ between the two builds of these sources.
   BCC.EXE is built with the defaults.  BCCX.OVY, the protected-mode compiler that
   TCC/BCC's -2 and the IDE's protected-mode mode run, is the same C with a larger stack
   and its data segment laid out a little differently; bc20/xloader defines these for it.
   The copy of the compiler inside the IDE, BC.EXE, is built with IDE defined (IDE.H). */
#ifdef IDE
extern char near STACK_BOTTOM[];
#define STACK_FLOOR ((unsigned int)(STACK_BOTTOM + 700))  /* in BCC.EXE the number, which is 700 bytes above STACK_BOTTOM too */
#endif
#if defined(TC101) && !defined(IDE)
#define STACK_FLOOR 0x892C      /* Turbo C++ 1.01 */
#endif
#ifndef STACK_FLOOR
#define STACK_FLOOR 0x8F0C      /* the lowest SP the recursive parsers and code generator allow
                                   before they give up with "out of memory" */
#endif
#ifndef DS_NUM
#define DS_NUM(a) (a)           /* a DGROUP address the source gives as a number, because a
                                   name would change BC's code there (map/code-numbers.tsv) */
#endif
