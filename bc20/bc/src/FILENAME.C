/* target: seg051 */
/* opts: -mm -p -Y -O -Z -d -y */
/* names of files: taken apart, completed, compared and searched for; texts in the data segment, and the IDE's own sprintf() */
#include <dos.h>
#include "RTL.H"
#include "CATCH.H"
#include "FILES.H"
#include "NOTICE.H"
#include "FILENAME.H"

/* a character and the 0 after it in one go */
#define PUT_LAST(text, c)	(*(int *)(text) = (c))
#define IS_LAST(text, c)	(*(int *)(text) == (c))

#define MARK	((char)0xFF)		/* in a text: the next byte is not a character */

/* the character is read once, into AX */
#define NO_SLASH(c)	((_AX = (c)) != '\\' && _AX != '/')

extern char far * far pascal RTL_STRNCPY(char far *to, char far *from, unsigned count);	/* bcc/src/rtl */
extern char far * far pascal RTL_STRCHR(char far *text, int c);
extern void VIDEO_CALL(void);		/* 02C3:0091 */
extern void DOS_CALL(void);		/* 02C3:0008 */
extern char far *findAnyOf(char far *text, char far *characters);	/* 0D58:0002 */

int acceptAnyName = 0;
int acceptPorts = 0;
static struct { char name[5]; char port; } devices[] = {
    "CON", 0, "AUX", 1, "COM1", 1, "COM2", 1, "NUL", 0, "PRN", 1, "LPT1", 1, "LPT2", 1, "LPT3", 1
};
static char notInNames[] = ";,=+<>|\"[]";

int lengthWritten;
char pathDirectory[DIRECTORY_SIZE];
char far *formatPlace;
char pathName[NAME_SIZE];
char pathSuffix[EXTENSION_SIZE];
char pathDrive[DRIVE_SIZE];

void capitalsFar(char far *text)
{
    while (*text = RTL_TOUPPER(*text)) text++;
}

void capitals(char *text)
{
    capitalsFar(text);
}

unsigned textLength(char *text)
{
    return STRING_LENGTH(text);
}

char *copyText(char *to, char *from)
{
    return (char *)STRING_COPY(to, from);
}

char *copyLetters(char *to, char *from, unsigned count)
{
    return (char *)RTL_STRNCPY(to, from, count);
}

char *joinText(char *to, char *more)
{
    return (char *)STRING_APPEND(to, more);
}

int compareTexts(char *a, char *b)
{
    return COMPARE_NAME(a, b);
}

char *findCharacter(char *text, char c)
{
    return (char *)RTL_STRCHR(text, c);
}

/* COUNT characters at most, with the slash that DOS wants */
static void copyPart(char *to, char *from, int count)
{
    if (to) {
        while (count--) {
            *to++ = *from == '/' || *from == '\\' ? slash : *from;
            if (!*from++) break;
        }
        *to = 0;
    }
}

static int isDevice(char *name)
{
    int i;
    char *p, *device;

    for (i = 0; i < 9; i++) {
        p = name;
        device = devices[i].name;
        if (acceptPorts && devices[i].port) continue;
        while (RTL_TOUPPER(*p) == *device) {
            if (!*p) return 1;
            p++;
            device++;
        }
    }
    return 0;
}

