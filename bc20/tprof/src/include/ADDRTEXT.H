/* ADDRTEXT.H: addresses that the user types, and the symbols that they name: ADDRTEXT.C (ovr086) and FINDNAME.C (ovr099) */
#ifndef ADDRTEXT_H
#define ADDRTEXT_H

#include "SYMBOLS.H"

/* ---- ADDRTEXT.C (ovr086). EXPR.H declares foundTwoNames() 0752 and placeError, SYMBOLS.H isNameStart() 0000 and isNameCharacter() 0069. The text is a line, a name, or
   module#file#line and module#name */
int far scanNextWord(void);				/* 0102 */
int far pascal evaluateLocation(char *text, int module, address *to, char complain);	/* 0556: what TEXT means in MODULE (0: that of
							   the Module window): NAME_, or 0 when it is wrong; COMPLAIN: a message then */
int far pascal evaluateCodeLine(char *text, int module, address *to);	/* 062A: only for a line: NAME_LINE, or 0. No message */
int far getHex(char *text);				/* 0697: 0 when it is not one */
int far pascal tryQualifiedName(int class, address *to, int *flags);	/* 06DC: "::name" follows in the text: its type, or -1 */

/* ---- FINDNAME.C (ovr099). EXPR.H has isSubroutine() 03AB, TYPES.H memberAt() 03E5 and CLASSES.H lookAmong() 0493 */
int far pascal findSymbolAnywhere(address *at, char *name);	/* 01CA: from AT outwards, in the chosen module, then in all: the type, or -1 */
int far pascal evaluateRoutine(address *to, char *text, char complain);	/* 02F6: where a routine or line is: NAME_, or 0 when TEXT is
							   neither; COMPLAIN: a message then */
int far pascal evaluateLineOnly(address *to, char *text);	/* 034D: only for a line: NAME_LINE, or 0 */
int far pascal knownTypeSize(int type);			/* 0373: 0 without a type */
int far pascal isLabelKind(int kind);			/* 03CD */

#endif
