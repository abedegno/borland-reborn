/* opts: -B -Tm -O -Z -zC_BGI_TEXT -zDGRAPH -zBDATA -zG */
/* cc101: TC201 */
/* opts101: -B -O -Z -zC_TEXT -zDGRAPH -zBDATA -zG */
/* cc30: BC20 */
/* opts30: -ms -B -Tm2 -O -Z -zC_BGI_TEXT -zDGRAPH -zBDATA -zG */
/* library: GRAPHICS */
/* models: s */
/* GRAPHC.C: the graphics functions in C: it loads the drivers and the fonts, checks arguments, and
   remembers the settings. The driver itself is called by GRAPH's functions, most of which are
   named _gr_... The functions for the user are huge, so that they set DS: the library is the same
   for all memory models. Nothing here is without a first value, which would put it into the
   segment GRAPH, outside DGROUP. The declarations are here because GRAPHICS.H has the functions as
   far and with near strings. */

/* 1.01 leaves these parameters in memory */
#ifdef TC101
#define REGISTER
#else
#define REGISTER register
#endif

/* match: DOS.H's macros of these names give other code */
#define MK_FP(segment, offset)  ((void far *)((unsigned long)(segment) << 16 | (unsigned)(offset)))
#define FP_SEG(p)               ((unsigned)((unsigned long)(p) >> 16))
#define FP_OFF(p)               ((unsigned)(p))

/* graphresult's error codes */
#define grNoInitGraph       -1
#define grNotDetected       -2
#define grFileNotFound      -3
#define grInvalidDriver     -4
#define grNoLoadMem         -5
#define grFontNotFound      -8
#define grNoFontMem         -9
#define grInvalidMode       -10
#define grError             -11
#define grIOerror           -12
#define grInvalidFont       -13
#define grInvalidFontNum    -14
#define grInvalidVersion    -18

#define DRIVERS             10
#define FONTS               20
#define USER_FILL           12
#define DRIVER_ID           0x6B70  /* "pk": how a driver's file starts, */
#define FONT_ID             0x4B50  /* and a font's: "PK" */

/* values of state */
#define NO_GRAPHICS         0
#define NOT_USER            2       /* match: nothing sets it */
#define GRAPHICS            3

#define ASPECT_UNIT         10000   /* yAspect: a pixel's height, when its width is xAspect */

struct palettetype { unsigned char size; signed char colors[16]; };
struct linesettingstype { int linestyle; unsigned upattern; int thickness; };
struct textsettingstype { int font, direction, charsize, horiz, vert; };
struct fillsettingstype { int pattern, color; };
struct viewporttype { int left, top, right, bottom, clip; };

/* the driver's description of itself */
struct status {
    unsigned char error;
    unsigned char device;
    unsigned maxX, maxY;            /* the last column and row */
    unsigned effectiveMaxX, effectiveMaxY;
    unsigned inchX, inchY;
    unsigned aspect;
    unsigned char charWidth, charHeight;
    unsigned char foreground;
};

/* what a driver gets to work with; GRAPH.ASM and BGIOVR have the same */
struct deviceInfo {
    char unused0;
    char ready;                     /* set to 0 */
    char unused2[10];
    void far *buffer;               /* work memory */
    unsigned bufferSize;
    char unused12[4];
    char userDriver;                /* not 0: the driver has its own status table */
    char unused17[3];
    int far *result;                /* where the driver manager puts its errors */
    char unused1E[8];
    void far *buffer2;              /* the same memory again */
    unsigned bufferSize2;
    char unused2C[25];
};

/* a driver or a font in a file, after its text */
struct driverHeader {
    unsigned headerSize;            /* where the code starts */
    unsigned unused;
    unsigned size;
    unsigned char version, revision;
    unsigned char minimum;          /* the library's version that it needs */
    char unused9[2];
    char name[8];
};
struct fontHeader {
    unsigned headerSize;
    char name[4];
    unsigned size;
    unsigned char version, revision;
    unsigned char minimum;
};

struct font {
    void far *memory;               /* if the library loaded it */
    void far *image;                /* 0: not in memory */
    unsigned size;                  /* of memory */
    char name[5];
};
struct driver {
    char name[9];
    char file[9];
    int (far *detect)(void);        /* a driver of the program's: tells the mode to use */
    void far *image;
};

void far _GraphNotInstalled(void);

static char fontFile[9] = "";
static char driverFile[13] = "";
static char path[81] = "";

static unsigned bufferSize = 4096;

static int fontCount = 10;
static struct font fonts[FONTS] = {
    { 0, 0, 0, "TRIP" }, { 0, 0, 0, "LITT" }, { 0, 0, 0, "SANS" }, { 0, 0, 0, "GOTH" },
    { 0, 0, 0, "SCRI" }, { 0, 0, 0, "SIMP" }, { 0, 0, 0, "TSCR" }, { 0, 0, 0, "LCOM" },
    { 0, 0, 0, "EURO" }, { 0, 0, 0, "BOLD" }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 },
    { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }
};

void (far *_DDO_ADD)(void) = _GraphNotInstalled;    /* the driver manager */
void far *_BGI_ADD = (void far *)_GraphNotInstalled;    /* the driver */

