/* D5.H: package D5: the tree of the classes (CLSTREE.C), the Hierarchy window (HIERWIN.C) and the windows for one class
   (CLASSWIN.C). It reads the headers of the other packages itself */
#ifndef D5_H
#define D5_H

#include "B2.H"
#include "B3.H"
#include "E1.H"
#include "A2.H"
#include "A4.H"
#include "A3.H"
#include "C2.H"
#include "E8.H"
#include "E3.H"

/* ---- CLSTREE.C (ovr118): which class comes from which. Each class with several parents is below each of them, but only
   below the first one with its own children. Lines are numbered from 1 */
#define TREE_LINE	160		/* room for the text of a line of the tree, and of the list of parents */
extern char multipleParents;	/* 95C4h: some class has more than one parent */
int far allocateClassTree(void);			/* 05B9: gets memory for the children of each class, when a symbol
							   table was loaded; 0 when there is none */
int far pascal makeClassTree(int module);		/* 04C8: of the classes that MODULE can see; 0 when memory runs out */
void far forgetClassTree(void);				/* 0162 */
int far countAllClasses(void);				/* 0599 */
int far pascal classFromList(int n);			/* 081A: the N-th by name, or 0 */
int far heightInLines(void);				/* 05A7: of the tree */
int far pascal classLineText(int line, char *to);		/* 07D3: the class in a line of the tree. TO gets the text, or is 0 */
int far pascal treeLineOfClass(int class);		/* 08EE: the first line with it, or 0 */
int far pascal listParentsOfClass(int class);		/* 0C02: with the parents of its parents; how many lines */
int far numberOfParentLines(void);			/* 0C25 */
int far pascal parentOfParentLine(int line);		/* 0949: the class in it */
void far pascal parentLineText(int line, char *to);	/* 09B3 */
int far pascal lineOfParent(int class);			/* 0C33: or 0. Nothing was found that calls it */

/* ---- HIERWIN.C (ovr110 and ovr111) */
int far pascal openHierarchyWindow(place *size, int class);	/* 00E5: SIZE 0: as large as it was; CLASS: the one to select in
							   the tree, or 0. 0 when it cannot be opened */
void far refreshTheHierarchy(void);			/* 03B7: after the program has stopped in another module */

/* ---- CLASSWIN.C (ovr112 and ovr113) */
int far pascal openClassInspector(int class);		/* 005C */
void far closeClassWindows(void);			/* 02BB */

/* ---- elsewhere */
int far pascal scopeOfNames(address *to);		/* INSPECT.C, ovr182_01F3 */
int far pascal showInspectorWindow(address *at, int type, char *title, char where, char again, unsigned mask);	/* INSPECT.C, ovr182_034F */
void far closeCurrent(void);				/* UNDOCLOS.C: the current window */
extern char *logPlaceTexts[];				/* 5AA0h: "No", "Yes" */
extern char inspectText[], hierarchyTitle[], showInheritedText[];	/* 5737h: "Inspect", 5852h: "Hierarchy", 585Ch */
#endif
