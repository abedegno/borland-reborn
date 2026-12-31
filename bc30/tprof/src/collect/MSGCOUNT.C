/* tprof bc30: ovr079 */
/* opts: -mm -O -d -Y -Z */
/* tprofw bc30: seg041_04C4 */
/* MSGCOUNT.C: counts the messages that come to window procedures. Each area that is one has a list of what is counted for it: a message, or
   all messages of a class. At first it has the nine classes; the user chooses others in a dialog. The counters are in runCounters[], as those
   of the areas */
#define DEFINES_MSGCOUNT
#define OLD_ADDRESSTEXT
#include "ADDRTEXT.H"
#include "AREALIST.H"
#include "AREAWIN.H"
#include "COMMANDS.H"
#include "CONFIG.H"
#include "DIALOG.H"
#include "HINTTEXT.H"
#include "KEYS.H"
#include "MESSAGES.H"
#include "MSGCOUNT.H"
#include "MSGWIN.H"
#include "PROGRAM.H"
#include "ROUTINES.H"
#include "SCREEN.H"
#include "STRINGS.H"
#include "TEXTS.H"
#include "WINPROG.H"

/* numbers in errors[] */
#define NO_SUCH_MESSAGE		46	/* "Invalid window message number" */
#define TOO_MANY_MESSAGES	47	/* "Maximum number of windows messages has been reached" */

#define CLASSES			9

/* a message that is counted, or a class of them */
typedef struct {
	unsigned message;		/* a class: MESSAGE_CLASS and MC_ */
	int counter;
} countedMessage;

/* an area whose messages are counted */
typedef struct {
	address at;
	list *messages;			/* countedMessage */
	int current;			/* the message that came last. Its time goes to that one's counter */
	char kept;			/* the area is still there: for renewMessageAreas() */
} messageArea;

/* for noteMessage() and noteTime() */
typedef struct {
	unsigned long value;		/* the message, or the time */
	address at;
} noted;

/* the messages that were typed, and the choices in the dialog: a message is there as its number plus 1, for a list has no 0 */
list *typedMessages;
list *chosenMessages;
int nextArea, nextInList;		/* for nextMessage(), from 1 */
messageArea *foundArea;			/* by isMessageArea() */

list *messageAreas = 0;

/* the names of the classes, as wide as the dialog's frame */
char mouseClass[] = "Mouse         ", windowClass[] = "Window        ", inputClass[] = "Input         ", systemClass[] = "System        ";
char startClass[] = "Initialization", clipboardClass[] = "Clipboard     ", ddeClass[] = "DDE           ";
char nonClientClass[] = "Non-client    ", otherClass[] = "Other         ";
char *classNames[] = { mouseClass, windowClass, inputClass, systemClass, startClass, clipboardClass, ddeClass, nonClientClass, otherClass };

