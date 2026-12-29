/* tdw: seg037_0BCF */
/* tdw opts: -mm -2 -O -d -Z -v -Fc -B -Tm5 */
/* WINKEYS.C: a keyboard like the BIOS's, from what Windows tells of all keys and mouse buttons while the debugger has the screen; the
   change between the debugger and the debugged program; and what else has to be done in assembler. The first half is WREMOTE's source
   KEYBOARD.C, with the mouse pointer and Turbo Pascal in addition */
#include <dos.h>
#include "TASKS.H"
#include "LOADPROG.H"
#include "PROGRAM.H"
#include "MEMORY.H"
#include "SCREEN.H"
#include "TOOLS.H"
#include "WINAPI.H"
#include "WINDEBUG.H"
#include "WINMOUSE.H"
#include "WINSELF.H"

#define BIOS_SHIFTS	0x17	/* 0040:0017, the state of the shift keys */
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

#define ALT_EQUALS	0x183	/* the BIOS's code */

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

#define EMULATOR_REGS	0x119	/* in its state: its stack of registers, 12 bytes each */
#define EMULATOR_TOP	0x6E	/* the address after the last one in use, */
#define FIRST_ADDRESS	0xAFu	/* and the address of the first */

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
static unsigned *tail = keyBuffer;
static unsigned *head = keyBuffer;
static int translated = 0;	/* a key that biosKey(1) has seen but nobody has taken */
static char shifts = 0;
static char locksDown = 0;
static char shiftKeys[] = { 7, 0x3A, 0x45, 0x46, 0x38, 0x1D, 0x2A, 0x36 };	/* their number, and scan codes */
static char shiftBits[] = { CAPS_ON, NUM_ON, SCROLL_ON, ALT, CTRL, LEFT_SHIFT, RIGHT_SHIFT };
static char buttons = 0;
static int altLetters[] = {		/* the BIOS's codes of Alt and A to Z */
	0x11E, 0x130, 0x12E, 0x120, 0x112, 0x121, 0x122, 0x123, 0x117, 0x124, 0x125, 0x126, 0x132,
	0x131, 0x118, 0x119, 0x110, 0x113, 0x11F, 0x114, 0x116, 0x12F, 0x111, 0x12D, 0x115, 0x12C
};
static int altDigits[] = { 0x181, 0x178, 0x179, 0x17A, 0x17B, 0x17C, 0x17D, 0x17E, 0x17F, 0x180 };
static char busy = 0;
/* the counter of Windows' mouse pointer, which shows while that is not below 0: before the debugger began, the debugger's and the
   program's */
static int firstPointer = 0;
static int ourPointer = 0;
static int programPointer = 0;
static emulatorProc saveFpu = 0;
static emulatorProc restoreFpu = 0;
static struct request far *requests = 0;
static int loadTried = 0;		/* is only set */

/* match: the compiler puts these in the order of a sum over their names */
static unsigned scanCode;		/* of the event, and RELEASED; also a key's code while it is made */
static unsigned keepSS;
static int ourStack[STACKSIZE + 1];
static unsigned keyBuffer[QUEUESIZE];
static HANDLE emulator;
static char *emuState;
static int pendingKey;
static int saveSize;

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