static struct status status = { 0 };
static struct deviceInfo info = { 0 };
static unsigned char loaded = 0;        /* GRAPHICS: initgraph has been called */
static struct status *statusTable = &status;
static struct deviceInfo *infoTable = &info;

static int driverNumber = 0;
static int graphMode = 0;
static void (far *savedDDO)(void) = 0;  /* _DDO_ADD while restorecrtmode is in effect */
static void far *driverMemory = 0;      /* if the library loaded the driver */
static unsigned driverSize = 0;
static void far *buffer = 0;
static int xAspect = 1, yAspect = 1;
static int maxMode = 0;

int _gr_ErrCode = 0;
void far *_FON_ADD = 0;                 /* the font in use */
unsigned _StatOfs = 0, _StatSeg = 0;    /* the driver's status table */
unsigned char _drawcolor = 0, _fillcolor = 0, _backcolor = 0;
unsigned char _linestyle = 0, _fillstyle = 0;

static int currentX = 0, currentY = 0;
static int state = NO_GRAPHICS;
int _OverScanColor = 0;
static unsigned loadedFont = 0;              /* the number of the font at _FON_ADD */
static struct viewporttype view = { 0, 0, 0, 0, 0 };
static struct linesettingstype lineSettings = { 0, 0, 0 };
static struct fillsettingstype fillSettings = { 0, 0 };
static char fillPattern[8] = { 0, 0, 0, 0, 0, 0, 0, 0 };
static struct palettetype palette = { 0, { 0 } };
static struct textsettingstype textSettings = { 0, 0, 0, 0, 0 };

static int driverCount = 6;
static struct driver drivers[DRIVERS] = {
    { "CGA", "CGA", 0, 0 }, { "EGAVGA", "EGAVGA", 0, 0 }, { "IBM8514", "IBM8514", 0, 0 },
    { "HERC", "HERC", 0, 0 }, { "ATT", "ATT", 0, 0 }, { "PC3270", "PC3270", 0, 0 },
    { "\0\0\0\0" }, { "\0\0\0\0" }, { "\0\0\0\0" }, { "\0\0\0\0" }
};

static char digits[7] = "xxxx";
static int handle = 0;
static char errorText[100] = "No Error";
static char solidPattern[8] = { -1, -1, -1, -1, -1, -1, -1, -1 };
static char modeName[40] = "Bad Mode";

extern void far *far _BGI_ovr;          /* the driver manager, a paragraph-aligned segment. Its code is
                                           at 32 */

/* functions the user may replace */
void far *far _graphgetmem(unsigned);
void far _graphfreemem(void far *, unsigned);

/* GRAPH.ASM's. match: the order of some of these is that of the library's external names */
void far setwritemode(int);
int far getmaxcolor(void);
int far getmaxmode(void);
int far getpalettesize(void);
struct palettetype far *far getdefaultpalette(void);
void far setcolor(int);
void far bar(int, int, int, int);
void far line(int, int, int, int);
void far ellipse(int, int, int, int, int, int);
void far sector(int, int, int, int, int, int);
void far outtextxy(int, int, char far *);
int far textwidth(char far *);
void far _installdevice(struct deviceInfo far *);
void far _reinstalldevice(struct deviceInfo far *);
void far _initdevice(struct deviceInfo far *);
void far _autodetect(int far *, int far *, int far *);
void far _gr_detectgraph(int far *, int far *);
void far _gr_setgraphmode(int);
void far _gr_restorecrtmode(void);
char far *far _gr_getmodename(int);
void far _gr_cleardevice(void);
void far _gr_setviewport(int, int, int, int, char);
void far _gr_lineto(int, int);
void far _gr_moveto(int, int);
void far _gr_settextstyle(int, int, int);
void far _gr_setfillstyle(int, int);
void far _gr_setfillpattern(char far *, int);
void far _gr_setlinestyle(int, unsigned, int);
void far _gr_setbkcolor(int);
void far _gr_setpalette(int, int);
void far _gr_setallpalette(void far *);
unsigned long far _gr_imagesize(int, int, int, int);
void far _gr_putimage(int, int, void far *, int);
void far _gr_settextjustify(int, int);
void far _gr_setusercharsize(int, int, int, int);
int far _gr_textheight(void);


void far _graphexit(int);

void huge setviewport(int, int, int, int, int);
void huge moveto(int, int);
void huge setbkcolor(int);
void huge setallpalette(struct palettetype far *);
void huge setfillpattern(char far *, int);
void huge setfillstyle(int, int);
void huge setlinestyle(int, unsigned, int);
void huge settextjustify(int, int);
void huge settextstyle(int, int, int);

/* the digits of n, as a string */
static char *near pascal numberText(unsigned n)
{
    register char *p = digits + 6;

    digits[6] = 0;
    do {
        *--p = n % 10 + '0';
        n /= 10;
    } while (n);
    return p;
}

/* copies a string, and returns to */
static char far *near pascal copyString(char far *to, char far *from)
{
    asm push ds
    asm lds si, from
    asm les di, to
copy:
    asm lodsb
    asm stosb
    asm and al, al
    asm jnz copy
    asm pop ds
    return to;
}