/* any of the four may be 0. For a name that is not allowed: a message, and the result 0 */
int splitPath(char far *path, char *drive, char *directory, char *name, char *extension)
{
    char *end, *second;
    int i, wrong;
    char text[160];		/* a 0, then the path */
    char *p;
    int parts;

    second = &text[2];
    wrong = 0;
    parts = 0;
    if (drive) *drive = 0;
    if (directory) *directory = 0;
    if (name) *name = 0;
    if (extension) *extension = 0;
    if (!path) goto done;
    while (*path == ' ') path++;
    text[0] = 0;
    for (i = 0; i < 80; i++) {
        if ((_CX = path[i]) == 0) break;
        if (_CL <= ' ' || findCharacter(notInNames, _CX)) {
            wrong = 1;
            goto done;
        }
    }
    STRING_COPY(&text[1], path);
    p = &text[1];
    while (p = findCharacter(p, ':'))
        if (p++ != second) goto bad;

    p = end = text + textLength(&text[1]);
    for (;; p--) {			/* the extension */
        switch (*p) {
        case '.':
            parts |= HAS_EXTENSION;
            copyPart(extension, p, EXTENSION_SIZE - 1);
            *p = 0;
            p--;
            goto findName;
        case '/':
        case ':':
        case '\\':
            parts &= ~HAS_WILDCARD;
        case 0:
            p = end;
            goto findName;
        case '*':
        case '?':
            parts |= HAS_WILDCARD;
        }
    }
findName:
    for (;; p--) {
        switch (*p) {
        case '/':
        case ':':
        case '\\':
        case 0:
            p++;
            if (*p) parts |= HAS_NAME;
            copyPart(name, p, NAME_SIZE - 1);
            *p = 0;
            p--;
            if (*p == 0) goto done;
            goto findDirectory;
        case '.':
        bad:
            wrong = 1;
            goto done;
        case '*':
        case '?':
            parts |= HAS_WILDCARD;
        }
    }
findDirectory:
    if (p >= second) {
        p = second;
        if (*p == ':') {
            if (*++p) parts |= HAS_DIRECTORY;
            copyPart(directory, p, 65);
            *p = 0;
            parts |= HAS_DRIVE;
            copyPart(drive, &text[1], 2);
            goto done;
        }
    }
    copyPart(directory, &text[1], 65);
    if (*directory) parts |= HAS_DIRECTORY;
done:
    if (wrong || name && isDevice(name)) {
        if (!acceptAnyName) {
            STRING_APPEND((char *)STRING_APPEND(STRING_COPY(text, "\""), path), "\"");
            showFatal(illegalFileName, text);
        }
        parts = 0;
    }
    return parts;
}

/* returns the end */
static char far *copyFar(char far *to, char *from)
{
    while (*to = *from++) to++;
    return to;
}

char isSlash(char c)
{
    return c == '\\' || c == '/';
}

/* not after a drive alone */
char *addSlash(char *path)
{
    char *end = path;

    if (end && *end && !IS_LAST(end + 1, ':')) {
        end += textLength(end);
        if (!isSlash(end[-1])) PUT_LAST(end, slash);
    }
    return path;
}

void joinInto(char far *path, char *drive, char *directory, char *name, char *extension)
{
    char far *end = path;

    if (drive && *drive) {
        end = copyFar(end, drive);
        if (end[-1] != ':') *end++ = ':';
    }
    if (directory && *directory) {
        end = copyFar(end, directory);
        if (!isSlash(end[-1])) *end++ = slash;
    }
    if (name) end = copyFar(end, name);
    if (extension) end = copyFar(end, extension);
    *end = 0;
}

/* makes the directory start at the root and takes "." and ".." out of it. CURRENT is the directory that it is relative to,
   with a drive; with 0 the one of DOS. An empty drive is filled in */
void wholeDirectory(char *drive, char *directory, char *current)
{
    char c;
    char text[132];
    char *p, *end;

    *(p = text) = 0;
    if (drive && !*drive) {
        if (current) {
            *drive = *current;
            drive[1] = ':';
            drive[2] = 0;
        } else *drive = currentDrive();
    }
    if (NO_SLASH(*directory)) {
        if (!current) {
            currentDirectory(*drive, text);
            copyText(text, text + 2);
        } else copyText(text, current + 2);
    }
    joinText(text, directory);
    while (*p) {
        for (end = ++p; (_AX = *end) != 0 && _AX != '\\' && _AX != '/'; end++) ;
        c = *end;
        *end = 0;
        if (*p == '.') {
            _AX = *(int *)(p + 1);
            if (_AL == 0) {				/* "." */
                *end = c;
                copyText(--p, end);
                continue;
            }
            if (_AX == '.') {			/* "..": back to the slash before the last one */
                *end = c;
                if (--p != text)
                    while (--p >= text)
                        if ((_AX = *p) == '\\' || _AX == '/') break;
                if (text <= p) copyText(p, end);
            }
        } else {
            *end = c;
            p = end;
        }
    }
    STRING_COPY(directory, text);
}

int sameFile(char far *a, char far *b)
{
    char driveA[DRIVE_SIZE], driveB[DRIVE_SIZE];
    char nameA[10], nameB[10];
    char extensionA[6], extensionB[6];
    char current;
    char directoryA[66], directoryB[66];
    int bothWays;		/* one directory starts at the root and the other does not */

    splitPath(a, driveA, directoryA, nameA, extensionA);
    splitPath(b, driveB, directoryB, nameB, extensionB);
    if (compareTexts(nameA, nameB) || compareTexts(extensionA, extensionB)) return 0;

    current = currentDrive();
    if (*driveA || *driveB) {
        if (*driveA == 0) {
            driveA[0] = current;
            driveA[1] = ':';
            driveA[2] = 0;
        } else if (*driveB == 0) {
            driveB[0] = current;
            driveB[1] = ':';
            driveB[2] = 0;
        }
        if (*driveA != *driveB) return 0;
    }
    if ((*directoryA || *directoryB) && compareTexts(directoryA, directoryB)) {
        bothWays = isSlash(*directoryA) ^ isSlash(*directoryB);
        if (*directoryA == 0 || bothWays || findCharacter(directoryA, '.')) wholeDirectory(driveA, directoryA, 0);
        if (*directoryB == 0 || bothWays || findCharacter(directoryB, '.')) wholeDirectory(driveB, directoryB, 0);
        if (compareTexts(directoryA, directoryB)) return 0;
    }
    return 1;
}

