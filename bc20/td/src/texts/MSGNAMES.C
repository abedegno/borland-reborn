/* target: ovr188 */
/* tprof: ovr134 */
/* tdw: seg036_17E4 */
/* tdw data: seg047 */
/* tdw opts: -mh -2 -O -d -Z -v -Fc -zTHINTDATA */
/* opts: -mh -O -d -Y -Z -zRMSGNAMES_TEXT -zAOVRCODE -zTOVRCODE */
/* tprof bc30: ovr141 */
/* tdw bc30: seg046_1C84 */
/* tdw bc30 data: seg122 */
/* tprofw bc30: seg037_0000 */
/* tprofw bc30 data: seg085 */
/* td bc30: ovr198 */
/* MSGNAMES.C: the names of Windows's messages, their numbers, and the classes in which the user can choose them. The file is
   compiled for the huge model, where a file has a data segment of its own, and the switches -zR and -zT give this segment the
   name and class of the code segment. So the table and the texts lie in the overlay and are only in memory with it.
   Turbo Debugger for Windows has no overlays: there the data segment stays one of its own (segment 47 of the program).
   -zT gives it a class that the start-up module does not name, which puts it behind DGROUP; the class's name is ours */
#include <dos.h>
#include "MSGWIN.H"

#ifdef TDW
#define IN_SEGMENT	near		/* an offset in the segment of the table */
#else
#define IN_SEGMENT	_cs
#endif

typedef struct {
	char IN_SEGMENT *name;
	int message;
	char class;			/* MC_ */
} namedMessage;
#define TEXT(s)		((char IN_SEGMENT *)s)

/* Some messages have two names, for Windows also names the first and the last of a group. messageName() finds the one that
   comes first here */
