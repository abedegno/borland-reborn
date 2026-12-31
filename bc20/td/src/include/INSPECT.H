/* INSPECT.H: the Inspector windows (INSPECT.C, ovr182 and ovr183) and the dialog "Evaluate/modify" (EVALDLG.C) */
#ifndef INSPECT_H
#define INSPECT_H

#include "WINDOWS.H"

/* ---- INSPECT.C (ovr182 and ovr183) */
#ifdef BC30					/* match: the order of the entries */
int far pascal scopeOfNames(address *to);		/* where the current window stands; 0 when it has no place */
int far pascal assignValueAt(address *at, int type, char *title, int inRegister, unsigned mask);	/* asks for a new value */
int far pascal assignSymbol(int number, int module);
int far pascal inspectTheSymbol(int number, int module);
int far pascal inspectExpression(char *text);			/* opens a window for an expression, and disposes of TEXT */
char * far getInspectedVariable(void);
int far pascal showInspectorWindow(address *at, int type, char *title, char where, char again, unsigned mask);	/* WHERE: AT_;
							   AGAIN: TITLE is an expression that is worked out each time */
void far removeInspectors(void);
int far pascal findSelectedPartValue(window *w, address *at, int *type, unsigned *mask);	/* AT_ (but 1 for AT_MEMORY, too), or 0 */
int far refreshInspectorValue(window *w);			/* for forEach(), after the program has run */
#else
int far pascal assignSymbol(int number, int module);
int far pascal inspectTheSymbol(int number, int module);
int far pascal showInspectorWindow(address *at, int type, char *title, char where, char again, unsigned mask);	/* WHERE: AT_;
							   AGAIN: TITLE is an expression that is worked out each time */
int far pascal assignValueAt(address *at, int type, char *title, int inRegister, unsigned mask);	/* asks for a new value */

int far pascal findSelectedPartValue(window *w, address *at, int *type, unsigned *mask);	/* AT_ (but 1 for AT_MEMORY, too), or 0 */
int far pascal scopeOfNames(address *to);		/* where the current window stands; 0 when it has no place */
int far pascal inspectExpression(char *text);			/* opens a window for an expression, and disposes of TEXT */
char * far getInspectedVariable(void);
void far removeInspectors(void);
int far refreshInspectorValue(window *w);			/* for forEach(), after the program has run */
#endif

/* ---- EVALDLG.C */
int far evaluateCommand(void);

#endif
