/* opts: -O -Z */
/* library: EMU */
/* models: s */
/* PROTFLAG.CPP: what the floating-point start-up knows of protected mode, for a program that runs in
   real mode. FP87.LIB has the same module.
   match: compiled as C++, which lists the public names in another order than C does. */

#ifdef __cplusplus
extern "C" {
#endif
char _protected = 0;            /* 8 in protected mode: the bit that differs between the selectors of a
                                   segment as code and as data */
unsigned _LDT = 0;              /* the selector of the local descriptor table */
#ifdef __cplusplus
}
#endif