static namedMessage names[] = {
	{ TEXT("WM_NULL"),		0x0000, MC_SYSTEM },
	{ TEXT("WM_CREATE"),		0x0001, MC_WINDOW },
	{ TEXT("WM_DESTROY"),		0x0002, MC_WINDOW },
	{ TEXT("WM_MOVE"),		0x0003, MC_WINDOW },
	{ TEXT("WM_SIZE"),		0x0005, MC_WINDOW },
	{ TEXT("WM_ACTIVATE"),		0x0006, MC_WINDOW },
	{ TEXT("WM_SETFOCUS"),		0x0007, MC_WINDOW },
	{ TEXT("WM_KILLFOCUS"),		0x0008, MC_WINDOW },
	{ TEXT("WM_ENABLE"),		0x000A, MC_WINDOW },
	{ TEXT("WM_SETREDRAW"),		0x000B, MC_WINDOW },
	{ TEXT("WM_SETTEXT"),		0x000C, MC_WINDOW },
	{ TEXT("WM_GETTEXT"),		0x000D, MC_WINDOW },
	{ TEXT("WM_GETTEXTLENGTH"),	0x000E, MC_WINDOW },
	{ TEXT("WM_PAINT"),		0x000F, MC_WINDOW },
	{ TEXT("WM_CLOSE"),		0x0010, MC_WINDOW },
	{ TEXT("WM_QUERYENDSESSION"),	0x0011, MC_WINDOW },
	{ TEXT("WM_QUIT"),		0x0012, MC_WINDOW },
	{ TEXT("WM_QUERYOPEN"),		0x0013, MC_WINDOW },
	{ TEXT("WM_ERASEBKGND"),		0x0014, MC_WINDOW },
	{ TEXT("WM_SYSCOLORCHANGE"),	0x0015, MC_SYSTEM },
	{ TEXT("WM_ENDSESSION"),		0x0016, MC_WINDOW },
	{ TEXT("WM_SHOWWINDOW"),		0x0018, MC_WINDOW },
	{ TEXT("WM_CTLCOLOR"),		0x0019, MC_WINDOW },
	{ TEXT("WM_WININICHANGE"),	0x001A, MC_SYSTEM },
	{ TEXT("WM_DEVMODECHANGE"),	0x001B, MC_SYSTEM },
	{ TEXT("WM_ACTIVATEAPP"),	0x001C, MC_WINDOW },
	{ TEXT("WM_FONTCHANGE"),		0x001D, MC_SYSTEM },
	{ TEXT("WM_TIMECHANGE"),		0x001E, MC_SYSTEM },
	{ TEXT("WM_CANCELMODE"),		0x001F, MC_WINDOW },
	{ TEXT("WM_SETCURSOR"),		0x0020, MC_MOUSE },
	{ TEXT("WM_MOUSEACTIVATE"),	0x0021, MC_MOUSE },
	{ TEXT("WM_CHILDACTIVATE"),	0x0022, MC_WINDOW },
	{ TEXT("WM_QUEUESYNC"),		0x0023, MC_SYSTEM },
	{ TEXT("WM_GETMINMAXINFO"),	0x0024, MC_WINDOW },
	{ TEXT("WM_PAINTICON"),		0x0026, MC_WINDOW },
	{ TEXT("WM_ICONERASEBKGND"),	0x0027, MC_WINDOW },
	{ TEXT("WM_NEXTDLGCTL"),		0x0028, MC_OTHER },
	{ TEXT("WM_SPOOLERSTATUS"),	0x002A, MC_SYSTEM },
	{ TEXT("WM_DRAWITEM"),		0x002B, MC_OTHER },
	{ TEXT("WM_MEASUREITEM"),	0x002C, MC_OTHER },
	{ TEXT("WM_DELETEITEM"),		0x002D, MC_OTHER },
	{ TEXT("WM_VKEYTOITEM"),		0x002E, MC_INPUT },
	{ TEXT("WM_CHARTOITEM"),		0x002F, MC_INPUT },
	{ TEXT("WM_SETFONT"),		0x0030, MC_WINDOW },
	{ TEXT("WM_GETFONT"),		0x0031, MC_OTHER },
	{ TEXT("WM_QUERYDRAGICON"),	0x0037, MC_WINDOW },
	{ TEXT("WM_COMPAREITEM"),	0x0039, MC_OTHER },
	{ TEXT("WM_COMPACTING"),		0x0041, MC_SYSTEM },
	{ TEXT("WM_NCCREATE"),		0x0081, MC_NON_CLIENT },
	{ TEXT("WM_NCDESTROY"),		0x0082, MC_NON_CLIENT },
	{ TEXT("WM_NCCALCSIZE"),		0x0083, MC_NON_CLIENT },
	{ TEXT("WM_NCHITTEST"),		0x0084, MC_NON_CLIENT },
	{ TEXT("WM_NCPAINT"),		0x0085, MC_NON_CLIENT },
	{ TEXT("WM_NCACTIVATE"),		0x0086, MC_NON_CLIENT },
	{ TEXT("WM_GETDLGCODE"),		0x0087, MC_WINDOW },
	{ TEXT("WM_NCMOUSEMOVE"),	0x00A0, MC_NON_CLIENT },
	{ TEXT("WM_NCLBUTTONDOWN"),	0x00A1, MC_NON_CLIENT },
	{ TEXT("WM_NCLBUTTONUP"),	0x00A2, MC_NON_CLIENT },
	{ TEXT("WM_NCLBUTTONDBLCLK"),	0x00A3, MC_NON_CLIENT },
	{ TEXT("WM_NCRBUTTONDOWN"),	0x00A4, MC_NON_CLIENT },
	{ TEXT("WM_NCRBUTTONUP"),	0x00A5, MC_NON_CLIENT },
	{ TEXT("WM_NCRBUTTONDBLCLK"),	0x00A6, MC_NON_CLIENT },
	{ TEXT("WM_NCMBUTTONDOWN"),	0x00A7, MC_NON_CLIENT },
	{ TEXT("WM_NCMBUTTONUP"),	0x00A8, MC_NON_CLIENT },
	{ TEXT("WM_NCMBUTTONDBLCLK"),	0x00A9, MC_NON_CLIENT },
	{ TEXT("WM_KEYDOWN"),		0x0100, MC_INPUT },
	{ TEXT("WM_KEYFIRST"),		0x0100, MC_INPUT },
	{ TEXT("WM_KEYUP"),		0x0101, MC_INPUT },
	{ TEXT("WM_CHAR"),		0x0102, MC_INPUT },
	{ TEXT("WM_DEADCHAR"),		0x0103, MC_INPUT },
	{ TEXT("WM_SYSKEYDOWN"),		0x0104, MC_INPUT },
	{ TEXT("WM_SYSKEYUP"),		0x0105, MC_INPUT },
	{ TEXT("WM_SYSCHAR"),		0x0106, MC_INPUT },
	{ TEXT("WM_SYSDEADCHAR"),	0x0107, MC_INPUT },
	{ TEXT("WM_KEYLAST"),		0x0108, MC_INPUT },
	{ TEXT("WM_INITDIALOG"),		0x0110, MC_START },
	{ TEXT("WM_COMMAND"),		0x0111, MC_INPUT },
	{ TEXT("WM_SYSCOMMAND"),		0x0112, MC_SYSTEM },
	{ TEXT("WM_TIMER"),		0x0113, MC_INPUT },
	{ TEXT("WM_HSCROLL"),		0x0114, MC_MOUSE },
	{ TEXT("WM_VSCROLL"),		0x0115, MC_MOUSE },
	{ TEXT("WM_INITMENU"),		0x0116, MC_START },
	{ TEXT("WM_INITMENUPOPUP"),	0x0117, MC_START },
	{ TEXT("WM_MENUSELECT"),		0x011F, MC_INPUT },
	{ TEXT("WM_MENUCHAR"),		0x0120, MC_INPUT },
	{ TEXT("WM_ENTERIDLE"),		0x0121, MC_SYSTEM },
	{ TEXT("WM_MOUSEMOVE"),		0x0200, MC_MOUSE },
	{ TEXT("WM_MOUSEFIRST"),		0x0200, MC_MOUSE },
	{ TEXT("WM_LBUTTONDOWN"),	0x0201, MC_MOUSE },
	{ TEXT("WM_LBUTTONUP"),		0x0202, MC_MOUSE },
	{ TEXT("WM_LBUTTONDBLCLK"),	0x0203, MC_MOUSE },
	{ TEXT("WM_RBUTTONDOWN"),	0x0204, MC_MOUSE },
	{ TEXT("WM_RBUTTONUP"),		0x0205, MC_MOUSE },
	{ TEXT("WM_RBUTTONDBLCLK"),	0x0206, MC_MOUSE },
	{ TEXT("WM_MBUTTONDOWN"),	0x0207, MC_MOUSE },
	{ TEXT("WM_MBUTTONUP"),		0x0208, MC_MOUSE },
	{ TEXT("WM_MBUTTONDBLCLK"),	0x0209, MC_MOUSE },
	{ TEXT("WM_MOUSELAST"),		0x0209, MC_MOUSE },
	{ TEXT("WM_PARENTNOTIFY"),	0x0210, MC_INPUT },
	{ TEXT("WM_MDICREATE"),		0x0220, MC_OTHER },
	{ TEXT("WM_MDIDESTROY"),		0x0221, MC_OTHER },
	{ TEXT("WM_MDIACTIVATE"),	0x0222, MC_OTHER },
	{ TEXT("WM_MDIRESTORE"),		0x0223, MC_OTHER },
	{ TEXT("WM_MDINEXT"),		0x0224, MC_OTHER },
	{ TEXT("WM_MDIMAXIMIZE"),	0x0225, MC_OTHER },
	{ TEXT("WM_MDITILE"),		0x0226, MC_OTHER },
	{ TEXT("WM_MDICASCADE"),		0x0227, MC_OTHER },
	{ TEXT("WM_MDIICONARRANGE"),	0x0228, MC_OTHER },
	{ TEXT("WM_MDIGETACTIVE"),	0x0229, MC_OTHER },
	{ TEXT("WM_MDISETMENU"),		0x0230, MC_OTHER },
	{ TEXT("WM_CUT"),		0x0300, MC_CLIPBOARD },
	{ TEXT("WM_COPY"),		0x0301, MC_CLIPBOARD },
	{ TEXT("WM_PASTE"),		0x0302, MC_CLIPBOARD },
	{ TEXT("WM_CLEAR"),		0x0303, MC_CLIPBOARD },
	{ TEXT("WM_UNDO"),		0x0304, MC_CLIPBOARD },
	{ TEXT("WM_RENDERFORMAT"),	0x0305, MC_CLIPBOARD },
	{ TEXT("WM_RENDERALLFORMATS"),	0x0306, MC_CLIPBOARD },
	{ TEXT("WM_DESTROYCLIPBOARD"),	0x0307, MC_CLIPBOARD },
	{ TEXT("WM_DRAWCLIPBOARD"),	0x0308, MC_CLIPBOARD },
	{ TEXT("WM_PAINTCLIPBOARD"),	0x0309, MC_CLIPBOARD },
	{ TEXT("WM_VSCROLLCLIPBOARD"),	0x030A, MC_CLIPBOARD },
	{ TEXT("WM_SIZECLIPBOARD"),	0x030B, MC_CLIPBOARD },
	{ TEXT("WM_ASKCBFORMATNAME"),	0x030C, MC_CLIPBOARD },
	{ TEXT("WM_CHANGECBCHAIN"),	0x030D, MC_CLIPBOARD },
	{ TEXT("WM_HSCROLLCLIPBOARD"),	0x030E, MC_CLIPBOARD },
	{ TEXT("WM_QUERYNEWPALETTE"),	0x030F, MC_WINDOW },
	{ TEXT("WM_PALETTEISCHANGING"),	0x0310, MC_SYSTEM },
	{ TEXT("WM_PALETTECHANGED"),	0x0311, MC_SYSTEM },
	{ TEXT("WM_DDE_INITIATE"),	0x03E0, MC_DDE },
	{ TEXT("WM_DDE_TERMINATE"),	0x03E1, MC_DDE },
	{ TEXT("WM_DDE_ADVISE"),		0x03E2, MC_DDE },
	{ TEXT("WM_DDE_UNADVISE"),	0x03E3, MC_DDE },
	{ TEXT("WM_DDE_ACK"),		0x03E4, MC_DDE },
	{ TEXT("WM_DDE_DATA"),		0x03E5, MC_DDE },
	{ TEXT("WM_DDE_REQUEST"),	0x03E6, MC_DDE },
	{ TEXT("WM_DDE_POKE"),		0x03E7, MC_DDE },
	{ TEXT("WM_DDE_EXECUTE"),	0x03E8, MC_DDE },
	{ TEXT("WM_DDE_LAST"),		0x03E8, MC_DDE }
};
#define NAMES		(sizeof names / sizeof names[0])
#ifdef TDW
/* the segment is taken from this pointer, which lies in it, and not from DS, which is the same here */
static namedMessage far *tableAddress = names;
#define IN_THIS_SEGMENT(at)	MK_FP(FP_SEG(tableAddress), at)
#define FIRST_NAME	((namedMessage far *)IN_THIS_SEGMENT(names))
#define NAME_OF(m)	((char far *)IN_THIS_SEGMENT((m)->name))
#else
/* match: the far pointer gets CS as its segment, not DS, which is the same here */
#define FIRST_NAME	((namedMessage _cs *)(unsigned)names)
#define NAME_OF(m)	((m)->name)
#endif