/* compares size characters: 0 when they are equal */
static int near pascal compare(char far *a, char far *b, int size)
{
    asm push ds
    asm cld
    asm lds si, a
    asm les di, b
    asm mov cx, size
    asm rep cmpsb
    asm mov al, [si-1]
    asm sub al, es:[di-1]
    asm cbw
    asm pop ds
}

/* makes a string upper case */
static void near pascal upperCase(char far *s)
{
    asm les si, s
next:
    asm mov al, es:[si]
    asm or al, al
    asm jz done
    asm cmp al, 'a'
    asm jb skip
    asm cmp al, 'z'
    asm jg skip
    asm and al, 5Fh
    asm mov es:[si], al
skip:
    asm inc si
    asm jmp next
done:   ;
}

/* the address of a string's 0 */
static char far *near pascal stringEnd(char far *s)
{
    asm les di, s
    asm mov cx, 0FFFFh
    asm xor al, al
    asm cld
    asm repne scasb
    asm dec di
    asm mov ax, di
    asm mov dx, es
}

/* puts first, which may be 0, and second into to, and returns the address of its end */
static char far *near pascal joinStrings(char far *to, char far *first, char far *second)
{
    asm push ds
    asm les di, to
    asm lds si, first
    asm mov ax, ds
    asm or ax, si
    asm jz start
copy1:
    asm lodsb
    asm stosb
    asm and al, al
    asm jnz copy1
    asm dec di
start:
    asm lds si, second
copy2:
    asm lodsb
    asm stosb
    asm and al, al
    asm jnz copy2
    asm dec di
    asm pop ds
    asm mov ax, di
    asm mov dx, es
}

/* writes a string that ends with $ on the screen */
static void near pascal print(char far *text)
{
    asm push ds
    asm lds dx, text
    asm mov ah, 9
    asm int 21h
    asm pop ds
}

static void near closeFile(void)
{
    asm mov bx, handle
    asm mov ah, 3Eh
    asm int 21h
}

/* opens a file, and sets *size to its length. Returns 0, or the error: error when it is empty or
   too large */
static int near pascal openFile(char far *name, unsigned far *size, int error)
{
    asm push ds
    asm lds dx, name
    asm mov ax, 3D00h
    asm int 21h
    asm pop ds
    asm jnc opened
    return grFileNotFound;
opened:
    asm mov handle, ax
    asm mov bx, ax
    asm xor cx, cx
    asm xor dx, dx
    asm mov ax, 4202h
    asm int 21h
    asm jc bad
    asm and ax, ax
    asm jz bad
    asm and dx, dx
    asm jnz bad
    asm cmp ax, 7FFFh
    asm jbe good
bad:
    closeFile();
    return error;
good:
    asm les di, size
    asm stosw
    return 0;
}

/* reads size bytes from the file's position; 1: error, and closes it */
static int near pascal readFile(int position, unsigned size, void far *to)
{
    asm mov bx, handle
    asm xor cx, cx
    asm mov dx, position
    asm mov ax, 4200h
    asm int 21h
    asm jc failed
    asm push ds
    asm mov bx, handle
    asm mov cx, size
    asm lds dx, to
    asm mov ah, 3Fh
    asm int 21h
    asm pop ds
    asm jc failed
    return 0;
failed:
    closeFile();
    _gr_ErrCode = grIOerror;
    return 1;
}

/* copies size bytes */
void near __move(void far *to, void far *from, unsigned size)
{
    asm push si                         /* match: the compiler saves them as well */
    asm push di
    asm push ds
    asm lds si, from
    asm les di, to
    asm mov cx, size
    asm cld
    asm rep movsb
    asm pop ds
    asm pop di
    asm pop si
}

char far *huge grapherrormsg(REGISTER int error)
{
    char far *text;
    char far *name = 0;

    switch (error) {
    case 0:
        text = "No error";
        break;
    case -1:
        text = "(BGI) graphics not installed";
        break;
    case -2:
        text = "Graphics hardware not detected";
        break;
    case -3:
        text = "Device driver file not found (";
        name = driverFile;
        break;
    case -4:
        text = "Invalid device driver file (";
        name = driverFile;
        break;
    case -5:
        text = "Not enough memory to load driver";
        break;
    case -6:
        text = "Out of memory in scan fill";
        break;
    case -7:
        text = "Out of memory in flood fill";
        break;
    case -8:
        text = "Font file not found (";
        name = fontFile;
        break;
    case -9:
        text = "Not enough memory to load font";
        break;
    case -10:
        text = "Invalid graphics mode for selected driver";
        break;
    case -11:
        text = "Graphics error";
        break;
    case -12:
        text = "Graphics I/O error";
        break;
    case -13:
        text = "Invalid font file (";
        name = fontFile;
        break;
    case -14:
        text = "Invalid font number";
        break;
    case -16:
        text = "Invalid Printer Initialize";
        break;
    case -17:
        text = "Printer Module Not Linked";
        break;
    case -18:
        text = "Invalid File Version Number";
        break;
    default:
        text = "Graphics error (";
        name = numberText(error);
        break;
    }
    if (name) {
        copyString(joinStrings(errorText, text, name), ")");
        return errorText;
    }
    return copyString(errorText, text);
}

