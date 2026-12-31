/* target: ovr118 */
/* td286: seg116 */
/* td286 bc30: seg123 */
/* tdw: seg042_0704 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg054_0EE2 */
/* td bc30: ovr123 */
/* CLSTREE.C: the tree of the classes, for the Hierarchy window. Each class has a list of its children here. The tree is
   not made as text: a line is looked for from the root when it is needed. No function that walks the tree calls itself:
   they keep on a list of their own where they were, all but the one that lists the parents of a class */
#include "CLASSES.H"
#include "CLASSWIN.H"

/* where a walk goes on when it is through with the children of a class */
typedef struct {
	list *children;
	int place;
} visited;

/* a line of the list of parents */
typedef struct {
	int class;
	unsigned level;			/* 0: the class whose parents these are */
} ancestor;

/* the lists hold numbers of classes, with these flags for one that has several parents: */
#define SHOWN_ABOVE	0x8000		/* this is not its first parent: its children do not show here */
#define FIRST_PLACE	0x4000		/* this is its first one */
#define CLASS_MASK	0x3FFF

#define LAST_COLUMN	(TREE_LINE - 2)
#define WIDEST_LEVEL	8		/* columns */
#define TREE_BRANCH	0xC3		/* line characters */
#define TREE_END	0xC0
#define TREE_ACROSS	0xC4
#define TREE_DOWN	0xB3

/* match: Turbo C 2.01 lays out the uninitialised variables by a sum over their names, TD.EXE's compiler by another one. The names
   below fit TD.EXE; these give the order that TD286.EXE has (multipleParents: CLASSWIN.H) */
#ifdef TD286
#define soughtNumber		sought
#define levelOfLineDrawn	nowLevel
#define measuringDepth		measureDepth
#define pendingParents		pendingOnes
#define measuringParents	measureList
#define deepestLevel		greatestDepth
#define childLists		childListTable
#define parentLineList		ancestorLines
#define branchSizes		branchHeights
#define firstClasses		rootClassList
#define levelDistance		columnsPerLevel
#endif

char multipleParents;
static list * far *childLists;			/* by the number of the class: the list of its children, or 0 */
static list *firstClasses;			/* those without a parent */
static list *sortedClasses;			/* the numbers of all classes, by name */
static list *branchSizes;			/* for each line of the tree: how many lines its brothers have with all below them */
static list *parentLineList;			/* ancestors */
static unsigned numberOfLine;			/* the lines of the tree that a walk has passed */
static unsigned levelOfLineDrawn;		/* from 1 on; also the level for listParents() */
static unsigned soughtNumber;			/* a line, for treeLineOfClass() a class */
static char *outTo;				/* the text of the line goes here, or is not wanted: 0 */
#if defined(BC30) && !defined(TD286)
static int treeMadeFor;				/* the module, or 0 when there is no tree */
#endif
static unsigned openDepth;			/* the level that is measured */
static unsigned deepestLevel;
static unsigned levelDistance;			/* columns from one level of the tree to the next */
static int countingDepth;			/* how many are in pendingParents */
static list *pendingParents;			/* visited: for countChildren() and treeLineOfClass() */
static int measuringDepth;			/* how many are in measuringParents */
static list *measuringParents;			/* visited: for measureTree() */
#if defined(BC30) && defined(TD286)		/* match: here, because its compiler gives it and another one the same sum */
static int treeMadeFor;				/* the module, or 0 when there is no tree */
#endif

#define childrenOf(number)	(*(childLists + (number) - 1))
#define DRAWN_BELOW(entry)	(!((entry) & SHOWN_ABOVE))

/* give COUNT classes, from number CLASS on, to their parents */
static void near pascal addClasses(int class, int count)
{
	classRecord far *c;

	if (class)
		for (c = classRecordAt(class); count--; c = tablesInFile ? classRecordAt(class) : c + 1) {
			unsigned parentCount;
			unsigned parents;

			parents = c->parents;
			if ((parentCount = c->parentCount) != 0) {
				int isFirst;
				unsigned char page;
				unsigned far *parent;
				unsigned entry;

				isFirst = 1;
				page = holdPageOrMark();
				parent = getParentClassFromTable(parents);
				entry = class;
				if (parentCount > 1) {
					multipleParents = 1;
					entry |= FIRST_PLACE;
				}
				while (parentCount--) {
					list *children;
					int number;

					number = *parent;
					if ((children = childrenOf(number)) == 0)
						children = childrenOf(number) = newList(0);
					addItem(children, (void *)entry);
					if (isFirst) {
						addItem(sortedClasses, (void *)class);
						isFirst = 0;
						entry &= ~FIRST_PLACE;
						entry |= SHOWN_ABOVE;
					}
					parent = tablesInFile ? getParentClassFromTable(++parents) : parent + 1;
				}
				switchToPage(page);
			} else {
				addItem(firstClasses, (void *)class);
				addItem(sortedClasses, (void *)class);
			}
			class++;
		}
}