/* the dialog. An own message is typed into the line, and "Add" puts it into the list */
#define ITEM_LIST	0
#define ITEM_NAME	1
#define ITEM_DELETE	2
#define ITEM_REMOVE_ALL	3
#define ITEM_ADD_ALL	4
#define ITEM_ADD	5
#define ITEM_CLASSES	7
#define ITEM_OK		16
extern dialogItem messageItems[];
dialog messageDialog = { { 0, 0 }, { 66, 15 }, 1, 0, 0, ITEM_LIST, "Window procedure messages", messageItems };
dialogItem messageItems[] = {
	{ DI_LIST, { 1, 1 }, { 15, 9 }, DF_STOP | DF_GROUP, "Window messages", 'g', { 0 }, 409, HT_MESSAGES_REMOVE },
	{ DI_INPUT, { 1, 12 }, { 15, 1 }, DF_STOP | DF_GROUP, "Message name", 'a', INPUT_OF(&typedMessages, PASTE_ANY), 410, HT_MESSAGES_NAME },
	{ DI_BUTTON, { 20, 6 }, { 10, 0 }, DF_STOP | DF_GROUP, "Delete", 't', { 0 }, 411, HT_MESSAGES_DELETE },
	{ DI_BUTTON, { 20, 8 }, { 10, 0 }, DF_STOP | DF_GROUP, "Remove all", 'R', { 0 }, 412, HT_MESSAGES_DELETE_ALL },
	{ DI_BUTTON, { 20, 10 }, { 10, 0 }, DF_STOP | DF_GROUP, "Add all", 'l', { 0 }, 413, HT_MESSAGES_ADD_ALL },
	{ DI_BUTTON, { 20, 13 }, { 10, 0 }, DF_STOP | DF_GROUP, "Add", 'd', { 0 }, 414, HT_MESSAGES_ADD },
	{ DI_LINE, { 35, 1 }, { 0, 0 }, INFO_LINE, "Message classes" },
	{ DI_CHECK, { 35, 2 }, { 0, 0 }, DF_STOP | DF_GROUP, mouseClass, 'M', { 0 }, 415, HT_MESSAGES_CLASS },
	{ DI_CHECK, { 35, 3 }, { 0, 0 }, DF_STOP | DF_GROUP, windowClass, 'W', { 0 }, 415, HT_MESSAGES_CLASS },
	{ DI_CHECK, { 35, 4 }, { 0, 0 }, DF_STOP | DF_GROUP, inputClass, 'n', { 0 }, 415, HT_MESSAGES_CLASS },
	{ DI_CHECK, { 35, 5 }, { 0, 0 }, DF_STOP | DF_GROUP, systemClass, 'S', { 0 }, 415, HT_MESSAGES_CLASS },
	{ DI_CHECK, { 35, 6 }, { 0, 0 }, DF_STOP | DF_GROUP, startClass, 'I', { 0 }, 415, HT_MESSAGES_CLASS },
	{ DI_CHECK, { 35, 7 }, { 0, 0 }, DF_STOP | DF_GROUP, clipboardClass, 'C', { 0 }, 415, HT_MESSAGES_CLASS },
	{ DI_CHECK, { 35, 8 }, { 0, 0 }, DF_STOP | DF_GROUP, ddeClass, 'E', { 0 }, 415, HT_MESSAGES_CLASS },
	{ DI_CHECK, { 35, 9 }, { 0, 0 }, DF_STOP | DF_GROUP, nonClientClass, 'o', { 0 }, 415, HT_MESSAGES_CLASS },
	{ DI_CHECK, { 35, 10 }, { 0, 0 }, DF_STOP | DF_GROUP, otherClass, 'h', { 0 }, 415, HT_MESSAGES_CLASS },
	{ DI_BUTTON, { 56, 2 }, { 0, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'K', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 56, 5 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 56, 8 }, { 0, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, 416, HT_HELP },
	{ DI_END }
};

/* what the dialog works on, besides chosenMessages */
typedef struct {
	unsigned classes;		/* a bit for each that is chosen */
	listSource lines;
} choice;

static messageArea * near pascal newMessageArea(address *at)
{
	messageArea *t;

	t = newZeroed(sizeof(messageArea));
	t->at = *at;
	t->messages = newList(0);
	if (!messageAreas)
		messageAreas = newList(0);
	addItem(messageAreas, t);
	return t;
}

/* for forEachWindowProcedure(): the area is there. When it is new, its messages are counted by classes; 0: there are not enough
   counters */
int far keepMessageArea(area far *a)
{
	address at;
	int i;
	int j;
	int number;

	at = a->at;
	number = findArea(&at) - areaAtPlace(0);
	for (i = 1; listCount(messageAreas) >= i; i++) {
		messageArea *t;

		t = listItem(messageAreas, i);
		if (!compareAddresses(&t->at, &at)) {
			for (j = 1; listCount(t->messages) >= j; j++) {
				countedMessage *old;
				counter far *c;

				old = listItem(t->messages, j);
				c = &runCounters[old->counter];
				c->at = at;
				MESSAGE_OF(c) = old->message;
				AREA_OF_MESSAGE(c) = number;
			}
			t->kept = 1;
			break;
		}
	}
	if (listCount(messageAreas) < i) {
		messageArea *t;

		t = newMessageArea(&at);
		for (i = 0; i < CLASSES; i++) {
			countedMessage *m;
			counter far *c;

			m = newZeroed(sizeof(countedMessage));
			m->counter = newMessageCounter();
			c = &runCounters[m->counter];
			if (!m->counter) {
				removeRange(messageAreas, listCount(messageAreas), 1, 1);
				disposeItems(t->messages);
				return 0;
			}
			c->at = at;
			MESSAGE_OF(c) = m->message = MESSAGE_CLASS | i;
			AREA_OF_MESSAGE(c) = number;
			addItem(t->messages, m);
		}
		t->kept = 1;
	}
	return 1;
}

/* these are for forEach() */
int far mayGo(messageArea *t)
{
	t->kept = 0;
	return 1;
}

int far moveMessageArea(messageArea *t, segmentMove *move)
{
	if (t->at.segment == move->from)
		t->at.segment = move->to;
	return 1;
}

void far moveMessageAreas(segmentMove *move)
{
	forEach(messageAreas, (visitor)moveMessageArea, move);
}

void far renewMessageAreas(void)
{
	int i;
	messageArea *t;

	if (isWindows()) {
		forEach(messageAreas, (visitor)mayGo, 0);
		forEachWindowProcedure((void (far *)(area far *))keepMessageArea);
		i = 1;
		while (listCount(messageAreas) >= i) {
			t = listItem(messageAreas, i);
			if (t->kept)
				i++;
			else {
				disposeListAndItems(t->messages);
				removeRange(messageAreas, i, 1, 1);
			}
		}
	}
}

int far noteMessage(messageArea *t, noted *what)
{
	if (!compareAddresses(&what->at, &t->at)) {
		t->current = what->value;
		return 0;
	}
	return 1;
}

int far noteTime(messageArea *t, noted *what)
{
	int i;
	countedMessage *m;
	char itIs;

	if (!compareAddresses(&what->at, &t->at)) {
		for (i = 1; listCount(t->messages) >= i; i++) {
			m = listItem(t->messages, i);
			itIs = 0;
			if (m->message & MESSAGE_CLASS)
				itIs = isOfClass(t->current, m->message & 0xFF);
			else
				itIs = t->current == m->message;
			if (itIs) {
				counter far *c;
				unsigned long took;

				c = &runCounters[m->counter];
				took = what->value;
				c->calls++;
				c->time += took;
				if (c->longest < took) {
					c->longest = took;
					c->longestCall = c->calls;
				}
				break;
			}
		}
		return 0;
	}
	return 1;
}

void far countMessage(int message, area far *a)
{
	noted n;

	n.value = (unsigned)message;
	n.at = a->at;
	forEach(messageAreas, (visitor)noteMessage, &n);
}

void far countMessageTime(unsigned long took, area far *a)
{
	noted n;

	n.value = took;
	n.at = a->at;
	forEach(messageAreas, (visitor)noteTime, &n);
}

/* ---- the dialog */
int far countChosen(void *context)
{
	return listCount(chosenMessages);
}

char * far chosenLine(int n, void *context)
{
	messageName(scratch, (int)listItem(chosenMessages, n) - 1);
	return scratch;
}

int far isOtherNumber(int number, int wanted)
{
	return number != wanted;
}

int far chooseMessagesEvent(dialog *d, int item, int event, choice *c, int key)
{
	int i;

	switch (event) {
	case DE_PREPARE: {
		dialogItem *l;

		l = &d->items[ITEM_LIST];
		l->of.choice.flags = FIND_NOTHING;
		l->of.choice.source = &c->lines;
		for (i = 0; i < CLASSES; i++)
			switchBoxOn(d, i + ITEM_CLASSES, c->classes & (1 << i));
	}					/* no break in the original either */
	case DE_KEY:				/* Enter in the line is "Add" */
		if (key == K_ENTER || key == K_DOUBLE_CLICK)
			switch (item) {
			case ITEM_NAME:
				d->items[ITEM_ADD].flags |= DF_DEFAULT;
				break;
			default:
				d->items[ITEM_ADD].flags &= ~DF_DEFAULT;
			}
		break;
	case DE_ENTERED:
		switch (item) {
		case ITEM_NAME:
			d->items[ITEM_OK].flags &= ~(DF_ON | DF_AT_START);
			d->items[ITEM_OK].flags |= DF_CHANGED;
			d->items[ITEM_ADD].flags |= DF_CHANGED | DF_ON | DF_AT_START;
			break;
		case ITEM_LIST:
		case ITEM_CLASSES:
		case ITEM_CLASSES + 1:
		case ITEM_CLASSES + 2:
		case ITEM_CLASSES + 3:
		case ITEM_CLASSES + 4:
		case ITEM_CLASSES + 5:
		case ITEM_CLASSES + 6:
		case ITEM_CLASSES + 7:
		case ITEM_CLASSES + 8:
			d->items[ITEM_ADD].flags &= ~(DF_ON | DF_AT_START);
			d->items[ITEM_ADD].flags |= DF_CHANGED;
			d->items[ITEM_OK].flags |= DF_CHANGED | DF_ON | DF_AT_START;
			break;
		}
		break;
	case DE_PRESSED:
	case DE_DONE:
		switch (item) {
		case ITEM_DELETE:
			i = chosenNumber(d, ITEM_LIST);
			if (i)
				removeRange(chosenMessages, i, 1, 0);
			d->items[ITEM_LIST].flags |= DF_CHANGED;
			return GO_TO(ITEM_LIST);
		case ITEM_REMOVE_ALL:
			emptyList(chosenMessages);
			d->items[ITEM_LIST].flags |= DF_CHANGED;
			return GO_TO(ITEM_NAME);
		case ITEM_ADD_ALL: {		/* and no classes any more */
			int number;

			emptyList(chosenMessages);
			for (i = 0; i < CLASSES; i++) {
				switchBoxOn(d, i + ITEM_CLASSES, 0);
				d->items[i + ITEM_CLASSES].flags |= DF_CHANGED;
			}
			for (i = 0;; i++) {
				number = messageInTable(i);
				if (++number <= 0)
					break;
				if (!findItem(chosenMessages, (void *)number))
					addItem(chosenMessages, (void *)number);
			}
			d->items[ITEM_LIST].flags |= DF_CHANGED;
			return GO_TO(ITEM_LIST);
		}
		case ITEM_ADD: {
			char *text;
			int number;

			text = itemText(d, ITEM_NAME);
			number = findNumberNamed(text);
			if (number == -1)
				if ((number = numberOf(text)) == -1) {
					showMessage(&errors[NO_SUCH_MESSAGE]);
					return GO_TO(ITEM_NAME);
				}
			number++;
			if (forEach(chosenMessages, (visitor)isOtherNumber, (void *)number)) {
				addItem(chosenMessages, (void *)number);
				d->items[ITEM_LIST].flags |= DF_CHANGED;
				setInputString(d, ITEM_NAME, 0, KEEP_TEXT);
			}
			return GO_TO(ITEM_NAME);
		}
		case ITEM_OK:
			c->classes = 0;
			for (i = 0; i < CLASSES; i++)
				if (isChecked(d, i + ITEM_CLASSES))
					c->classes |= 1 << i;
			break;
		}
		break;
	}
	return 0;
}

/* a message that was counted before keeps its counter */
int far chooseMessages(area far *a)
{
	char added = 0;
	address at;
	int answer;
	int i;
	list *made;
	countedMessage *new, *old;
	char tooMany;
	int j;
	counter far *c;
	choice chosen;
	messageArea *t;

	at = a->at;
	chosen.lines.text = (lineText)chosenLine;
	chosen.lines.count = (lineCounter)countChosen;
	chosen.lines.colour = 0;
	chosen.lines.context = 0;
	chosen.lines.key = 0;
	chosenMessages = newList(0);
	chosen.classes = 0;
	for (i = 1; listCount(messageAreas) >= i; i++) {
		t = listItem(messageAreas, i);
		if (!compareAddresses(&at, &t->at))
			break;
	}
	if (listCount(messageAreas) < i) {
		if (!keepMessageArea((area far *)&at)) {	/* it looks at the address only */
			showMessage(&errors[TOO_MANY_MESSAGES]);
			return 0;
		}
		t = listItem(messageAreas, i);
		added++;
	}
	for (i = 1; listCount(t->messages) >= i; i++) {
		countedMessage *m;

		m = listItem(t->messages, i);
		if (m->message & MESSAGE_CLASS)
			chosen.classes |= 1 << (m->message & 0xFF);
		else
			addItem(chosenMessages, (void *)(m->message + 1));
	}
	answer = runDialogBox(&messageDialog, (dialogHandler)chooseMessagesEvent, &chosen);
	if (answer) {
		made = newList(0);
		tooMany = 0;
		for (i = 1; listCount(chosenMessages) >= i; i++) {
			countedMessage *m;

			m = newZeroed(sizeof(countedMessage));
			m->message = (int)listItem(chosenMessages, i) - 1;
			addItem(made, m);
		}
		for (i = 0; i < CLASSES; i++)
			if (chosen.classes & (1 << i)) {
				countedMessage *m;

				m = newZeroed(sizeof(countedMessage));
				m->message = MESSAGE_CLASS | i;
				addItem(made, m);
			}
		for (i = 1; listCount(made) >= i; i++) {
			new = listItem(made, i);
			for (j = 1; listCount(t->messages) >= j; j++) {
				old = listItem(t->messages, j);
				if (old->message == new->message) {
					new->counter = old->counter;
					old->counter = 0;
					break;
				}
			}
		}
		for (j = 1; listCount(t->messages) >= j; j++) {
			old = listItem(t->messages, j);
			if (old->counter)
				freeMessageCounter(old->counter);
		}
		for (i = 1; listCount(made) >= i; i++) {
			new = listItem(made, i);
			if (!new->counter)
				new->counter = newMessageCounter();
			if (!new->counter) {
				tooMany = 1;
				break;
			}
			c = &runCounters[new->counter];
			c->at = at;
			MESSAGE_OF(c) = new->message;
			AREA_OF_MESSAGE(c) = findArea(&at) - areaAtPlace(0);
		}
		if (tooMany)		/* bug (read, not run): this goes up from the last one, so of the messages without a counter only the last
					   is taken out */
			for (i = listCount(made); i >= 1; i++) {
				new = listItem(made, i);
				if (!new->counter)
					removeRange(made, i, 1, 1);
			}
		disposeListAndItems(t->messages);
		t->messages = made;
		if (tooMany)
			showMessage(&errors[TOO_MANY_MESSAGES]);
	} else if (added) {
		disposeListAndItems(t->messages);
		removeRange(messageAreas, listCount(messageAreas), 1, 1);
	}
	disposeList(chosenMessages);
	return answer;
}

/* ---- going through all counters */
void far firstMessage(void)
{
	nextInList = nextArea = 1;
}

int far nextMessage(void)
{
	messageArea *t;
	countedMessage *m;

	for (;;) {
		t = listItem(messageAreas, nextArea);
		if (!t)
			return 0;
		m = listItem(t->messages, nextInList++);
		if (m)
			return m->counter;
		nextInList = 1;
		nextArea++;
	}
}

void far nameTheMessage(char *to, unsigned message)
{
	char name[40];
	char *blank;

	if (message & MESSAGE_CLASS) {
		strcpy(name, classNames[message & ~MESSAGE_CLASS]);
		blank = strchr(name, ' ');
		if (blank)
			*blank = 0;
	} else
		messageName(name, message);
	sprintf(to, "(%s)", name);
}

/* ---- for the files .tfa: the choices */
int far noteNumber(countedMessage *m, list *numbers)
{
	addItem(numbers, (void *)m->message);
	return 1;
}

typedef struct {
	messageListVisitor visit;
	int context;
} listVisit;

int far visitMessageList(messageArea *t, listVisit *v)
{
	int answer;
	list *numbers;

	numbers = newList(0);
	forEach(t->messages, (visitor)noteNumber, numbers);
	answer = v->visit(findArea(&t->at), numbers, v->context);
	disposeList(numbers);
	return answer;
}

void far forEachMessageList(messageListVisitor visit, int context)
{
	listVisit v;

	v.context = context;
	v.visit = visit;
	forEach(messageAreas, (visitor)visitMessageList, &v);
}

void far addMessageArea(address *at, int *messages, int count)
{
	messageArea *t;
	countedMessage *m;

	t = newMessageArea(at);
	while (count--) {
		m = newZeroed(sizeof(countedMessage));
		m->counter = newMessageCounter();
		m->message = *messages++;
		addItem(t->messages, m);
	}
}

/* ---- */
int far setWindowProcedure(area far *a, int on)
{
	int i;
	messageArea *t;

	switch (on) {
	case 0:
		makeUsualArea(a);
		i = 1;
		while (listCount(messageAreas) >= i) {
			t = listItem(messageAreas, i);
			/* bug (read, not run): A is far, and only its offset is passed on. So an address somewhere in DGROUP is compared, and the
			   list stays until renewMessageAreas() */
			if (compareAddresses(&t->at, (address *)a))
				i++;
			else {
				disposeListAndItems(t->messages);
				removeRange(messageAreas, i, 1, 1);
				break;
			}
		}
		break;
	case 1:
		makeWindowProcedure(a);
		if (!keepMessageArea(a)) {
			makeUsualArea(a);
			redraw = 1;
			updateScreen(0);
			showMessage(&errors[TOO_MANY_MESSAGES]);
			return 0;
		}
		break;
	}
	return 1;
}

list ** far messageListOf(void)
{
	return &messageAreas;
}

/* ---- in the files .tfs: the counts */
#define MR_MESSAGE	0xA001		/* its number, and then ... */
#define MR_AREA		0xA002		/* the name of a window procedure */
#define MR_COUNTER	0xA003		/* ... its counter. An empty one ends the area */
#define MR_END		0xA004		/* empty */

int far saveMessage(countedMessage *m, int file)
{
	counter c;

	c = runCounters[m->counter];
	writeRecordToFile(file, MR_MESSAGE, sizeof(int), &m->message);
	writeRecordToFile(file, MR_COUNTER, sizeof(counter), &c);
	return 1;
}

int far saveMessageArea(messageArea *t, int file)
{
	area far *a;
	char name[82];

	a = findArea(&t->at);
	addressText(&a->at, name, a->kind);
	writeRecordToFile(file, MR_AREA, strlen(name), name);
	forEach(t->messages, (visitor)saveMessage, (void *)file);
	writeRecordToFile(file, MR_COUNTER, 0, 0);
	return 1;
}

int far saveMessageCounts(int file)
{
	writeRecordToFile(file, AR_MESSAGE_COUNTS, 0, 0);
	forEach(messageAreas, (visitor)saveMessageArea, (void *)file);
	return writeRecordToFile(file, MR_END, 0, 0);
}

/* for forEach(): goes on until foundArea is the one at AT */
int far isMessageArea(messageArea *t, address *at)
{
	if (!compareAddresses(at, &t->at)) {
		foundArea = t;
		return 0;
	}
	return 1;
}

/* the areas are there already, with their messages for the file has all of a file .tfa in front. bug (read, not run): without MR_END this never ends */
int far readMessageCounts(int file)
{
	int failed = 0;
	address at;
	counter far *c;
	int i;
	int ended = 0;
	int length;
	int hasArea = 0;
	int message;
	countedMessage *m;
	counter from;
	char name[82];
	int done;

	while (!ended) {
		done = 0;
		switch (readHeader(file, &length)) {
		case MR_MESSAGE:
			c = 0;
			readRecordFromFile(file, done = smaller(length, sizeof(int)), &message);
			for (i = 1; listCount(foundArea->messages) >= i; i++) {
				m = listItem(foundArea->messages, i);
				if (m->message == message) {
					c = &runCounters[m->counter];
					break;
				}
			}
			break;
		case MR_AREA:
			if (!hasArea) {
				readRecordFromFile(file, done = smaller(length, 80), name);
				name[done] = 0;
				if (!evaluateRoutine(&at, name, 0) || forEach(messageAreas, (visitor)isMessageArea, &at))
					failed = 1;
				hasArea = 1;
			} else
				failed = 1;
			break;
		case MR_COUNTER:
			if (length == 0)
				hasArea = 0;
			else if (hasArea && c) {
				readRecordFromFile(file, done = smaller(length, sizeof(counter)), &from);
				c->calls = from.calls;
				c->time = from.time;
				c->longest = from.longest;
				c->longestCall = from.longestCall;
			} else
				failed = 1;
			break;
		case MR_END:
			ended = 1;
			break;
		default:
			failed = 1;
		}
		if (!skipRecord(file, length - done))
			failed = 1;
	}
	return failed;
}

void far forgetMessages(void)
{
	disposeItems(messageAreas);
}
