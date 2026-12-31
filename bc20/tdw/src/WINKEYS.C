/* tdw: seg037_0BCF */
/* tdw opts: -mm -2 -O -d -Z -v -Fc -B -Tm5 */
/* tdw bc30: seg047_0C25 */
/* tprofw bc30: seg040_0C25 */
/* WINKEYS.C: a keyboard like the BIOS's, from what Windows tells of all keys and mouse buttons while the debugger has the screen; the
   change between the debugger and the debugged program; and what else has to be done in assembler. The first half is WREMOTE's source
   KEYBOARD.C, with the mouse pointer and Turbo Pascal in addition */
#include <dos.h>
#include "TASKS.H"
#include "LOADPROG.H"
#include "PROGRAM.H"
#include "MEMORY.H"
#include "KEYS.H"
#include "SCREEN.H"
#include "TOOLS.H"
#include "WINAPI.H"
#include "WINDEBUG.H"
#include "WINMOUSE.H"
#include "WINSELF.H"

#define BIOS_DATA	0x40	/* the segment of the BIOS's variables */
#define BIOS_SHIFTS	0x17	/* there: the state of the shift keys */
#define QUEUESIZE	16
#define STACKSIZE	128	/* words */

/* bits of shifts, as in the BIOS's byte */
#define RIGHT_SHIFT	1
#define LEFT_SHIFT	2
#define SHIFT		(RIGHT_SHIFT | LEFT_SHIFT)
#define CTRL		4
#define ALT		8
#define LOCKS		0x10	/* this one and the higher ones are toggles */
#define SCROLL_ON	0x10
#define NUM_ON		0x20
#define CAPS_ON		0x40

/* a key in the queue that ToAscii() must still translate: Windows's code of the key with these */
#define UNTRANSLATED	0x8000
#define WITH_ALT	0x4000
#define WITH_SHIFT	0x2000
#define WITH_CTRL	0x1000

#define RELEASED	0x80	/* in a scan code */
#define SCROLL_KEY	0x46	/* its scan code */
#define KEY_EQUALS	0xBB
#define KEY_MINUS	0xBD

#define K_CTRL_F1	0x15E	/* a code of the BIOS that KEYS.H does not need */

/* which buttons of the mouse are down */
#define LEFT_BUTTON	1
#define RIGHT_BUTTON	2

/* what happened to the mouse */
#define MOVED		1
#define LEFT_DOWN	2
#define LEFT_UP		4
#define RIGHT_DOWN	8
#define RIGHT_UP	0x10

/* what Windows's emulator WIN87EM.DLL tells of itself */
struct emulatorInfo {
	int version;
	int stateSize;
	int other[4];
};
typedef int (far pascal *emulatorProc)(void far *state, int size);

#define EMULATOR_REGS	0x119	/* in its state: its stack of registers */
#define EMULATOR_REG	12	/* bytes of one of them */
#define EMULATOR_TOP	0x6E	/* the address after the last one in use, */
#define FIRST_ADDRESS	0xAFu	/* and the address of the first */
#define EXPONENT_BIAS	0x3FFF	/* the emulator keeps the exponent without it */
#define TAG_EMPTY	3	/* in the 8087's tag word: nothing in the register */

/* the memory that Turbo Pascal for Windows writes its requests in: startConversation() tells all windows where it is */
struct request {
	int busy;		/* Turbo Pascal sets it, and the debugger takes it back when it is ready for the next one */
	HANDLE window;		/* Turbo Pascal's; 0: it has not answered */
	int task;		/* the debugged program's */
	int command;
	union {
		char text[80];
		int none;	/* for RQ_ENDED: 0 */
	} with;
};
#define RQ_LOAD		1		/* load the program in text: its name and arguments */
#define RQ_QUIT		2
#define RQ_ENDED	3		/* from the debugger: it ends */