/* fills in what PATH lacks: the directory, the name ("*" when NAME is 0) and the extension. PATH may also name a directory.
   Without IS_COMPLETE in the result there is no such directory, or an error came between */
int completeName(char *path, char *directory, char *name, char *extension)
{
    int parts = 0;
    char given[160], whole[68];

    if (CATCH_ERROR()) {
        parts = 0;
        goto done;
    }
    capitals(copyText(given, path));
    if (isDirectory(given)) {
        addSlash(given);
        parts |= IS_COMPLETE;
    }
    parts = splitName(given);
    if (!parts && given[0]) goto done;
    if (!(parts & (HAS_DRIVE | HAS_DIRECTORY)) && directory && *directory) {
        copyText(whole, directory);
        addSlash(whole);
        capitals(whole);
        if (!isDirectory(whole)) goto done;
        parts |= splitPath(whole, pathDrive, pathDirectory, 0, 0) & (HAS_DRIVE | HAS_DIRECTORY) | IS_COMPLETE;
    }
    if (parts & (HAS_DRIVE | HAS_DIRECTORY) && !(parts & IS_COMPLETE)) {
        joinText(copyText(whole, pathDrive), pathDirectory);
        if (!isDirectory(whole)) goto done;
    }
    parts |= IS_COMPLETE;
    if (!(parts & HAS_NAME)) {
        if (name) copyText(pathName, name);
        else PUT_LAST(pathName, '*');
        if (pathName[0]) {
            parts |= HAS_NAME;
            capitals(pathName);
        }
        if (findAnyOf(pathName, "?*")) parts |= HAS_WILDCARD;
    }
    if (!(parts & HAS_EXTENSION)) {
        if (extension) copyText(pathSuffix, extension);
        else pathSuffix[0] = 0;
        if (pathSuffix[0]) {
            parts |= HAS_EXTENSION;
            capitals(pathSuffix);
        }
        if (findAnyOf(pathSuffix, "?*")) parts |= HAS_WILDCARD;
    }
    joinName(path);
done:
    catchDepth--;
    return parts;
}

void writeCharacter(char c)
{
    _AL = c;
    _AH = 0x0E;
    _BL = 7;
    VIDEO_CALL();
}

void writeText(char *text)
{
    while (*text) {
        if (*text == MARK) {
            text++;
            text++;
            continue;
        }
        if (*text == '\n') writeCharacter('\r');
        writeCharacter(*text++);
    }
}

void printCharacter(char c)
{
    _AH = 6;
    _DL = c;
    DOS_CALL();
}

void printText(char far *text)
{
    while (*text) {
        if (*text == MARK) {
            text++;
            text++;
            continue;
        }
        if (*text == '\n') printCharacter('\r');
        printCharacter(*text++);
    }
}

int splitName(char far *path)
{
    return splitPath(path, pathDrive, pathDirectory, pathName, pathSuffix);
}

void joinName(char far *path)
{
    joinInto(path, pathDrive, pathDirectory, pathName, pathSuffix);
}

void fullPath(char *to, char *from)
{
    splitName(from);
    wholeDirectory(pathDrive, pathDirectory, 0);
    joinName(to);
}

/* formats as printf()'s, given one by one to PUT:
	%d %u %X %s %c %%	with -, 0, * and a width; l makes the numbers long; %s takes a far pointer
	L and T			before the width: a blank before and after the text
	%q			the character after it fills up fields from now on, instead of blanks */
