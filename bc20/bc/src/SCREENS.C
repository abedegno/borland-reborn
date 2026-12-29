/* target: ovr146_0000 */
/* part: 0000-02A3 */
/* opts: -mm -p -Y -O -Z -d -y */
/* The saved windows: for each of the lists one block, in which the records of the windows stand one after another.
   Begin of ovr146 */
#include <dos.h>
#include "RTL.H"
#include "HANDLES.H"
#include "IDEWIN.H"
#include "SAVEDWIN.H"

static struct saved far *newRecord(int size)
{
    int at = 0;

    if (!savedHandle[savedList]) {
        unlockHandle(savedHandle[savedList] = allocHandle(size));
        savedSize[savedList] = size;
    } else {
        at = savedSize[savedList];
        savedSize[savedList] += size;
        resizeHandle(savedHandle[savedList], savedSize[savedList]);
    }
    return (struct saved far *)(handleAddress(savedHandle[savedList]) + at);
}

void dropRecord(struct saved far *p)
{
    int size;

    if (!p) return;
    p = (struct saved far *)farAddress(p);
    size = p->size;
    RTL_MEMMOVE(p, (char far *)p + size, savedSize[savedList] - ((unsigned)p + size));
    savedSize[savedList] -= size;
    resizeHandle(savedHandle[savedList], savedSize[savedList]);
}

struct saved far *nthRecord(int n, int kind, int state)
{
    int at = 0;
    struct saved far *p;

    for (;;) {
        if (savedSize[savedList] <= at) return 0;
        p = (struct saved far *)(handleAddress(savedHandle[savedList]) + at);
        if (p->kind == kind && p->state == state) n--;
        if (n == 0) return MK_FP(savedHandle[savedList], at);
        at += p->size;
    }
}

struct saved far *visibleRecord(int n, int kind)
{
    return nthRecord(n, kind, 0);
}

int shownCount(int kind)
{
    int at, n;
    struct saved far *p;

    if (!savedHandle[savedList]) return 0;
    n = at = 0;
    while (savedSize[savedList] > at) {
        /* match: MK_FP(FP_SEG(handleAddress(...)), at) puts at into the pointer without AX */
        handleAddress(savedHandle[savedList]);
        _AX = at;
        p = MK_FP(_DX, _AX);
        if (p->kind == kind && p->state == 0) n++;
        at += p->size;
    }
    return n;
}

static struct saved far *addRecord(struct window near *w, int kind, int size, int reuse)
{
    struct saved far *p;
    char state = 0;

    if (reuse || (p = visibleRecord(1, kind)) == 0) p = newRecord(size);
    else p = (struct saved far *)farAddress(p);
    p->colour = windowColour;
    p->zoomed = OF(w, zoomed);
    RTL_MEMMOVE(&p->place, (void _seg *)windowSeg + &w->place, 4);
    RTL_MEMMOVE(&p->unzoomed, (void _seg *)windowSeg + &w->unzoomed, 4);
    p->size = size;
    p->kind = kind;
    p->state = state;
    return p;
}

static struct saved far *saveWindow(struct window near *w, int kind, int size)
{
    return addRecord(w, kind, size, 0);
}