static unsigned keyBuffer[];
#ifdef BC30
static HANDLE emulator = 0;	/* stays loaded when the debugger begins once more */
#endif
static unsigned *tail = keyBuffer;
static unsigned *head = keyBuffer;
static int translated = 0;	/* a key that biosKey(1) has seen but nobody has taken */
static char shifts = 0;
static char locksDown = 0;
static char shiftScans[] = { 7, 0x3A, 0x45, 0x46, 0x38, 0x1D, 0x2A, 0x36 };	/* their number, and scan codes */
static char shiftBits[] = { CAPS_ON, NUM_ON, SCROLL_ON, ALT, CTRL, LEFT_SHIFT, RIGHT_SHIFT };
static char buttons = 0;
static int altLetters[] = {		/* the BIOS's codes of Alt and A to Z */
	0x11E, 0x130, 0x12E, 0x120, 0x112, 0x121, 0x122, 0x123, 0x117, 0x124, 0x125, 0x126, 0x132,
	0x131, 0x118, 0x119, 0x110, 0x113, 0x11F, 0x114, 0x116, 0x12F, 0x111, 0x12D, 0x115, 0x12C
};
static int altDigits[] = { 0x181, 0x178, 0x179, 0x17A, 0x17B, 0x17C, 0x17D, 0x17E, 0x17F, 0x180 };
static char busy = 0;			/* hook() runs */
/* the counter of Windows' mouse pointer, which shows while that is not below 0: before the debugger began, the one that the program
   has while it runs, and the debugger's own */
static int firstPointer = 0;
static int programPointer = 0;
static int ourPointer = 0;	/* 3.0 does not use it any more */
#ifdef BC30
static char pointerHidden = 0;		/* hideWindowsPointer() has been here */
#endif
#ifndef PROFILER
static emulatorProc saveFpu = 0;
static emulatorProc restoreFpu = 0;
#endif
static struct request far *requests = 0;
static int loadTried = 0;		/* is only set */

/* match: 3.0's compiler puts these in the reverse of this order; 2.0's in the order of a sum over their names */
static unsigned keyBuffer[QUEUESIZE];
static unsigned scanCode;		/* of the event, and RELEASED; also a key's code while it is made */
static int pendingKey;
static unsigned keepSS;
static int ourStack[STACKSIZE + 1];
#ifndef PROFILER
static int saveSize;
static char *emuState;
#endif
#ifndef BC30
static HANDLE emulator;
#endif

/* puts a key in the queue; when it is full the last one is lost. code is as the BIOS has it, the scan code and
   the character; 100h and the scan code for a key without a character; or a key that is UNTRANSLATED */
static void near putKey(int code)
{
	unsigned *next;

	*tail = code;
	next = tail + 1;
	if (next >= keyBuffer + QUEUESIZE)
		next = keyBuffer;
	if (next != head)
		tail = next;
}

/* the place of c in s, whose first byte is its length; -1 when it is not there */
static int near position(char *s, char c)
{
	char *p;
	int i;

	p = s;
	for (i = 0; i < *(unsigned char *)s; i++)
		if (*++p == c)
			return i;
	return -1;
}

/* the shift keys that are down, for a key that must still be translated */
static int near shiftFlags(void)
{
	int flags;

	flags = UNTRANSLATED;
	if (shifts & ALT)
		flags |= WITH_ALT;
	if (shifts & CTRL)
		flags |= WITH_CTRL;
	if (shifts & SHIFT)
		flags |= WITH_SHIFT;
	return flags;
}

#ifdef BC30
#define PUT(code)	putKey(code)
#else
/* match: the loop keeps the two calls that are made with this apart from the others */
#define PUT(code)	do { putKey(code); } while (0)
#endif

/* Windows has got a message from the keyboard or the mouse, in ax; cx has the key: Windows's code of it, and above that
   the scan code */