/* begin a new, empty parentLineList */
static void near emptyParentLines(void)
{
	disposeListAndItems(parentLineList);
	parentLineList = newList(0);
}

#ifdef BC30
int far forgetClassTree(void)
#else
void far forgetClassTree(void)
#endif
{
	unsigned n;
#ifdef BC30
	int before = treeMadeFor;
#endif

	for (n = 0; n < debugExtra.classes; n++)
		if (childLists[n]) {
			disposeList(childLists[n]);
			childLists[n] = 0;
		}
	disposeList(firstClasses);
	disposeList(sortedClasses);
	disposeList(branchSizes);
	firstClasses = newList(0);
	sortedClasses = newList(0);
	branchSizes = newList(0);
	emptyParentLines();
	multipleParents = 0;
#ifdef BC30
	treeMadeFor = 0;
	return before;
#endif
}

/* go back to the last entry of WALK and take it off; CHILDREN becomes 0 when there is none */
static void near pascal goBack(int *place, list **children, list *walk, int *depth)
{
	visited *v;

	v = listItem(walk, *depth);
	if (v) {
		removeItem(walk, v);
		*place = v->place + 1;
		*children = v->children;
		--*depth;
		dispose(v);
	} else
		*children = 0;
}

/* one step of countChildren(): as far as the next class that has children */
static void near pascal countStep(register list **children, int *place)	/* match: register */
{
	unsigned n;
	unsigned *entry;

	n = *place;
	entry = (unsigned *)((*children)->items + n - 1);
	if (n == 1)
		numberOfLine += listCount(*children);
	for (; listCount(*children) >= n; n++, entry++) {
#if defined(BC30) && !defined(TD286)
		list *below;
		visited *v;
#else
		register visited *v;	/* match: register */
		list *below;
#endif

		if (DRAWN_BELOW(*entry)) {
			below = childrenOf(*entry & ~FIRST_PLACE);
			if (below) {
				v = newZeroed(sizeof(visited));
				if (v) {
					v->children = *children;
					v->place = n;
					addItem(pendingParents, v);
					countingDepth++;
					*children = below;
					*place = 1;
					return;
				}
			}
		}
	}
	if (!countingDepth)
		*children = 0;
	else
		goBack(place, children, pendingParents, &countingDepth);
}

/* how many lines the part of the tree has that begins with these classes */
static int near pascal countChildren(list *children)
{
	int place = 1;
	list *now = children;

	countingDepth = numberOfLine = 0;
	pendingParents = newList(0);
	while (now)
		countStep(&now, &place);
	disposeListAndItems(pendingParents);
	return numberOfLine;
}

/* one step of measureTree(). addItem() does not add a 0, so that branchSizes gets one number for each line */
static void near pascal measureStep(register list **children, int *place)	/* match: register */
{
	unsigned n;
	unsigned *entry;

	n = *place;
	entry = (unsigned *)((*children)->items + n - 1);
	if (n == 1) {
		if (++openDepth > deepestLevel)
			deepestLevel = openDepth;
	}
	for (; listCount(*children) >= n; n++, entry++) {
#if defined(BC30) && !defined(TD286)
		list *below;
		visited *v;
#else
		register visited *v;	/* match: register */
		list *below;
#endif

		addItem(branchSizes, (void *)countChildren(*children));
		if (DRAWN_BELOW(*entry)) {
			below = childrenOf(*entry & ~FIRST_PLACE);
			if (below) {
				v = newZeroed(sizeof(visited));
				if (v) {
					v->children = *children;
					v->place = n;
					addItem(measuringParents, v);
					measuringDepth++;
					*children = below;
					*place = 1;
					return;
				}
			}
		}
		addItem(branchSizes, 0);
	}
	goBack(place, children, measuringParents, &measuringDepth);
	openDepth--;
}

/* fill in branchSizes, and choose levelDistance so that the deepest level is not too far to the right */
static void near measureTree(void)
{
	int place = 1;
	list *now = firstClasses;

	measuringDepth = openDepth = deepestLevel = 0;
	measuringParents = newList(0);
	while (now)
		measureStep(&now, &place);
	disposeListAndItems(measuringParents);
	levelDistance = larger(1, smaller(WIDEST_LEVEL, LAST_COLUMN / deepestLevel));
}

/* for sortList(): the order of two entries, which are numbers of classes, by name */
int far compareClassNames(void *a, void *b)
{
	classNameTo(*(int *)a, spelledName);
	classNameTo(*(int *)b, scratch);
	return strcmp(spelledName, scratch);
}