/* match: the loop keeps the two calls that are made with this apart from the others */
#define PUT(code)	do { putKey(code); } while (0)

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
			buttons &= ~1;
			bits = LEFT_UP;
			break;
		case WM_LBUTTONDOWN:
			buttons |= 1;
			bits = LEFT_DOWN;
			break;
		case WM_RBUTTONUP:
			buttons &= ~2;
			bits = RIGHT_UP;
			break;
		case WM_RBUTTONDOWN:
			buttons |= 2;
			bits = RIGHT_DOWN;
			break;
		case WM_LBUTTONDBLCLK:
			break;
		}
		windowsMouse(bits, buttons, mouse);
		asm	stc
		return;
	}
	if (what == WM_KEYUP)
		code |= 0x8000;
	scan = code >> 8;
	scanCode = scan;
	scan &= ~RELEASED;
	i = position(shiftKeys, scan);
	if (i >= 0) {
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
		pendingKey = 0;
		shifts |= bits;
		goto done;
	}
	if (scanCode & RELEASED)
		goto done;
	code &= 0xFF;
	if (code >= VK_F1 && code <= VK_F12) {
		scanCode = code - VK_F1;
		if (shifts & CTRL)
			scanCode += 0x15E;
		else if (shifts & ALT)
			scanCode += 0x168;
		else if (shifts & SHIFT)
			scanCode += 0x154;
		else
			scanCode += 0x13B;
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
		putKey(shifts & CTRL ? 0x173 : shifts & SHIFT ? 0x4B34 : 0x14B);
		goto done;
	case VK_RIGHT:
		putKey(shifts & CTRL ? 0x174 : shifts & SHIFT ? 0x4D36 : 0x14D);
		goto done;
	case VK_UP:
		putKey(shifts & SHIFT ? 0x4838 : 0x148);
		goto done;
	case VK_DOWN:
		putKey(shifts & SHIFT ? 0x5032 : 0x150);
		goto done;
	case VK_PRIOR:
		putKey(shifts & CTRL ? 0x184 : shifts & SHIFT ? 0x4939 : 0x149);
		goto done;
	case VK_NEXT:
		putKey(shifts & CTRL ? 0x176 : shifts & SHIFT ? 0x5133 : 0x151);
		goto done;
	case VK_HOME:
		putKey(shifts & CTRL ? 0x177 : shifts & SHIFT ? 0x4737 : 0x147);
		goto done;
	case VK_END:
		putKey(shifts & CTRL ? 0x175 : shifts & SHIFT ? 0x4F31 : 0x14F);
		putKey(0);		/* bug (read, not run): End gives a second key, 0 */
		goto done;
	case VK_INSERT:
		putKey(0x152);
		goto done;
	case VK_DELETE:
		putKey(0x153);
		goto done;
	case VK_RETURN:
		putKey(0x1C0D);
		goto done;
	case VK_BACK:
		putKey(0xE08);
		goto done;
	case VK_TAB:
		putKey(shifts & SHIFT ? 0x10F : 0xF09);
		goto done;
	}
	if (code == VK_SPACE && (shifts & ALT)) {
		putKey(0x2000);
		goto done;
	}
	if (code == KEY_MINUS && (shifts & (CTRL | ALT)) == ALT) {
		putKey(0x182);
		goto done;
	}
	if (code == KEY_EQUALS && (shifts & (CTRL | ALT)) == ALT) {
		putKey(ALT_EQUALS);
		goto done;
	}
	putKey(code | shiftFlags());
	(void)0;	/* match: keeps the other calls of putKey() apart from this one */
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

/* the counter of Windows' mouse pointer */
static int near pointerLevel(void)
{
	return ShowCursor(0) + 1;
}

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

/* at the start: keys go to hook(), and Windows's 8087 emulator is loaded */
void far enterWindows(void)
{
	if (!(GetWinFlags() & (WF_STANDARD | WF_ENHANCED)))
		fatal("Can't run TDW in real mode");
	SetErrorMode(1);
	firstPointer = ourPointer = pointerLevel();
	setPointerLevel(-1);
	SetEventHook(hook);
	emulator = LoadLibrary("win87em.dll");
}

void far comeFromProgram(void)
{
	SetErrorMode(1);
	if (programShown) {
		ourPointer = pointerLevel();
		setPointerLevel(programPointer);
	}
	shifts = *(char far *)MK_FP(lowSelector(0x40), BIOS_SHIFTS);
	SetEventHook(hook);
}

/* at the end */
void far leaveWindows(void)
{
	SetEventHook(0);
	setPointerLevel(firstPointer);
	SetErrorMode(0);
}

