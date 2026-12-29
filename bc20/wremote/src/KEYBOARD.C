/* opts: -ms -2 -O -d -Fc -B */
/* KEYBOARD.C: a keyboard like the BIOS's, from what Windows tells of all keys and mouse buttons while WREMOTE
   has no window of its own; and what else has to be done in assembler */
#include <windows.h>
#include <string.h>
#include <alloc.h>
#include <dos.h>
#include "WREMOTE.H"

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
/* Windows's codes of keys that WINDOWS.H lacks */
#define SCROLL_LOCK	0x91
#define KEY_EQUALS	0xBB
#define KEY_MINUS	0xBD

#define ALT_EQUALS	0x183	/* the BIOS's code */

/* what happened to the mouse */
#define MOVED		1
#define LEFT_DOWN	2
#define LEFT_UP		4
#define RIGHT_DOWN	8
#define RIGHT_UP	0x10

static unsigned keyBuffer[];
static unsigned *tail = keyBuffer;
static unsigned *head = keyBuffer;
static int translated = 0;	/* a key that keyboard(1) has seen but nobody has taken */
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
static FARPROC saveFpu = NULL;
static FARPROC restoreFpu = NULL;

/* match: the compiler puts these in the order of a sum over their names */
static char descriptorTable[6];
static unsigned key;
static unsigned keepSS;
static int ourStack[STACKSIZE + 1];
static unsigned keyBuffer[QUEUESIZE];
static HANDLE emulator;
static char *emuState;
static int pendingKey;
static int saveSize;

/* 0: 8086, 1: 186, 2: 286, 3: 386, 4: 486. It is the same as TDREMOTE's */
int detectCpu(void)
{
	asm	nosmart			/* match: the long form of AND with a small number */
	asm	push	sp			/* the 286 and later push it as it was before */
	asm	pop	ax
	asm	cmp	ax, sp
	asm	je	protected
	asm	jmp	short old
protected:
	asm	.386p
	asm	sgdt	fword ptr descriptorTable
	asm	cmp	byte ptr descriptorTable[5], 0FFh
	asm	jne	is386
	asm	mov	ax, 2
	asm	jmp	short known
is386:
	asm	mov	ax, 3
known:
	asm	cmp	ax, 3
	asm	jne	done
	asm	mov	edx, esp
	asm	and	esp, 0FFFFFFFCh		/* so that the flag to be set does no harm */
	asm	pushfd
	asm	pop	eax
	asm	mov	ecx, eax
	asm	xor	eax, 40000h		/* the 486's alignment check flag */
	asm	push	eax
	asm	popfd
	asm	pushfd
	asm	pop	eax
	asm	xor	eax, ecx
	asm	shr	eax, 18
	asm	and	eax, 1
	asm	mov	ax, 3
	asm	je	same
	asm	inc	ax
same:
	asm	push	ecx
	asm	popfd
	asm	mov	esp, edx
	asm	jmp	short done
	asm	.286
old:
	asm	mov	ax, 1
	asm	mov	cl, 32			/* the 186 shifts by 32 & 31 */
	asm	shl	ax, cl
done:
	;
}

/* puts a key in the queue; when it is full the last one is lost. code is as the BIOS has it, the scan code and
   the character; 100h and the scan code for a key without a character; or a key that is UNTRANSLATED */
