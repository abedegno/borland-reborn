/* _INTR.H: interrupt handlers */
#ifndef ___INTR_H
#define ___INTR_H

/* The address of the interrupt function f for setvect(). 3.0 makes it with CS, so that its library for the small
   model has no address to relocate and is good for .COM files too. */
#if defined(BC30) && !defined(_Windows) && (defined(__TINY__) || defined(__SMALL__))
#define VECTOR(f) ((void interrupt (far *)())MK_FP(_CS, (unsigned)(f)))
#else
#define VECTOR(f) f
#endif

#endif