/* make the tree of the classes of the module and of all units */
int far pascal makeClassTree(int module)
{
	moduleClasses far *m;
	scopeClasses far *s;
	int made = 0;

	forgetClassTree();
	if (debugExtra.classes) {
		unsigned n;

		made = 1;
		if ((m = moduleClassExtent(module)) != 0)
			addClasses(m->classes, m->classCount);
		s = scopeClassesAtNumber(n = 1);
		if (s)
			for (;;) {
				addClasses(s->classes, s->count);
				if (++n > symbolTable->units || n > debugExtra.scopeClasses)
					break;
				s = tablesInFile ? scopeClassesAtNumber(n) : s + 1;
			}
		sortList(sortedClasses, compareClassNames);
		if (enoughMemory(listCount(sortedClasses) * sizeof(int) + 256))
#ifdef BC30
		{
			measureTree();
			treeMadeFor = module;
		}
#else
			measureTree();
#endif
		else {
			forgetClassTree();
			made = 0;
		}
	}
	return made;
}

int far countAllClasses(void)
{
	return listCount(sortedClasses);
}

int far heightInLines(void)
{
	return (int)listItem(branchSizes, 1);
}

int far allocateClassTree(void)
{
	int size;

	if (debugExtra.classes) {
		size = debugExtra.classes * sizeof(int);
		if ((childLists = newFarBlock(size)) == 0)
			return 0;
		farMemset(childLists, 0, size);
	}
	return 1;
}

/* one step of classLineText(): the line that is looked for is one of these brothers, or below one of them. Then CHILDREN
   becomes the children of that one, and the answer is 0; else the answer is the class, and CHILDREN becomes 0 */
static int near pascal drawStep(list **children)
{
	unsigned column;		/* also: how many lines are below a class */
	unsigned entry;
	unsigned class;
	list *below;
	unsigned n;			/* also: the length of the text */

	levelOfLineDrawn++;
	for (n = 1; listCount(*children) >= n; n++) {
		entry = (unsigned)(*children)->items[n - 1];
		class = entry & CLASS_MASK;
		if (numberOfLine + 1 == soughtNumber) {
			if (outTo) {
				column = levelDistance * (levelOfLineDrawn - 1);
				if (levelOfLineDrawn > 1)
					if (column + levelDistance < LAST_COLUMN) {
						*outTo = listCount(*children) == n ? TREE_END : TREE_BRANCH;
						setmem(outTo + 1, levelDistance - 1, TREE_ACROSS);
						outTo += levelDistance;
						*outTo = 0;
						column += levelDistance;
					} else {
						*outTo = 0;
						*children = 0;
						return class;
					}
				if (column < LAST_COLUMN - 1) {
					classNameTo(class, spelledName);
					movmem(spelledName, outTo, n = smaller(TREE_LINE - column - 3, strlen(spelledName)));
					/* two stars where the children of a class with several parents show, one elsewhere */
					if (entry & (SHOWN_ABOVE | FIRST_PLACE))
						outTo[n++] = '*';
					if (entry & FIRST_PLACE)
						outTo[n++] = '*';
					outTo[n] = 0;
				}
			}
			*children = 0;
			return class;
		}
		numberOfLine++;
		if (DRAWN_BELOW(entry)) {
			below = childrenOf(class);
			if (below) {
				column = (unsigned)listItem(branchSizes, numberOfLine + 1);
				if (numberOfLine + column >= soughtNumber) {
					if (outTo && levelOfLineDrawn > 1 && levelDistance * levelOfLineDrawn < LAST_COLUMN) {
						*outTo = listCount(*children) == n ? ' ' : TREE_DOWN;
						setmem(outTo + 1, levelDistance - 1, ' ');
						outTo += levelDistance;
					}
					*children = below;
					return 0;
				}
				numberOfLine += column;
			}
		}
	}
	*children = 0;
	return 0;
}

/* bug (read, not run): TO may be 0, and then the byte at DS:0 is written. It is 0 anyway */
int far pascal classLineText(int line, char *to)
{
	int class;
	list *now = firstClasses;

	*(outTo = to) = 0;
	levelOfLineDrawn = 0;
	soughtNumber = line;
	numberOfLine = 0;
	while (now)
		class = drawStep(&now);
	return class;
}

int far pascal classFromList(int n)
{
	return (int)listItem(sortedClasses, n);
}

