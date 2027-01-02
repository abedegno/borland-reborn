/* PARSENUM.H: numbers in the input fields of dialogs */
#ifndef PARSENUM_H
#define PARSENUM_H

#ifdef BC30
extern unsigned long parseLong(char *s, int *ok);
#endif
extern unsigned parseWord(char *s, int *ok);

#endif