static void near formatText(void near (*put)(int), char far *format, char _ss *arguments)
{
    int filler;
    unsigned length;

    filler = ' ';
    while (*format) {
    unsigned long value;
    int isLong, hasSign, width, left, blankBefore, blankAfter;
    unsigned missing;
    char far *digits;
    int c;
    int fill;
    char sign;
    unsigned digit;
    char number[12];

        c = *format;
        format++;
        if (c != '%') {
            if (c == '\n') put('\r');
            put(c);
            continue;
        }
        isLong = hasSign = width = left = blankBefore = blankAfter = 0;
        fill = filler;
        c = *format;
        for (;;) {
            switch (c) {
            case '-': left = 1; break;
            case 'L': blankBefore = 1; break;
            case 'T': blankAfter = 1; break;
            default: goto options;
            }
            format++;
            c = *format;
        }
    options:
        switch (c) {
        case '0':
            fill = '0';
        case '1': case '2': case '3': case '4': case '5': case '6': case '7': case '8': case '9':
            do {
                width = width * 10 + c - '0';
                format++;
                c = *format;
            } while (c >= '0' && c <= '9');
            break;
        case '*':
            width = *((int _ss *)arguments)++;
        }
        switch (*format) {
        case 'l':
            isLong = 1;
            format++;
        }
        digits = &number[11];
        *digits = 0;
        length = 0;
        switch (*format) {
        case 'd':
            hasSign = 1;
            if (isLong) value = *((long _ss *)arguments)++;
            else value = *((int _ss *)arguments)++;
            goto decimal;
        case 'u':
            if (isLong) value = *((long _ss *)arguments)++;
            else value = *((unsigned _ss *)arguments)++;
        decimal:
            sign = 0;
            if (value == 0x80000000L) {		/* has no positive number */
                digits = "2147483648";
                if (hasSign) sign = '-';
                length = 10;
            } else if (!value) {
                digits = "0";
                length = 1;
            } else {
                if ((long)value < 0 && hasSign) {
                    sign = '-';
                    value = -value;
                }
                while (value) {
                    *--digits = value % 10 + '0';
                    value /= 10;
                    length++;
                }
            }
            if (sign) {
                *--digits = sign;
                length++;
            }
        show:
            length += blankBefore + blankAfter;
            if (!width) width = length;
            if (width < length) length = width;
            missing = width - length;
            if (missing > 0 && !left)
                do put(fill); while (--missing);
            if (blankBefore) put(' ');
            length -= blankBefore + blankAfter;
            while (length--) put(*digits++);
            if (blankAfter) put(' ');
            if (left && missing > 0)
                do put(fill); while (--missing);
            break;
        case 'X':
            if (isLong) value = *((long _ss *)arguments)++;
            else value = *((unsigned _ss *)arguments)++;
            while (value) {
                digit = value & 15;
                if (digit > 9) digit += 'A' - 10;
                else digit += '0';
                *--digits = digit;
                length++;
                value >>= 4;
            }
            goto show;
        case 'c':
            c = *((int _ss *)arguments)++;
            digits = (char *)&c;
            length = 1;
            goto show;
        case 's':
            digits = *((char far * _ss *)arguments)++;
            length = STRING_LENGTH(digits);
            goto show;
        case '%':
            put('%');
            break;
        case 'q':
            format++;
            filler = *format;
            break;
        default:
            put('@');
        }
        format++;
    }
}

static void near putFormatted(int c)
{
    *formatPlace = c;
    formatPlace++;
    lengthWritten++;
}

int cdecl formatInto(char far *to, char far *format, ...)
{
    lengthWritten = 0;
    formatPlace = to;
    formatText(putFormatted, format, (char _ss *)(&format + 1));
    *formatPlace = 0;
    return lengthWritten;
}

/* the next of the directories in PATH, which blanks and semicolons part. Returns the place after it, 0 at the end */
static char * near nextDirectory(char *path, char *directory)
{
    char *end;
    int length;

    if (!path || !*path) return 0;
    while (*path && findCharacter(" ;", *path)) path++;
    end = path;
    while (*end && !findCharacter(" ;", *end)) end++;
    copyLetters(directory, path, length = end - path);
    directory[length] = 0;
    return path + length;
}

/* looks for the file in the directories of PATH, and in the current one first (1) or last (2). When it is there, NAME becomes the
   whole name */
int findOnPath(char *name, char *path, int currentToo)
{
    char *rest;
    char directory[68], list[130], found[80];

    rest = list;
    splitName(copyText(found, name));
    if (currentToo == 1) copyText(list, ".;");
    else list[0] = 0;
    if (path) joinText(list, path);
    if (currentToo == 2) joinText(list, ".;");
    while (rest = nextDirectory(rest, directory)) {
        if (directory[1] == ':') {
            pathDrive[0] = directory[0];
            PUT_LAST(pathDrive + 1, ':');
            copyText(directory, directory + 2);
        } else pathDrive[0] = 0;
        copyText(pathDirectory, directory);
        joinName(found);
        if (fileExists(found)) {
            copyText(name, found);
            return 1;
        }
    }
    return 0;
}
