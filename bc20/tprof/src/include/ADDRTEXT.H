/* ADDRTEXT.H: addresses that the user types, and the symbols that they name: ADDRTEXT.C and FINDNAME.C */
#ifndef ADDRTEXT_H
#define ADDRTEXT_H

#include "SYMBOLS.H"

/* ---- ADDRTEXT.C. EXPR.H declares foundTwoNames() and placeError. The text is a line, a name, or module#file#line and
   module#name */
int far pascal evaluateLocation(char *text, int module, address *to, char complain);	/* what TEXT means in MODULE (0: that of
							   the Module window): NAME_, or 0 when it is wrong; COMPLAIN: a message then */
int far pascal evaluateCodeLine(char *text, int module, address *to);	/* only for a line: NAME_LINE, or 0. No message */
int far getHex(char *text);				/* 0 when it is not one */
int far pascal tryQualifiedName(int class, address *to, int *flags);	/* "::name" follows in the text: its type, or -1 */

int far pascal isNameStart(char c);			/* can a name begin with C ... */
int far pascal isNameCharacter(char c);			/* ... and go on with it, in the language of the module? */
int far scanNextWord(void);

/* ---- FINDNAME.C. EXPR.H has isSubroutine(), TYPES.H memberAt() and CLASSES.H lookAmong() */
int far pascal evaluateRoutine(address *to, char *text, char complain);	/* where a routine or line is: NAME_, or 0 when TEXT is
							   neither; COMPLAIN: a message then */
int far pascal evaluateLineOnly(address *to, char *text);	/* only for a line: NAME_LINE, or 0 */
int far pascal findSymbolAnywhere(address *at, char *name);	/* from AT outwards, in the chosen module, then in all:
									   the type, or -1 */
#ifdef BC30
int far pascal isSubroutine(int kind);
#endif
int far pascal isLabelKind(int kind);

#endif
