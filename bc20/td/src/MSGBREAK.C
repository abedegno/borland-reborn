/* target: seg046 */
/* opts: -mm -O -d -Y -Z */
/* MSGBREAK.C: breakpoints on messages that Windows sends to a window, and the log of these messages. There is an INT3 at
   the start of the window's procedure. ovr187 has the window in which they are chosen */
#include "TD.H"
#include "E1.H"
#include "C1.H"
#include "C2.H"

/* where the arguments of a window procedure are when it starts: above its far return address */
#define ARG_LPARAM	4
#define ARG_MESSAGE	10
#define ARG_WINDOW	12

#define K_CTRL_PGDN	0x176		/* to the end of the list */
#define LOG_PANE	2

char logsMessages = 0;

extern char *logPlaceTexts[];		/* 5AA0h: "No", "Yes", "Both" */

int far pascal wordAt(unsigned segment, unsigned offset);		/* seg022_002C */
void far pascal changedKind(int kind);					/* WINDOWS.C */
void far pascal selectPane(window *w, int n);
void far redrawOrShow(void);
void far reportLog(char *format, ...);					/* ovr069 */
int far isOfClass(int message, int class);				/* the message is of that class */
void far messageLine(char *to, messageRecord *m);			/* a line of the log */
int far useMessagesLog(window *w, int key);				/* a key for the pane of the log */
void far forgetEveryTarget(window *w);					/* drops all breakpoints on messages; W may be 0 */

int far plantMessageBreak(register messageBreak *m)
{
	m->savedByte = readByte(&m->at);
	if (compareAddresses(&m->at, &programCounter))
		writeByte(&m->at, INT3);
	return 1;
}

void far plantMessageBreaks(void)
{
	forEach(messageBreaks, (visitor)plantMessageBreak, 0);
}

int far liftMessageBreak(register messageBreak *m)
{
	if (readByte(&m->at) == (char)INT3)
		writeByte(&m->at, m->savedByte);
	return 1;
}

void far liftMessageBreaks(void)
{
	forEach(messageBreaks, (visitor)liftMessageBreak, 0);
}

/* the program stands at a window procedure: is the message one that was chosen? *RESULT gets 1 to stop, or -1.
   bug: newZeroed() may give 0, and then the message is written over the start of the debugger's data */
int far testMessage(register messageBreak *m, char *result)
{
	char wanted = 0;
	int message, handle;

	message = wordAt(programStack, REG16(esp) + ARG_MESSAGE);
	handle = wordAt(programStack, REG16(esp) + ARG_WINDOW);
	if (compareAddresses(&programCounter, &m->at) == 0) {
		if (*result == 0)
			*result = -1;
		if (m->window == 0 || m->window == handle) {
			if (listCount(m->choices) == 0)
				wanted++;
			else {
				int n;
				char fits;
				messageChoice *c;

				for (n = 1; listCount(m->choices) >= n; n++) {
					c = listItem(m->choices, n);
					fits = 0;
					if (c->all)
						fits++;
					else
						fits = c->byClass ? isOfClass(message, c->class) : c->message == message;
					if (fits) {
						if (c->breaks)
							*result = 1;
						wanted = 1;
					}
				}
			}
			if (wanted) {
				address at;
				window *w;
				messageRecord *r;
				char text[80];

				r = newZeroed(sizeof(messageRecord));
				at.segment = programStack;
				at.offset = REG16(esp) + ARG_LPARAM;
				readBlock(&r->lParam, &at, sizeof(long));
				at.offset += sizeof(long);
				r->wParam = readWord(&at);
				r->message = message;
				r->window = handle;
				addItem(messageLog, r);
				if (listCount(messageLog) > MOST_MESSAGES)
					removeRange(messageLog, 1, 1, 1);
				changedKind(W_MESSAGES);
				if (logsMessages) {
					messageLine(text, r);
					reportLog(text);
				}
				if ((w = findKind(W_MESSAGES)) != 0) {
					selectPane(w, LOG_PANE);
					useMessagesLog(w, K_CTRL_PGDN);
				}
				redrawOrShow();
			}
		}
	}
	return 1;
}

int far messageArrived(void)
{
	char result;

	result = 0;
	forEach(messageBreaks, (visitor)testMessage, &result);
	return result;
}

int far relocateMessageBreak(register messageBreak *m, register segmentMove *move)
{
	if (m->at.segment == move->from)
		m->at.segment = move->to;
	return 1;
}

void far messageBreaksMoved(register int segment, register int number, int back)
{
	segmentMove move;

	if (back) {
		move.from = number;
		move.to = segment;
	} else {
		move.from = segment;
		move.to = number;
	}
	forEach(messageBreaks, (visitor)relocateMessageBreak, &move);
}

int far isElsewhere(register messageBreak *m, register address *at)
{
	return compareAddresses(&m->at, at);
}

int far isMessageBreak(register address *at)
{
	return !forEach(messageBreaks, (visitor)isElsewhere, at);
}

/* the menu's switch: do messages go to the Log window, too? */
int far toggleMessageLog(void)
{
	logsMessages = 1 - logsMessages;
	return 0;
}

char * far messageLogText(void)
{
	return logPlaceTexts[logsMessages];
}

void far clearMessages(void)
{
	disposeItems(messageLog);
	forgetEveryTarget(0);
	changedKind(W_MESSAGES);
}