int huge graphresult(void)
{
    int error;

    error = _gr_ErrCode;
    _gr_ErrCode = 0;
    return error;
}

/* what _DDO_ADD calls when there is no driver: ends the program */
void far _GraphNotInstalled(void)
{
    if (state) print("\r\nBGI Error: Not in graphics mode\r\n\r\n$");
    else print("\r\nBGI Error: Graphics not initialized (use 'initgraph')\r\n\r\n$");
    _graphexit(-1);
}

/* *memory = size bytes from the user's _graphgetmem; 1: there are none. In the small models that
   may have returned a near 0 with DS as its segment. */
static int near getMemory(void far *far *memory, unsigned size)
{
    _graphgetmem(size);
    asm mov cx, ax
    asm or cx, dx
    asm jz store
    asm or ax, ax
    asm jnz store
    asm mov bx, ds
    asm cmp bx, dx
    asm jne store
    asm xor cx, cx
    asm xor dx, dx
store:
    asm les bx, memory
    asm mov es:[bx], ax
    asm mov es:[bx+2], dx
    asm mov ax, 1
    asm jcxz done
    asm dec ax
done:   ;
}

static void near freeMemory(void far *far *memory, REGISTER unsigned size)
{
    if (*memory && size) _graphfreemem(*memory, size);
    *memory = 0;
}

/* a driver or font that may be anywhere in memory: moves its size bytes from image + *start down to
   the next paragraph, and returns that address. *start changes with it. */
static void far *near pascal alignImage(void far *image, unsigned far *start, unsigned size)
{
    asm mov si, word ptr image
    asm les bx, start
    asm add si, es:[bx]
    asm mov ax, si
    asm and ax, 0Fh
    asm sub es:[bx], ax
    asm mov dx, word ptr image+2
    asm mov ax, si
    asm mov cl, 4
    asm shr ax, cl
    asm add dx, ax
    asm and si, 0Fh
    asm jz aligned
    asm mov cx, size
    asm push ds
    asm mov ds, dx
    asm mov es, dx
    asm xor di, di
    asm cld
    asm rep movsb
    asm pop ds
aligned:
    asm xor ax, ax
}

/* makes a driver in memory known; returns its number */
int huge registerfarbgidriver(void far *image)
{
    struct driverHeader far *header = (struct driverHeader far *)((char far *)image + 0x80);
    register int i;

    if (state != GRAPHICS) {
        if (*(int far *)image != DRIVER_ID) return _gr_ErrCode = grInvalidDriver;
        if (header->version < 2 || header->minimum > 1) return _gr_ErrCode = grInvalidVersion;
        for (i = 0; i < driverCount; i++)
            if (!compare(header->name, drivers[i].file, 8)) {
                drivers[i].image = alignImage(image, &header->headerSize, header->size);
                _gr_ErrCode = 0;
                return i;
            }
    }
    return _gr_ErrCode = grError;
}