/* one step of treeLineOfClass(): the line, or 0 */
static int near pascal findStep(list **children, int *place)
{
	unsigned n;
	unsigned *entry;

	n = *place;
	entry = (unsigned *)((*children)->items + n - 1);
	for (; listCount(*children) >= n; n++, entry++) {
		list *below;
		visited *v;

		numberOfLine++;
		if ((*entry & ~FIRST_PLACE) == soughtNumber) {
			*children = 0;
			return numberOfLine;
		}
		if (DRAWN_BELOW(*entry) && (below = childrenOf(*entry & ~FIRST_PLACE)) != 0) {
			v = newZeroed(sizeof(visited));
			if (v) {
				v->children = *children;
				v->place = n;
				addItem(pendingParents, v);
				countingDepth++;
				*children = below;
				*place = 1;
				return 0;
			}
		}
	}
	goBack(place, children, pendingParents, &countingDepth);
	return 0;
}

int far pascal treeLineOfClass(int class)
{
	int line;
	int place = 1;
	list *now = firstClasses;

	soughtNumber = class;
	countingDepth = numberOfLine = 0;
	pendingParents = newList(0);
	while (now && place)
		line = findStep(&now, &place);
	disposeListAndItems(pendingParents);
	return line;
}

int far pascal parentOfParentLine(int line)
{
	ancestor *a;

	a = listItem(parentLineList, line);
	return a->class;
}

/* no other parent of the same class comes below LINE of L: the line downwards ends there */
static int near pascal isLastOfLevel(list *l, unsigned level, unsigned line)
{
	ancestor **a;
	unsigned n;

	n = line + 1;
	if (l)
		for (a = (ancestor **)(l->items + n - 1); l->count >= n; n++, a++) {
			if ((*a)->level == level)
				return 0;
			if ((*a)->level < level)
				return 1;
		}
	return 1;
}

/* bug (read, not run): for the last line, BELOW is 0 and its level is read from DS:2. That is 0 */
void far pascal parentLineText(int line, char *to)
{
	char *name;
	unsigned n;
	unsigned distance;
	char *at = to;
	ancestor *a;

	a = listItem(parentLineList, line);
	distance = WIDEST_LEVEL;
	if (a->level) {
		for (n = 1; a->level > n; n++) {
			if ((int)(n * distance) >= TREE_LINE)
				break;
			*at++ = isLastOfLevel(parentLineList, n, line) ? ' ' : TREE_DOWN;
			setmem(at, distance - 1, ' ');
			at += distance - 1;
		}
		if (a->level * distance < TREE_LINE) {
			ancestor *above;
			ancestor *below;

			above = listItem(parentLineList, line - 1);
			below = listItem(parentLineList, line + 1);
			if (above->level != a->level)
				if (below->level < a->level || isLastOfLevel(parentLineList, a->level, line))
					*at++ = TREE_END;
				else
					*at++ = TREE_BRANCH;
			else if (listCount(parentLineList) == line || below->level != a->level && isLastOfLevel(parentLineList, a->level, line))
				*at++ = TREE_END;
			else
				*at++ = TREE_BRANCH;
			setmem(at, distance - 1, TREE_ACROSS);
			at += distance - 1;
		}
	}
	if (line == 1) {
		strcpy(spelledName, "Parents of ");
		name = spelledName + strlen(spelledName);
	} else
		name = spelledName;
	classNameTo(a->class, name);
	n = smaller(TREE_LINE - (at - to) - 3, strlen(spelledName));
	movmem(spelledName, at, n);
	at[n] = 0;
}

/* add the parents of CLASS and theirs to parentLineList.
   bug (read, not run): when there is no memory for a line, its class is written to DS:0 */
static void near pascal listParents(int class)
{
	classRecord far *c;
	int count;
	unsigned parents;

	c = classRecordAt(class);
	count = c->parentCount;
	parents = c->parents;
	levelOfLineDrawn++;
	while (count--) {
		unsigned far *parent;
		ancestor *a;

		parent = getParentClassFromTable(parents++);
		a = newZeroed(sizeof(ancestor));
		class = a->class = *parent;
		a->level = levelOfLineDrawn;
		if (!addItem(parentLineList, a))
			break;
		listParents(class);
	}
	levelOfLineDrawn--;
}

/* the same, with CLASS itself before them */
static void near pascal listWithParents(int class)
{
	ancestor *a;

#ifdef BC30
	if (!class)
		return;
#endif
	a = newZeroed(sizeof(ancestor));
	levelOfLineDrawn = 0;
	if (a) {
		a->class = class;
		a->level = 0;
		if (addItem(parentLineList, a))
			listParents(class);
	}
}

int far pascal listParentsOfClass(int class)
{
	emptyParentLines();
	if (debugExtra.classes)
		listWithParents(class);
	return listCount(parentLineList);
}

int far numberOfParentLines(void)
{
	return listCount(parentLineList);
}

int far pascal lineOfParent(int class)
{
	ancestor **a;
	int n;

	if (parentLineList)
		for (a = (ancestor **)parentLineList->items, n = 1; parentLineList->count >= n; n++, a++)
			if ((*a)->class == class)
				return n;
	return 0;
}