void putKey(int code)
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
int position(char *s, char c)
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
int shiftFlags(void)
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
void event(void)
{
	unsigned char scan;
	int i;
	char bits;
	POINT mouse;
	unsigned message;
	unsigned code;

	message = _AX;
	code = _CX;
	if (message != WM_KEYUP && message != WM_KEYDOWN) {
		bits = 0;
		GetCursorPos(&mouse);
		switch (message) {
		case WM_MOUSEMOVE:
			bits = MOVED;
			break;
		case WM_LBUTTONUP:
			buttons = buttons & ~1;
			bits = LEFT_UP;
			break;
		case WM_LBUTTONDOWN:
			buttons = buttons | 1;
			bits = LEFT_DOWN;
			break;
		case WM_RBUTTONUP:
			buttons = buttons & ~2;
			bits = RIGHT_UP;
			break;
		case WM_RBUTTONDOWN:
			buttons = buttons | 2;
			bits = RIGHT_DOWN;
			break;
		case WM_LBUTTONDBLCLK:
			break;
		}
		asm	stc
		return;
	}
	if (message == WM_KEYUP)
		code |= 0x8000;
	scan = code >> 8;
	key = scan;
	scan = scan & ~RELEASED;
	i = position(shiftKeys, scan);
	if (i >= 0) {
		bits = shiftBits[i];
		if (key & RELEASED) {
			if (bits >= LOCKS) {
				locksDown = locksDown & ~bits;
				goto done;
			}
			shifts = shifts & ~bits;
			if (bits == ALT && pendingKey) {
				key = 0;
				putKey(pendingKey);
			}
			goto done;
		}
		if (scan == SCROLL_KEY && (shifts & CTRL)) {
			breakCount++;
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
	if (key & RELEASED)
		goto done;
	code &= 0xFF;
	if (code >= VK_F1 && code <= VK_F12) {
		key = code - VK_F1;
		if (shifts & CTRL)
			key += 0x15E;
		else if (shifts & ALT)
			key += 0x168;
		else if (shifts & SHIFT)
			key += 0x154;
		else
			key += 0x13B;
		putKey(key);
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
		putKey(0);		/* bug: End gives a second key, 0 */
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

void FAR PASCAL SetEventHook(void (far *hook)(void));	/* USER.321, not in the manuals */

/* at the start: keys go to hook(), and Windows's 8087 emulator is loaded */
void hookKeyboard(void)
{
	SetEventHook(hook);
	emulator = LoadLibrary("win87em.dll");
}

/* keys go to hook() again */
void keyboardOn(void)
{
	SetEventHook(hook);
}

/* at the end */
void unhookKeyboard(void)
{
	SetEventHook(NULL);
}

/* no keys while the program runs; it is the same as unhookKeyboard() */
void keyboardOff(void)
{
	SetEventHook(NULL);
}

/* takes a key from the queue, which must have one */
int getKey(void)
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
int translateKey(int code)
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
		AnsiToOemBuff(ascii, ascii, 1);
		translated = ascii[0] & 0xFF;
		if (translated == '=' && (code & (WITH_ALT | WITH_SHIFT | WITH_CTRL)) == (WITH_ALT | WITH_SHIFT))
			return translated = ALT_EQUALS;
		if (translated == ' ')
			translated = 0x3920;
		return translated;
	case 2:			/* an accent that no letter came after. bug: the second one is in the high byte of ascii[0] */
		AnsiToOemBuff(ascii, ascii, 2);
		putKey(ascii[1]);
		return translated = ascii[0] & 0xFF;
	}
	getKey();
	return 0;
}

/* like the BIOS's interrupt 16h: 0 waits for a key and takes it, 1 only looks, 2 gives the shift keys.
   match: the results are what the statements before the returns leave in ax. With "return code;" and so on
   the compiler joins the jumps to the function's end */
int keyboard(int command)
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
			keyboard(0);
		translateKey(code);
		return;
	case 2:
		_AX = shifts;
		return;
	}
	(void)0;	/* match: there is a jump to the function's end before it */
}

/* The rest is not used */

/* the library's setjmp() for a function that is called far, which this one is not */
int saveContext(int *buffer)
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

/* gives Windows our state of the lock keys */
void setLocks(void)
{
	char state[256];

	GetKeyboardState(state);
	state[VK_CAPITAL] = shifts & CAPS_ON ? 1 : 0;
	state[VK_NUMLOCK] = shifts & NUM_ON ? 1 : 0;
	state[SCROLL_LOCK] = shifts & SCROLL_ON ? 1 : 0;
	SetKeyboardState(state);
}

/* what Windows's emulator WIN87EM.DLL tells of itself */
struct emulatorInfo {
	int version;
	int stateSize;
	int other[4];
};

#define EMULATOR_REGS	0x119	/* in its state: its stack of registers, 12 bytes each */
#define EMULATOR_TOP	0x6E	/* the address after the last one in use, */
#define FIRST_ADDRESS	0xAFu	/* and the address of the first */

typedef int (near pascal *emulatorProc)(void far *state, int size);

/* Fills fpuRegs from the emulator's state, with its registers changed to the 8087's form.
   bug: the emulator's three functions are far, and are called as near ones */
void fetchFpu(void)
{
	char *from;
	int place;
	struct emulatorInfo info;
	int used;
	int i;

	if (saveFpu == NULL) {
		saveFpu = GetProcAddress(emulator, "__WIN87EMSAVE");
		restoreFpu = GetProcAddress(emulator, "__WIN87EMRESTORE");
		(*(emulatorProc)GetProcAddress(emulator, "__WIN87EMINFO"))(&info, sizeof info);
		saveSize = info.stateSize;
		emuState = malloc(saveSize);
	}
	(*(emulatorProc)saveFpu)(emuState, saveSize);
	used = (*(int *)(emuState + EMULATOR_TOP) - FIRST_ADDRESS) / 12;
	asm	noemul
	asm	fstcw	word ptr fpuRegs.control
	asm	fstsw	word ptr fpuRegs.status
	fpuRegs.tag = 0;
	for (i = 0; i < 8; i++) {
		from = emuState + (used - i - 1) * 12 + EMULATOR_REGS;
		place = i + fpuRegs.status.top & 7;
		fpuRegs.regs[i] = *(struct fpuReg *)from;
		fpuRegs.regs[i].exponent += 0x3FFF;
		fpuRegs.tag |= (i < used ? 0 : 3) << place * 2;
	}
	(*(emulatorProc)restoreFpu)(emuState, saveSize);
}

/* not used */
void nothing3(void)
{
}
