/* FILES.H: looking for files */
#ifndef FILES_H
#define FILES_H

struct FoundFile {
    char reserved[21];
    byte attributes;
    unsigned time, date;
    long size;
    char name[13];
};

int far pascal FINDFIRST(char far *name, struct FoundFile far *found, int attributes);
int far pascal FINDNEXT(struct FoundFile far *found);

int far pascal FILE_EXISTS(char far *name);
long far pascal FILE_TIME(char far *name);      /* the date is in the high word; 0 when there is no such file */
#endif