void far goToProgram(void)
{
	SetEventHook(0);
	if (programShown) {
		programPointer = pointerLevel();
		setPointerLevel(ourPointer);
	}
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

/* a key from the queue as the BIOS would give it */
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
	state[VK_SHIFT] = code & WITH_SHIFT ? 0x80 : 0;
	state[VK_CONTROL] = code & WITH_CTRL ? 0x80 : 0;
	state[VK_MENU] = code & WITH_ALT ? 0x80 : 0;
	switch (ToAscii(c, 0, state, ascii, 0)) {
	case 1:
		AnsiToOemBuff((char *)ascii, (char *)ascii, 1);
		translated = ascii[0] & 0xFF;
		if (translated == '=' && (code & (WITH_ALT | WITH_SHIFT | WITH_CTRL)) == (WITH_ALT | WITH_SHIFT))
			return translated = ALT_EQUALS;
		if (translated == ' ')
			translated = 0x3920;
		return translated;
	case 2:			/* an accent that no letter came after. bug (read, not run): the second one is in the high byte of ascii[0] */
		AnsiToOemBuff((char *)ascii, (char *)ascii, 2);
		putKey(ascii[1]);
		return translated = ascii[0] & 0xFF;
	}
	getKey();
	return 0;
}

/* like the BIOS's interrupt 16h: 0 waits for a key and takes it, 1 only looks, 2 gives the shift keys.
   match: the results are what the statements before the returns leave in ax. With "return code;" and so on
   the compiler joins the jumps to the function's end */
int far biosKey(int command)
{
	int code;

	switch (command) {
	case 0:
		while (head == tail)
			;
		code = getKey();
		code = translateKey(code);
		translated = 0;
		return;			/* code */
	case 1:
		if (head == tail)
			return 0;
		code = *head;
		if (code == 0)
			biosKey(0);
		translateKey(code);
		return;
	case 2:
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

void far movePointer(int x, int y)
{
	SetCursorPos(x, y);
}

void far setLockKeys(void)
{
	char state[256];

	GetKeyboardState(state);
	state[VK_CAPITAL] = shifts & CAPS_ON ? 1 : 0;
	state[VK_NUMLOCK] = shifts & NUM_ON ? 1 : 0;
	state[VK_SCROLL] = shifts & SCROLL_ON ? 1 : 0;
	SetKeyboardState(state);
}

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
	used = (*(int *)(emuState + EMULATOR_TOP) - FIRST_ADDRESS) / 12;
	asm	noemul
	asm	fstcw	word ptr savedFpu
	asm	fstsw	word ptr savedFpu.status
	savedFpu.tags = 0;
	for (i = 0; i < REGISTERS; i++) {
		from = emuState + (used - i - 1) * 12 + EMULATOR_REGS;
		place = i + savedFpu.status.bits.top & 7;
		savedFpu.registers[i] = *(number80 *)from;
		savedFpu.registers[i].words[4] += 0x3FFF;
		savedFpu.tags |= (i < used ? 0 : 3) << place * 2;
	}
	(*restoreFpu)(emuState, saveSize);
}

/* The emulator does not take the registers back.
   bug (read, not run): what the user changes in them has no effect */
void far storeEmulator(void)
{
}

void far startConversation(void)
{
	int app;
	int topic;

	requests = (struct request far *)GlobalLock(GlobalAlloc(GMEM_NOT_BANKED | GMEM_ZEROINIT, sizeof(struct request)));
	requests->task = programTask();
	SendMessage(-1, WM_DDE_INITIATE, HIWORD(requests), MAKELONG(app = GlobalAddAtom("Turbo Pascal"), topic = GlobalAddAtom("[TDW]")));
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

void far endConversation(void)
{
	if (takeRequests()) {
		requests->command = RQ_ENDED;
		requests->with.none = 0;
		PostMessage(requests->window, WM_DDE_TERMINATE, requests->task, 0L);
	}
}