/* is it a message of that class? MC_OTHER also has all that are not in the table */
int far isOfClass(int message, char class)
{
	namedMessage *m;
	int n;

	m = FIRST_NAME;
	for (n = 0; n < NAMES; n++, m++)
		if (m->message == message)
			return m->class == class;
	return class == MC_OTHER;
}

/* the number of a message, or -1 when there is no such name */
int far findNumberNamed(char *name)
{
	namedMessage *m;
	int n;

	m = FIRST_NAME;
	for (n = 0; n < NAMES; n++, m++)
		if (farStrcmp(NAME_OF(m), name) == 0)
			return m->message;
	return -1;
}

/* the name of a message, or an empty text */
void far messageName(char *to, int message)
{
	namedMessage *m;
	char *name;
	int n;
	int length;

	m = FIRST_NAME;
	length = 0;
	for (n = 0; n < NAMES; n++, m++)
		if (m->message == message) {
			name = NAME_OF(m);
			farMemmove(to, name, length = farStrlen(name));
			break;
		}
	to[length] = 0;
}

#if defined(PROFILER) && defined(BC30)
/* the number of the message at the place N of the table, from 0 on; -1 behind the end. The same number can come more than once */
int far messageInTable(int n)
{
	namedMessage *m;

	m = FIRST_NAME;
	if (n < NAMES)
		return m[n].message;
	return -1;
}
#endif
