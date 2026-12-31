/* PRIVATE.H: variables that only the parts of one module share. Turbo Debugger for Windows has such parts in one source,
   which includes the others: there the variables are static, as the order of its uninitialised data shows */
#ifndef PRIVATE_H
#define PRIVATE_H

#ifdef TDW
#define PRIVATE static
#else
#define PRIVATE
#endif

/* ONLY_HERE: variables that only one source uses, but that were not static from 3.0 on: Borland C++ 3.0 puts the static ones below all
   others, and there they stand among them */
#ifdef BC30
#define ONLY_HERE
#else
#define ONLY_HERE static
#endif

#endif
