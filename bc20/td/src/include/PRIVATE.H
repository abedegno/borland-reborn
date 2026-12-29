/* PRIVATE.H: variables that only the parts of one module share. Turbo Debugger for Windows has such parts in one source,
   which includes the others: there the variables are static, as the order of its uninitialised data shows */
#ifndef PRIVATE_H
#define PRIVATE_H

#ifdef TDW
#define PRIVATE static
#else
#define PRIVATE
#endif

#endif
