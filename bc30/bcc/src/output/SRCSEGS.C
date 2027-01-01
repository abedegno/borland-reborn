/* in BCC: 52 at 1A04 */
/* in the IDE: 132 at 1B13 */
/* opts in the IDE: -K -b- */
/* SRCSEGS.C: the source files of the program, as the debug information has them. There is a record for a file each time that the
   compiler begins to read it or goes back to it, and for each code segment that it writes to. Each record has a serial number, which
   the positions in the source carry. */
#include "OUTPUT.H"

/* a new file; returns the serial number */
int far pascal FILE_NUMBER(char far *name)
{
    register struct SourceFile near *file;

    file = (struct SourceFile near *) TABLE_EXTEND(&SOURCE_FILES, sizeof(struct SourceFile));
    SOURCE_FILE(file, name) = name;
    SOURCE_FILE(file, segment) = CODE_SEGMENT ? CODE_SEGMENT : 1;
    SOURCE_FILE(file, first_record) = 0;
    SOURCE_FILE(file, line_count) = 0;
    SOURCE_FILE(file, named) = 0;
    SOURCE_FILE(file, used) = 0;
    SOURCE_FILE(file, serial) = ++LAST_FILE_NUMBER;
    SOURCE_FILE(file, debug_number) = 0;
    return LAST_FILE_NUMBER;
}

/* the same file with the same serial number writes to another code segment now */
int far pascal COPY_FILE_NUMBER(int serial)
{
    register struct SourceFile near *file, near *old;

    old = (struct SourceFile near *) FIND_SOURCE_FILE(serial);
    if (!old)
        return 0;
    file = (struct SourceFile near *) TABLE_EXTEND(&SOURCE_FILES, sizeof(struct SourceFile));
    SOURCE_FILE(file, name) = SOURCE_FILE(old, name);
    SOURCE_FILE(file, segment) = CODE_SEGMENT;
    while (SOURCE_FILE(old, first_record))
        old = (struct SourceFile near *) SOURCE_FILE(old, first_record);
    SOURCE_FILE(file, first_record) = (unsigned) old;
    SOURCE_FILE(file, line_count) = 0;
    SOURCE_FILE(file, named) = 0;
    SOURCE_FILE(file, used) = 0;
    SOURCE_FILE(file, serial) = serial;
    SOURCE_FILE(file, debug_number) = 0;
    return SOURCE_FILE(file, serial);
}

/* back to a file after an #include: it gets a new serial number */
int far pascal REUSE_FILE_NUMBER(int serial)
{
    register struct SourceFile near *old, near *file;

    old = (struct SourceFile near *) FIND_SOURCE_FILE(serial);
    if (!old)
        return 0;
    if ((CODE_SEGMENT ? CODE_SEGMENT : 1) != SOURCE_FILE(old, segment))
        return FILE_NUMBER(SOURCE_FILE(old, name));
    file = (struct SourceFile near *) TABLE_EXTEND(&SOURCE_FILES, sizeof(struct SourceFile));
    SOURCE_FILE(file, name) = SOURCE_FILE(old, name);
    SOURCE_FILE(file, segment) = SOURCE_FILE(old, segment);
    while (SOURCE_FILE(old, first_record))
        old = (struct SourceFile near *) SOURCE_FILE(old, first_record);
    SOURCE_FILE(file, first_record) = (unsigned) old;
    SOURCE_FILE(file, line_count) = 0;
    SOURCE_FILE(file, named) = 0;
    SOURCE_FILE(file, used) = 0;
    SOURCE_FILE(file, serial) = ++LAST_FILE_NUMBER;
    SOURCE_FILE(file, debug_number) = 0;
    return LAST_FILE_NUMBER;
}

/* gives a file its number for the debugger: that of its earlier record, or the next one */
void far pascal NUMBER_SOURCE_FILE(struct SourceFile near *file)
{
    struct SourceFile near *other;
    unsigned last;

    last = 0;
    if (SOURCE_FILE(file, first_record) && SOURCE_FILE(SOURCE_FILE(file, first_record), debug_number)) {
        SOURCE_FILE(file, debug_number) = SOURCE_FILE(SOURCE_FILE(file, first_record), debug_number);
        return;
    }
    for (other = (struct SourceFile near *) 2; (unsigned) other < SOURCE_FILES.used; other++)
        if (SOURCE_FILE(other, debug_number) > last)
            last = SOURCE_FILE(other, debug_number);
    if (SOURCE_FILE(file, first_record))
        SOURCE_FILE(SOURCE_FILE(file, first_record), debug_number) = last + 1;
    SOURCE_FILE(file, debug_number) = last + 1;
}

/* the number of the present file for the debugger */
int far pascal SOURCE_FILE_NUMBER(void)
{
    register struct SourceFile near *file;

    file = (struct SourceFile near *) SOURCE_FILES.used - 1;
    SOURCE_FILE(file, used) = 1;
    if (SOURCE_FILE(file, first_record))
        file = (struct SourceFile near *) SOURCE_FILE(file, first_record);
    if (!SOURCE_FILE(file, debug_number))
        NUMBER_SOURCE_FILE(file);
    return SOURCE_FILE(file, debug_number);
}

/* the last record with a serial number, or 0 */
unsigned far pascal FIND_SOURCE_FILE(unsigned serial)
{
    register struct SourceFile near *file, near *found;

    found = 0;
    for (file = (struct SourceFile near *) 2; (unsigned) file < SOURCE_FILES.used; file++)
        if (SOURCE_FILE(file, serial) == serial)
            found = file;
    return (unsigned) found;
}