static void near event(void)
{
	unsigned char scan;
	int i;
	char bits;
	POINT mouse;
	unsigned what;
	unsigned code;

	what = _AX;
	code = _CX;
	if (what != WM_KEYUP && what != WM_KEYDOWN) {
		bits = 0;
		GetCursorPos(&mouse);
		switch (what) {
		case WM_MOUSEMOVE:
			bits = MOVED;
			break;
		case WM_LBUTTONUP:
			buttons &= ~LEFT_BUTTON;
			bits = LEFT_UP;
			break;
		case WM_LBUTTONDOWN:
			buttons |= LEFT_BUTTON;
			bits = LEFT_DOWN;
			break;
		case WM_RBUTTONUP:
			buttons &= ~RIGHT_BUTTON;
			bits = RIGHT_UP;
			break;
		case WM_RBUTTONDOWN:
			buttons |= RIGHT_BUTTON;
			bits = RIGHT_DOWN;
			break;
#ifndef BC30
		case WM_LBUTTONDBLCLK:
			break;
#endif
		}
		windowsMouse(bits, buttons, mouse);
		asm	stc
		return;
	}
	if (what == WM_KEYUP)
		code |= RELEASED << 8;
	scan = code >> 8;
	scanCode = scan;
	scan &= ~RELEASED;
#ifdef BC30
	if ((i = position(shiftScans, scan)) >= 0) {
#else
	i = position(shiftScans, scan);
	if (i >= 0) {
#endif
		bits = shiftBits[i];
		if (scanCode & RELEASED) {
			if (bits >= LOCKS) {
				locksDown &= ~bits;
				goto done;
			}
			shifts &= ~bits;
			if (bits == ALT && pendingKey) {
				scanCode = 0;
				putKey(pendingKey);
			}
			goto done;
		}
		if (scan == SCROLL_KEY && (shifts & CTRL)) {
			ctrlBreakHit++;
			putKey(0);
			goto done;
		}
		if (bits >= LOCKS) {
			if (!(locksDown & bits)) {
				locksDown |= bits;
				shifts ^= bits;
			}
			goto done;
		}
		else {
			pendingKey = 0;
			shifts |= bits;
		}
		goto done;
	}
	if (scanCode & RELEASED)
		goto done;
	code &= 0xFF;
	/* bug (read, not run): the BIOS's codes of F11 and F12 are not next to the others. Shift with F11 and F12 comes out as Ctrl-F1 and
	   Ctrl-F2, Ctrl with them as Alt-F1 and Alt-F2, and Alt-F12 as Ctrl-Left */
	if (code >= VK_F1 && code <= VK_F12) {
		scanCode = code - VK_F1;
		if (shifts & CTRL)
			scanCode += K_CTRL_F1;
		else if (shifts & ALT)
			scanCode += K_ALT_F1;
		else if (shifts & SHIFT)
			scanCode += K_SHIFT_F1;
		else
			scanCode += K_F1;
		putKey(scanCode);
		goto done;
	}
	if (code >= 'A' && code <= 'Z') {
		if ((shifts & (CTRL | ALT)) == (CTRL | ALT))
			putKey(code | shiftFlags());
		else if (shifts & CTRL)
			putKey(code - 'A' + 1);
		else if (shifts & ALT)
			PUT(altLetters[code - 'A']);
		else
			putKey(code | shiftFlags());
		goto done;
	}
	if (code >= '0' && code <= '9') {
		if ((shifts & (CTRL | ALT | SHIFT)) == (CTRL | ALT))
			putKey(code | shiftFlags());
		else if ((shifts & (CTRL | ALT | SHIFT)) == ALT)
			PUT(altDigits[code - '0']);
		else
			putKey(code | shiftFlags());
		goto done;
	}
	switch (code) {
	case VK_LEFT:
		putKey(shifts & CTRL ? K_CTRL_LEFT : shifts & SHIFT ? K_SHIFT_LEFT : K_LEFT);
		goto done;
	case VK_RIGHT:
		putKey(shifts & CTRL ? K_CTRL_RIGHT : shifts & SHIFT ? K_SHIFT_RIGHT : K_RIGHT);
		goto done;
	case VK_UP:
		putKey(shifts & SHIFT ? K_SHIFT_UP : K_UP);
		goto done;
	case VK_DOWN:
		putKey(shifts & SHIFT ? K_SHIFT_DOWN : K_DOWN);
		goto done;
	case VK_PRIOR:
		putKey(shifts & CTRL ? K_CTRL_PGUP : shifts & SHIFT ? K_SHIFT_PGUP : K_PGUP);
		goto done;
	case VK_NEXT:
		putKey(shifts & CTRL ? K_CTRL_PGDN : shifts & SHIFT ? K_SHIFT_PGDN : K_PGDN);
		goto done;
	case VK_HOME:
		putKey(shifts & CTRL ? K_CTRL_HOME : shifts & SHIFT ? K_SHIFT_HOME : K_HOME);
		goto done;
	case VK_END:
		putKey(shifts & CTRL ? K_CTRL_END : shifts & SHIFT ? K_SHIFT_END : K_END);
		putKey(0);		/* bug (read, not run): End gives a second key, 0. biosKey(KEY_WAITS) throws it away, but
					   biosKey(GET_KEY) alone would answer it */
		goto done;
	case VK_INSERT:
		putKey(K_INS);
		goto done;
	case VK_DELETE:
		putKey(K_DEL);
		goto done;
	case VK_RETURN:
		putKey(K_ENTER);
		goto done;
	case VK_BACK:
		putKey(K_BACKSPACE);
		goto done;
	case VK_TAB:
		putKey(shifts & SHIFT ? K_SHIFT_TAB : K_TAB);
		goto done;
	}
	if (code == VK_SPACE && (shifts & ALT)) {
		putKey(K_ALT_BLANK);
		goto done;
	}
	if (code == KEY_MINUS && (shifts & (CTRL | ALT)) == ALT) {
		putKey(K_ALT_MINUS);
		goto done;
	}
	if (code == KEY_EQUALS && (shifts & (CTRL | ALT)) == ALT) {
		putKey(K_ALT_EQUALS);
		goto done;
	}
	else
		putKey(code | shiftFlags());
#ifdef BC30
	goto done;
#else
	(void)0;	/* match: keeps the other calls of putKey() apart from this one */
#endif
done:
	asm	stc
}

/* Windows calls this for each such message, with any ds and ss */
void far hook(void)
{
	asm	push	es
	asm	push	ds
	asm	push	ax
	asm	push	bx
	asm	push	cx
	asm	push	dx
	asm	mov	bx, DGROUP
	asm	mov	ds, bx
	if (busy == 0) {
		busy++;
		asm	mov	keepSS, ss
		asm	mov	ourStack[STACKSIZE * 2], sp
		asm	mov	ss, bx
		asm	mov	sp, offset ourStack + STACKSIZE * 2
		event();
		asm	mov	ss, keepSS
		asm	mov	sp, ourStack[STACKSIZE * 2]
		busy--;
	}
	asm	pop	dx
	asm	pop	cx
	asm	pop	bx
	asm	pop	ax
	asm	pop	ds
	asm	pop	es
}

/* the counter of Windows' mouse pointer as it was: asking lowers it by one */
static int near pointerLevel(void)
{
	return ShowCursor(0) + 1;
}

/* shows or hides the pointer until the counter is LEVEL */
static void near setPointerLevel(int level)
{
	level -= pointerLevel() - 1;
	while (level > 0) {
		level--;
		ShowCursor(1);
	}
	while (level < 0) {
		level++;
		ShowCursor(0);
	}
}

#ifdef BC30
/* the debugger's screen is on: no pointer of Windows */
void far hideWindowsPointer(void)
{
	if (!pointerHidden) {
		programPointer = pointerLevel();
		setPointerLevel(-1);
		pointerHidden++;
	}
}

/* the program's screen is on: Windows' pointer is as it was */
void far giveWindowsPointer(void)
{
	if (pointerHidden) {
		setPointerLevel(programPointer);
		pointerHidden--;
	}
}
#endif

/* at the start: keys go to hook(), and Windows's 8087 emulator is loaded */
void far enterWindows(void)
{
	if (!(GetWinFlags() & (WF_STANDARD | WF_ENHANCED)))
#ifdef BC30
		fatal("Can't run in real mode");
#else
		fatal("Can't run TDW in real mode");
#endif
	SetErrorMode(SEM_FAILCRITICALERRORS);
#ifdef BC30
	setPointerLevel(firstPointer = programPointer = pointerLevel());
	SetEventHook(hook);
	if (emulator == 0)
		emulator = LoadLibrary("win87em.dll");
#else
	firstPointer = programPointer = pointerLevel();
	setPointerLevel(-1);
	SetEventHook(hook);
	emulator = LoadLibrary("win87em.dll");
#endif
}

/* the program has stopped: Windows' pointer and its errors of files are the debugger's again, the shift keys are as the BIOS has
   them, and the keys go to hook() */
void far comeFromProgram(void)
{
	SetErrorMode(SEM_FAILCRITICALERRORS);
#ifndef BC30
	if (programShown) {
		programPointer = pointerLevel();
		setPointerLevel(ourPointer);
	}
#endif
	shifts = *(char far *)MK_FP(lowSelector(BIOS_DATA), BIOS_SHIFTS);
	SetEventHook(hook);
}

/* at the end */
void far leaveWindows(void)
{
	SetEventHook(0);
	setPointerLevel(firstPointer);
	SetErrorMode(0);
}

/* before the program runs: the keys are Windows' again, and the pointer and the errors of files the program's */
void far goToProgram(void)
{
	SetEventHook(0);
#ifndef BC30
	if (programShown) {
		ourPointer = pointerLevel();
		setPointerLevel(programPointer);
	}
#endif
	SetErrorMode(0);
}

/* takes a key from the queue, which must have one */
static int far getKey(void)
{
	int code;

	asm	cli
	code = *head;
	head++;
	if (head >= keyBuffer + QUEUESIZE)
		head = keyBuffer;
	asm	sti
	return code;
}

/* A key from the queue as the BIOS would give it; one that biosKey(KEY_WAITS) has translated already is not done again. A key that
   has no character is taken from the queue here and gives 0.
   bug (read, not run): that is right after biosKey(KEY_WAITS) only. When biosKey(GET_KEY) has waited for such a key and taken it,
   a second one is taken; with none there the queue then seems to hold its fifteen old keys */
static int far translateKey(int code)
{
	unsigned char c;
	unsigned char state[256];
	int ascii[64];

	c = code;
	if (translated)
		return translated;
	if (!(code & UNTRANSLATED))
		return code;
	GetKeyboardState(state);
	state[VK_SHIFT] = code & WITH_SHIFT ? KEY_IS_DOWN : 0;
	state[VK_CONTROL] = code & WITH_CTRL ? KEY_IS_DOWN : 0;
	state[VK_MENU] = code & WITH_ALT ? KEY_IS_DOWN : 0;
	switch (ToAscii(c, 0, state, ascii, 0)) {
	case 1:
		AnsiToOemBuff((char *)ascii, (char *)ascii, 1);
		translated = ascii[0] & 0xFF;
		if (translated == '=' && (code & (WITH_ALT | WITH_SHIFT | WITH_CTRL)) == (WITH_ALT | WITH_SHIFT))
			return translated = K_ALT_EQUALS;
		if (translated == ' ')
			translated = K_SPACE;
		return translated;
	case 2:			/* an accent that no letter came after. bug (read, not run): AnsiToOemBuff() takes the two as bytes next to
				   each other, putKey() the second as a word of its own; one of the two is wrong */
		AnsiToOemBuff((char *)ascii, (char *)ascii, 2);
		putKey(ascii[1]);
		return translated = ascii[0] & 0xFF;
	}
	getKey();
	return 0;
}

/* like the BIOS's interrupt 16h: GET_KEY waits for a key and takes it, KEY_WAITS only looks and gives 0 when there is none,
   GET_SHIFTS gives the shift keys.
   match: the results are what the statements before the returns leave in ax. With "return code;" and so on
   the compiler joins the jumps to the function's end */
int far biosKey(int command)
{
	int code;

	switch (command) {
	case GET_KEY:
		while (head == tail)
			;
		code = getKey();
		code = translateKey(code);
		translated = 0;
		return;			/* code */
	case KEY_WAITS:
		if (head == tail)
			return 0;
		code = *head;
		if (code == 0)		/* Ctrl-Break has put it there: it is thrown away */
			biosKey(GET_KEY);
		translateKey(code);
		return;
	case GET_SHIFTS:
		_AX = shifts;
		return;
	}
	(void)0;	/* match: there is a jump to the function's end before it */
}

/* setjmp() of the library */
int far setjmp(taskState *buffer)
{
	asm	pushf
	asm	pop	bx
	asm	mov	dx, es
	asm	mov	cx, di
	asm	mov	di, [bp + 6]
	asm	push	ds
	asm	pop	es
	asm	cld
	asm	lea	ax, [bp + 6]
	asm	stosw				/* sp */
	asm	mov	ax, ss
	asm	stosw
	asm	xchg	ax, bx
	asm	stosw				/* the flags */
	asm	mov	ax, [bp + 4]
	asm	stosw				/* cs */
	asm	mov	ax, [bp + 2]
	asm	stosw				/* ip */
	asm	mov	ax, [bp]
	asm	stosw				/* bp */
	asm	xchg	ax, cx
	asm	stosw				/* di */
	asm	mov	ax, dx
	asm	stosw				/* es */
	asm	xchg	ax, si
	asm	stosw
	asm	mov	ax, ds
	asm	stosw
	asm	mov	es, dx
	return 0;
}

/* The mouse at the start: Windows' pointer goes to the middle of the screen, and the screen's size in points is written. Is there a
   mouse? */
int far startPointer(int *width, int *height)
{
	*width = GetSystemMetrics(SM_CXSCREEN);
	*height = GetSystemMetrics(SM_CYSCREEN);
	SetCursorPos(*width / 2, *height / 2);
	return GetSystemMetrics(SM_MOUSEPRESENT);
}

/* Windows' pointer to a place of the screen, in points */
void far movePointer(int x, int y)
{
	SetCursorPos(x, y);
}

/* Caps Lock, Num Lock and Scroll Lock for Windows as the debugger has them */
void far setLockKeys(void)
{
	char state[256];

	GetKeyboardState(state);
	state[VK_CAPITAL] = shifts & CAPS_ON ? KEY_IS_TOGGLED : 0;
	state[VK_NUMLOCK] = shifts & NUM_ON ? KEY_IS_TOGGLED : 0;
	state[VK_SCROLL] = shifts & SCROLL_ON ? KEY_IS_TOGGLED : 0;
	SetKeyboardState(state);
}

#ifndef PROFILER	/* which does not show the 8087's registers */
/* Fills savedFpu from the emulator's state, with its registers changed to the 8087's form */
void far fetchEmulator(void)
{
	char *from;
	int place;
	struct emulatorInfo info;
	int used;
	int i;

	if (saveFpu == 0) {
		saveFpu = (emulatorProc)GetProcAddress(emulator, "__WIN87EMSAVE");
		restoreFpu = (emulatorProc)GetProcAddress(emulator, "__WIN87EMRESTORE");
		(*(emulatorProc)GetProcAddress(emulator, "__WIN87EMINFO"))(&info, sizeof(info));
		saveSize = info.stateSize;
		emuState = newBlock(saveSize);
	}
	(*saveFpu)(emuState, saveSize);
	used = (*(int *)(emuState + EMULATOR_TOP) - FIRST_ADDRESS) / EMULATOR_REG;
	asm	noemul
	asm	fstcw	word ptr savedFpu
	asm	fstsw	word ptr savedFpu.status
	savedFpu.tags = 0;
	for (i = 0; i < REGISTERS; i++) {
		from = emuState + (used - i - 1) * EMULATOR_REG + EMULATOR_REGS;
		place = i + savedFpu.status.bits.top & 7;
		savedFpu.registers[i] = *(number80 *)from;
		savedFpu.registers[i].words[4] += EXPONENT_BIAS;
		savedFpu.tags |= (i < used ? 0 : TAG_EMPTY) << place * 2;
	}
	(*restoreFpu)(emuState, saveSize);
}

/* The emulator does not take the registers back.
   bug (read, not run): what the user changes in them has no effect */
void far storeEmulator(void)
{
}

#endif

/* Tells all windows with the DDE message for a new conversation, application "Turbo Pascal" and topic "[TDW]", where the memory for
   requests is. Turbo Pascal for Windows writes its window there; without that the memory is given back */
void far startConversation(void)
{
	int app;
	int topic;

	requests = (struct request far *)GlobalLock(GlobalAlloc(GMEM_NOT_BANKED | GMEM_ZEROINIT, sizeof(struct request)));
	requests->task = programTask();
	SendMessage(HWND_BROADCAST, WM_DDE_INITIATE, HIWORD(requests), MAKELONG(app = GlobalAddAtom("Turbo Pascal"), topic = GlobalAddAtom("[TDW]")));
	if (requests->window == 0) {
		GlobalFree(GlobalHandle(HIWORD(requests)));
		requests = 0;
	}
	GlobalDeleteAtom(app);
	GlobalDeleteAtom(topic);
}

/* waits up to 10 ticks until Turbo Pascal is ready, and takes the memory for a message to it. 0 when that is not possible */
static int near takeRequests(void)
{
	int i;

	if (requests && requests->window) {
		for (i = 0; requests->busy && i < 10; i++)
			waitTicks(1);
		if (!requests->busy) {
			requests->busy++;
			return 1;
		}
	}
	return 0;
}

/* does what Turbo Pascal has asked for: load a program, or quit */
void far obeyTurboPascal(void)
{
	char command[80];

	if (requests) {
		requests->task = programTask();
		if (requests->busy) {
			farStrcpy(command, requests->with.text);
			switch (requests->command) {
			case RQ_QUIT:
				requests->busy--;
				requests = 0;
				leave();
				break;
			case RQ_LOAD:
				loadTried = 0;
				loadOther(command);
				if (programState == PS_LOADED)
					statusToShow = 0;
				requests->task = programTask();
				requests->busy--;
				showNewProgram(1);
				break;
			}
		}
	}
}

/* the debugger ends: tells Turbo Pascal, if it is there and ready within 10 ticks */
void far endConversation(void)
{
	if (takeRequests()) {
		requests->command = RQ_ENDED;
		requests->with.none = 0;
		PostMessage(requests->window, WM_DDE_TERMINATE, requests->task, 0L);
	}
}
