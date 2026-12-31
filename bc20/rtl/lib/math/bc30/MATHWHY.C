/* opts: -O -Z -zR* -zTDATA */
/* library: MATH */
/* The names of the errors of the math functions. */
/* bug: there is none for STACKFAULT, the seventh error of math.h */
char *_mathwhy[] = { "DOMAIN", "SING", "OVERFLOW", "UNDERFLOW", "TLOSS", "PLOSS" };
