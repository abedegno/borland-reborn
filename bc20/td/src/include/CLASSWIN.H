/* CLASSWIN.H: the tree of the classes (CLSTREE.C), the Hierarchy window (HIERWIN.C) and the windows for one class (CLASSWIN.C) */
#ifndef CLASSWIN_H
#define CLASSWIN_H

#include "WINDOWS.H"

/* ---- CLSTREE.C: which class comes from which. Each class with several parents is below each of them, but only
   below the first one with its own children. Lines are numbered from 1 */
#define TREE_LINE	160			/* room for the text of a line of the tree, and of the list of parents */
#ifdef TD286
#define multipleParents	multiParents		/* match: the name that gives it its place among CLSTREE.C's variables */
#endif
extern char multipleParents;			/* some class has more than one parent */
void far pascal parentLineText(int line, char *to);
int far pascal parentOfParentLine(int line);	/* the class in it */
int far pascal listParentsOfClass(int class);	/* with the parents of its parents; how many lines */
int far numberOfParentLines(void);
int far pascal lineOfParent(int class);		/* or 0. Nothing was found that calls it */
int far pascal makeClassTree(int module);	/* of the classes that MODULE can see; 0 when memory runs out */
int far pascal treeLineOfClass(int class);	/* the first line with it, or 0 */
#ifdef BC30
int far forgetClassTree(void);			/* the module that it was made for, or 0 when there was none */
#else
void far forgetClassTree(void);
#endif
int far countAllClasses(void);
int far heightInLines(void);			/* of the tree */
int far allocateClassTree(void);		/* gets memory for the children of each class, when a symbol
						   table was loaded; 0 when there is none */
int far pascal classLineText(int line, char *to);	/* the class in a line of the tree. TO gets the text, or is 0 */
int far pascal classFromList(int n);		/* the N-th by name, or 0 */

/* ---- HIERWIN.C (ovr110 and ovr111) */
int far pascal openHierarchyWindow(place *size, int class);	/* SIZE 0: as large as it was; CLASS: the one to select in
								the tree, or 0. 0 when it cannot be opened */
void far hierarchyClosed(window *w);
#ifdef BC30
char * far nameLineText(int n);				/* the name of the N-th class, for a list */
#endif
void far refreshTheHierarchy(void);				/* after the program has stopped in another module */

/* ---- CLASSWIN.C (ovr112 and ovr113) */
int far pascal openClassInspector(int class);
void far closeClassWindows(void);

#endif