/* makes a font in memory known; returns its number */
int huge registerfarbgifont(void far *image)
{
    struct fontHeader far *header;
    long far *name;
    long *known;
    unsigned i;
    register struct font *f;

    if (*(int far *)image != FONT_ID) return _gr_ErrCode = grInvalidFont;
    asm les di, image                   /* the header is after the text's Ctrl-Z */
    asm mov cx, 0FFFFh
    asm mov al, 1Ah
    asm cld
    asm repne scasb
    asm mov word ptr header, di
    asm mov word ptr header+2, es
    if (header->version < 1 || header->minimum > 1) return _gr_ErrCode = grInvalidFont;
    name = (long far *)header->name;
    for (known = (long *)fonts[0].name, i = 0; i < FONTS; (char *)known += sizeof(struct font), i++)
#ifdef TC101
        if (*name == *(long far *)known) {
#else
        if (*name == *known) {
#endif
            f = &fonts[i];
            freeMemory(&f->memory, f->size);
            f->memory = 0;
            f->image = alignImage(image, &header->headerSize, header->size);
            f->size = 0;
            return i + 1;
        }
    return _gr_ErrCode = grError;
}

/* the size of the memory that a driver gets to work with; returns the size before */
unsigned huge setgraphbufsize(REGISTER unsigned size)
{
#ifdef TC101
    register unsigned old = bufferSize;
#else
    unsigned old = bufferSize;
#endif

    if (state != NO_GRAPHICS || size < 256) _gr_ErrCode = grError;
    else bufferSize = size;
    return old;
}

void huge getmoderange(int card, int far *low, int far *high)
{
    *low = 0;
    switch (card) {
    case 1:                             /* CGA */
        *high = 4;
        break;
    case 2:                             /* MCGA */
    case 8:                             /* ATT400 */
        *high = 5;
        break;
    case 9:                             /* VGA */
        *high = 2;
        break;
    case 3:                             /* EGA */
    case 4:                             /* EGA64 */
        *high = 1;
        break;
    case 5:                             /* EGAMONO */
        *low = 3;
        *high = 3;
        break;
    case 7:                             /* HERCMONO */
    case 10:                            /* PC3270 */
        *high = 0;
        break;
    case 6:                             /* IBM8514 */
        *high = 1;
        break;
    case -1:                            /* the driver in use */
        *high = getmaxmode();
        break;
    default:
        *low = -1;
        *high = -1;
    }
}

void huge detectgraph(int far *card, int far *mode)
{
    _gr_detectgraph(card, mode);
    if (*card < 0) _gr_ErrCode = *card = grNotDetected;
}

/* everything as before initgraph */
static void near reset(void)
{
    _BGI_ADD = (void far *)_GraphNotInstalled;
    _DDO_ADD = _GraphNotInstalled;
    infoTable = &info;
    savedDDO = 0;
    _FON_ADD = 0;
    driverMemory = 0;
    buffer = 0;
    infoTable->buffer = 0;
    infoTable->bufferSize = 0;
    infoTable->buffer2 = 0;
    infoTable->bufferSize2 = 0;
    infoTable->userDriver = 0;
    xAspect = yAspect = 1;
    loadedFont = 0;
    state = NO_GRAPHICS;
}

/* opens a file in a directory, or else in the current one. 1: neither is possible */
static int near pascal findFile(char far *directory, char far *name, unsigned far *size,
    REGISTER int error)
{
    char full[100];

    *size = 0;
    joinStrings(full, directory, name);
    _gr_ErrCode = openFile(full, size, error);
    if (_gr_ErrCode == 0) return 0;
    joinStrings(full, 0, name);
    _gr_ErrCode = openFile(full, size, error);
    if (_gr_ErrCode == 0) return 0;
    return 1;
}

/* sets _BGI_ADD to a driver, which it loads if it is not in memory; 0: that is not possible */
static int near pascal loadDriver(REGISTER int number, char far *directory)
{
    joinStrings(driverFile, drivers[number].name, ".BGI");
    if ((_BGI_ADD = drivers[number].image) != 0) {
        driverMemory = 0;
        driverSize = 0;
    } else {
        if (findFile(directory, driverFile, &driverSize, grInvalidDriver)) return 0;
        if (getMemory(&driverMemory, driverSize)) {
            closeFile();
            _gr_ErrCode = grNoLoadMem;
            return 0;
        }
        if (readFile(0, driverSize, driverMemory)) {
            freeMemory(&driverMemory, driverSize);
            return 0;
        }
        if (registerfarbgidriver(driverMemory) != number) {
            closeFile();
            _gr_ErrCode = grInvalidDriver;
            freeMemory(&driverMemory, driverSize);
            return 0;
        }
        _BGI_ADD = drivers[number].image;
        closeFile();
    }
    return 1;
}

void huge graphdefaults(void)
{
    struct palettetype far *first;

    if (state == NO_GRAPHICS) _GraphNotInstalled();
    setviewport(0, 0, statusTable->maxX, statusTable->maxY, 1);
    first = getdefaultpalette();
    asm push si
    asm push di
    asm push ds
    asm pop es
    asm lds si, first
#ifdef TC101
    asm lea di, palette
#else
    asm mov di, offset DGROUP:palette
#endif
    asm mov cx, 17
    asm cld
    asm rep movsb
    asm push es
    asm pop ds
    asm pop di
    asm pop si
    setallpalette(&palette);
    if (getpalettesize() != 1) setbkcolor(0);
    _backcolor = 0;
    setcolor(getmaxcolor());
    setfillpattern(solidPattern, getmaxcolor());
    setfillstyle(1, getmaxcolor());     /* SOLID_FILL */
    setlinestyle(0, 0, 1);              /* SOLID_LINE, NORM_WIDTH */
    settextstyle(0, 0, 1);              /* DEFAULT_FONT, HORIZ_DIR */
    settextjustify(0, 2);               /* LEFT_TEXT, TOP_TEXT */
    setwritemode(0);                    /* COPY_PUT */
    moveto(0, 0);
}

void huge initgraph(int far *card, int far *mode, char far *directory)
{
    char far *end;
    int found;
    int i = 0;

    _DDO_ADD = (void (far *)(void))MK_FP(FP_SEG(_BGI_ovr) + (FP_OFF(_BGI_ovr) + 32 >> 4), 0);
    if (*card == 0)                     /* DETECT: ask the user's drivers first */
        for (; i < driverCount && *card == 0; i++)
            if (drivers[i].detect) {
                found = drivers[i].detect();
                if (found >= 0) {
                    driverNumber = i;
                    *card = i + 0x80;
                    *mode = found;
                    break;
                }
            }
    _autodetect(&driverNumber, card, mode);
    if (*card < 0) {
        _gr_ErrCode = grNotDetected;
        *card = grNotDetected;
#ifdef TC101
        goto failed;
#else
failed:
        reset();
        return;
#endif
    }
    graphMode = *mode;
    if (directory == 0) path[0] = 0;
    else {
        copyString(path, directory);
        if (path[0]) {
            end = stringEnd(path);
            if (end[-1] != ':' && end[-1] != '\\') {
                *end = '\\';
                end++;
                *end = 0;
            }
        }
    }
    if (*card > 0x80) driverNumber = *card & 0x7F;
    if (!loadDriver(driverNumber, path)) {
        *card = _gr_ErrCode;
        goto failed;
    }
    asm push si                         /* info = all zeros */
    asm push di
    asm push ds
    asm pop es
    asm cld
    asm mov di, offset info
    asm mov ds, _StatSeg                /* match: DS is not used */
    asm mov cx, 45h
    asm xor al, al
    asm rep stosb
    asm mov ax, es
    asm mov ds, ax
    asm pop di
    asm pop si
    if (getMemory(&info.buffer, bufferSize)) {
        _gr_ErrCode = grNoLoadMem;
        *card = grNoLoadMem;
        freeMemory(&driverMemory, driverSize);
        goto failed;
    }
    info.ready = 0;
    info.userDriver = 0;
    buffer = info.buffer;
    info.buffer2 = info.buffer;
    info.bufferSize = bufferSize;
    info.bufferSize2 = bufferSize;
    info.result = &_gr_ErrCode;
    if (loaded) _reinstalldevice(&info);
    else _installdevice(&info);
    __move(&status, MK_FP(_StatSeg, _StatOfs), sizeof status);
    _initdevice(&info);
    if (status.error) {
        _gr_ErrCode = status.error;
#ifdef TC101
failed:
        reset();
        return;
#else
        goto failed;
#endif
    }
    infoTable = &info;
    statusTable = &status;
    maxMode = getmaxmode();
    xAspect = status.aspect;
    yAspect = ASPECT_UNIT;
    state = loaded = GRAPHICS;
    graphdefaults();
    _gr_ErrCode = 0;
}

/* makes a driver of the user's known; returns its number for initgraph */
int huge installuserdriver(char far *name, int huge (*detect)(void))
{
    char far *end;
    register int i;

    end = stringEnd(name) - 1;
    while (*end == ' ' && end >= name) {
        *end = 0;
        end--;
    }
    upperCase(name);
    for (i = 0; i < driverCount; i++)
        if (!compare(name, drivers[i].name, 8)) {
            drivers[i].detect = (int (far *)(void))detect;
            return i + 10;
        }
    if (driverCount >= DRIVERS) return _gr_ErrCode = grError;
    copyString(drivers[driverCount].name, name);
    copyString(drivers[driverCount].file, name);
    drivers[driverCount].detect = (int (far *)(void))detect;
    driverCount++;
    return driverCount + 9;
}

/* makes a font of the user's known, by the 4 letters of its file; returns its number */
int huge installuserfont(char far *name)
{
    char far *end;
    register int i;

    end = stringEnd(name) - 1;
    while (*end == ' ' && end >= name) {
        *end = 0;
        end--;
    }
    upperCase(name);
    for (i = 0; i < fontCount; i++)
        if (!compare(name, fonts[i].name, 4)) return i + 1;
    if (fontCount >= FONTS) return _gr_ErrCode = grError;
    /* bug: this takes the name from DGROUP, whatever its segment is */
    *(long *)fonts[fontCount].name = *(long *)name;
    fontCount++;
    return fontCount;
}

void huge setgraphmode(register int mode)
{
    if (state == NOT_USER) return;
    if (mode > maxMode) {
        _gr_ErrCode = grInvalidMode;
        return;
    }
    if (savedDDO) {
        _DDO_ADD = savedDDO;
        savedDDO = 0;
    }
    graphMode = mode;
    _gr_setgraphmode(mode);
    __move(&status, MK_FP(_StatSeg, _StatOfs), sizeof status);
    statusTable = &status;
    infoTable = &info;
    xAspect = status.aspect;
    yAspect = ASPECT_UNIT;
    graphdefaults();
}

int huge getgraphmode(void)
{
    if (!loaded) {
        _gr_ErrCode = grNoInitGraph;
        return -1;
    }
    return graphMode;
}

void huge restorecrtmode(void)
{
    _gr_restorecrtmode();
    if (!savedDDO) {
        savedDDO = _DDO_ADD;
        _DDO_ADD = _GraphNotInstalled;
    }
}

void huge closegraph(void)
{
    register struct font *f;
    register unsigned i;

    if (!loaded) {
        _gr_ErrCode = grNoInitGraph;
        return;
    }
    loaded = 0;
    restorecrtmode();
    freeMemory(&buffer, bufferSize);
    if (driverMemory) {
        freeMemory(&driverMemory, driverSize);
        drivers[driverNumber].image = 0;
    }
    reset();
    for (i = 0, f = fonts; i < FONTS; i++, f++)
        if (f->name[0] && f->size) {
            freeMemory(&f->memory, f->size);
            f->memory = 0;
            f->image = 0;
            f->size = 0;
        }
}

void huge cleardevice(void)
{
    _gr_cleardevice();
    moveto(0, 0);
}

void huge setviewport(register int left, register int top, int right, int bottom, int clip)
{
    if (left < 0 || top < 0 || statusTable->maxX < right || statusTable->maxY < bottom ||
        right < left || bottom < top) {
        _gr_ErrCode = grError;
        return;
    }
    view.left = left;
    view.top = top;
    view.right = right;
    view.bottom = bottom;
    view.clip = clip;
    _gr_setviewport(left, top, right, bottom, clip);
    moveto(0, 0);
}

void huge getviewsettings(struct viewporttype far *settings)
{
    *settings = view;
}

void huge clearviewport(void)
{
    struct fillsettingstype old;

    old = fillSettings;
    setfillstyle(0, 0);                 /* EMPTY_FILL */
    bar(0, 0, view.right - view.left, view.bottom - view.top);
    if (old.pattern == USER_FILL) setfillpattern(fillPattern, old.color);
    else setfillstyle(old.pattern, old.color);
    moveto(0, 0);
}

void huge moveto(REGISTER int x, REGISTER int y)
{
    _gr_moveto(x, y);
    currentX = x;
    currentY = y;
}

void huge moverel(int dx, int dy)
{
    moveto(currentX + dx, currentY + dy);
}

int huge getx(void)
{
    return currentX;
}

int huge gety(void)
{
    return currentY;
}

int huge getmaxx(void)
{
    return statusTable->maxX;
}

int huge getmaxy(void)
{
    return statusTable->maxY;
}

char far *huge getdrivername(void)
{
    if (state != GRAPHICS) return 0;
    return drivers[driverNumber].file;
}

char far *huge getmodename(int mode)
{
    copyString(modeName, _gr_getmodename(mode));
    return modeName;
}

void huge lineto(REGISTER int x, REGISTER int y)
{
    _gr_lineto(x, y);
    moveto(x, y);
}

void huge linerel(REGISTER int dx, REGISTER int dy)
{
    _gr_lineto(currentX + dx, currentY + dy);
    moveto(currentX + dx, currentY + dy);
}

void huge getlinesettings(struct linesettingstype far *settings)
{
    *settings = lineSettings;
}

void huge setlinestyle(register int style, unsigned pattern, register int thickness)
{
    if ((unsigned)style > 4 || (unsigned)thickness > 3) {
        _gr_ErrCode = grError;
        return;
    }
    lineSettings.linestyle = style;
    lineSettings.upattern = pattern;
    lineSettings.thickness = thickness;
    _gr_setlinestyle(style, pattern, thickness);
}

void huge rectangle(register int left, register int top, int right, int bottom)
{
    line(left, top, right, top);
    line(right, top, right, bottom);
    line(right, bottom, left, bottom);
    line(left, bottom, left, top);
}

void huge getfillsettings(struct fillsettingstype far *settings)
{
    *settings = fillSettings;
}

void huge setfillstyle(register int pattern, REGISTER int color)
{
    if ((unsigned)pattern > 11) {
        _gr_ErrCode = grError;
        return;
    }
    fillSettings.pattern = pattern;
    fillSettings.color = color;
    _gr_setfillstyle(pattern, color);
}

void huge getfillpattern(char far *pattern)
{
    asm push si
    asm push di
    asm mov si, offset fillPattern
    asm les di, pattern
    asm mov cx, 8
    asm cld
    asm rep movsb
    asm pop di
    asm pop si
}

void huge setfillpattern(char far *pattern, int color)
{
    if ((unsigned)getmaxcolor() < color) {
        _gr_ErrCode = grError;
        return;
    }
    fillSettings.pattern = USER_FILL;
    fillSettings.color = color;
    asm push si
    asm push di
    asm mov ax, ds
    asm mov es, ax
    asm lds si, pattern
    asm mov di, offset fillPattern
    asm mov cx, 8
    asm cld
    asm rep movsb
    asm mov ds, ax
    asm pop di
    asm pop si
    _gr_setfillpattern(pattern, color);
}

/* the height of a circle that is radius wide */
static int near pascal scaleRadius(unsigned radius)
{
    return (long)radius * xAspect / yAspect;
}

void huge arc(int x, int y, int start, int stop, REGISTER int radius)
{
    ellipse(x, y, start, stop, radius, scaleRadius(radius));
}

void huge circle(int x, int y, REGISTER int radius)
{
    ellipse(x, y, 0, 360, radius, scaleRadius(radius));
}

void huge getaspectratio(int far *x, int far *y)
{
    *x = xAspect;
    *y = yAspect;
}

void huge setaspectratio(int x, int y)
{
    xAspect = x;
    yAspect = y;
}

void huge pieslice(int x, int y, int start, int stop, REGISTER int radius)
{
    sector(x, y, start, stop, radius, scaleRadius(radius));
}

void huge setbkcolor(int color)
{
    if ((unsigned)color > 15) return;
    _backcolor = color;
    if (color == 0) palette.colors[0] = 0;
    else palette.colors[0] = palette.colors[color];
    _gr_setbkcolor(palette.colors[0]);
}

int huge getcolor(void)
{
    return _drawcolor;
}

int huge getbkcolor(void)
{
    return _backcolor;
}

void huge setallpalette(struct palettetype far *colors)
{
    unsigned i;
    unsigned size;
    struct palettetype far *new = colors;
    struct { struct palettetype palette; char overscan; } all;

    if (state == NO_GRAPHICS) return;
    size = new->size > 16 ? 16 : new->size;
    for (i = 0; i < size; i++)
        if (new->colors[i] > -1) palette.colors[i] = new->colors[i];
    if (new->colors[0] != -1) _backcolor = 0;
    asm push si                         /* all.palette = palette */
    asm push di
    asm push ss
    asm pop es
    asm mov si, offset palette
    asm lea di, all
    asm mov cx, 17
    asm cld
    asm rep movsb
    asm pop di
    asm pop si
    all.overscan = _OverScanColor;
    _gr_setallpalette(&all);
}

void huge setpalette(register int number, int color)
{
    if (state == NO_GRAPHICS || palette.size - 1 < (unsigned)number || color < 0) return;
    palette.colors[number] = color;
    if (number == 0) _backcolor = 0;
    _gr_setpalette(number, color);
}

void huge getpalette(struct palettetype far *colors)
{
    *colors = palette;
}

unsigned huge imagesize(int left, int top, int right, int bottom)
{
    register unsigned size;

    size = _gr_imagesize(left, top, right, bottom);
    /* bug: for an image over 64K _gr_imagesize returns 0, so this is no error */
    if (size == 0xFFFF) _gr_ErrCode = grError;
    return size;
}

/* the image must be on the screen as to its width; of its height only what fits is drawn */
void huge putimage(REGISTER int left, int top, unsigned far *image, int op)
{
    unsigned width;
#ifdef TC101
    register unsigned rows;
    register unsigned height;
#else
    unsigned height;
    register unsigned rows;
#endif

    width = image[0];
    rows = image[1];
    height = rows;
    rows = statusTable->maxY - (top + view.top);
    if (rows > height) rows = height;
    /* bug: rows is unsigned, so an image under the screen is not left out */
    if (left + view.left + width <= statusTable->maxX && left + view.left >= 0 && rows >= 0 &&
        top + view.top >= 0) {
        image[1] = rows;
        _gr_putimage(left, top, image, op);
        image[1] = height;
    }
}

void huge gettextsettings(struct textsettingstype far *settings)
{
    *settings = textSettings;
}

void huge outtext(char far *text)
{
    outtextxy(currentX, currentY, text);
    if (textSettings.horiz == 0 && textSettings.direction == 0)
        moveto(currentX + textwidth(text), currentY);
}

void huge settextjustify(register int horizontal, register int vertical)
{
    if (horizontal < 0 || horizontal > 2 || vertical < 0 || vertical > 2) {
        _gr_ErrCode = grError;
        return;
    }
    textSettings.horiz = horizontal;
    textSettings.vert = vertical;
    _gr_settextjustify(horizontal, vertical);
}

/* loads the font if it is not in memory; when that is not possible, it sets the built-in one */
void huge settextstyle(register int font, int direction, int size)
{
    unsigned length;
    void far *memory;
    void far *start;
    struct font *old;
    register struct font *f;

    if (statusTable->device == 3 || font == 0) goto set;
    if (font < 0 || font > fontCount) {
        _gr_ErrCode = grInvalidFontNum;
        goto builtIn;
    }
    if (font == textSettings.font) goto set;
    f = &fonts[font - 1];
    if (font != loadedFont) {
        /* bug: when no font is loaded, loadedFont is 0, and this looks before fonts, at the last
           characters of path. They are 0 unless the directory is 78 characters long */
        if (fonts[loadedFont - 1].size) {
            old = &fonts[loadedFont - 1];
            freeMemory(&old->memory, old->size);
            old->memory = 0;
            old->image = 0;
            old->size = 0;
        }
        if (!f->image) {
            joinStrings(fontFile, f->name, ".CHR");
            if (findFile(path, fontFile, &length, grInvalidFont)) {
                if (_gr_ErrCode == grFileNotFound) _gr_ErrCode = grFontNotFound;
                goto builtIn;
            }
            if (getMemory(&memory, length + 16)) {
                closeFile();
                _gr_ErrCode = grNoFontMem;
                goto builtIn;
            }
            start = MK_FP(FP_SEG(memory) + (FP_OFF(memory) + 15 >> 4), 0);
            if (readFile(0, length, start)) {
                freeMemory(&memory, length + 16);
                goto builtIn;
            }
            closeFile();
            if (registerfarbgifont(start) != font) {
                freeMemory(&memory, length + 16);
                goto invalid;
            }
            f->memory = memory;
            f->size = length + 16;
        }
        loadedFont = font;
    }
    _FON_ADD = f->image;
    goto set;
invalid:
    _gr_ErrCode = grInvalidFont;
builtIn:
    font = 0;
    size = 1;
set:
    textSettings.font = font;
    textSettings.direction = direction;
    textSettings.charsize = size;
    _gr_settextstyle(font, direction, size);
}

#ifdef BC30
void huge setusercharsize(int multX, int divX, int multY, int divY)
{
    _gr_setusercharsize(multX, divX, multY, divY);
    textSettings.charsize = 0;          /* USER_CHAR_SIZE */
}
#else
/* bug: factors above the screen's size are ignored, and the size set before stays, though textsettings says 0 */
void huge setusercharsize(REGISTER int multX, REGISTER int divX, int multY, int divY)
{
    if (statusTable->maxX >= multX && statusTable->maxX >= divX && statusTable->maxY >= multY &&
        statusTable->maxY >= divY)
        _gr_setusercharsize(multX, divX, multY, divY);
    textSettings.charsize = 0;          /* USER_CHAR_SIZE */
}
#endif

/* the height of the font: text does not matter */
int huge textheight(char far *text)
{
    return _gr_textheight();
}
