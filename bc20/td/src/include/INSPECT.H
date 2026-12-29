/* INSPECT.H: the Inspector windows (INSPECT.C, ovr182 and ovr183) and the dialog "Evaluate/modify" (EVALDLG.C) */
#ifndef INSPECT_H
#define INSPECT_H

#include "WINDOWS.H"

/* ---- INSPECT.C (ovr182 and ovr183) */
int far pascal assignSymbol(int number, int module);	/* 0C61 */
int far pascal inspectTheSymbol(int number, int module);	/* 0C97 */
int far pascal showInspectorWindow(address *at, int type, char *title, char where, char again, unsigned mask);	/* 034F: WHERE: AT_;
							   AGAIN: TITLE is an expression that is worked out each time */
int far pascal assignValueAt(address *at, int type, char *title, int inRegister, unsigned mask);	/* 02A6: asks for a new value */

int far pascal findSelectedPartValue(window *w, address *at, int *type, unsigned *mask);	/* 0000: AT_ (but 1 for AT_MEMORY, too), or 0 */
int far pascal scopeOfNames(address *to);		/* 01F3: where the current window stands; 0 when it has no place */
int far pascal inspectExpression(char *text);			/* 0BF3: opens a window for an expression, and disposes of TEXT */
char * far getInspectedVariable(void);			/* 0C47 */
void far removeInspectors(void);				/* 1096 */
int far refreshInspectorValue(window *w);			/* ovr183_0848: for forEach(), after the program has run */

/* ---- EVALDLG.C */
int far evaluateCommand(void);

#endif
