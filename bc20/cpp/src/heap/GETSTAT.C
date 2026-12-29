/* target: GETSTAT */
/* opts: -mm -G -O -Z -p -zCCODE2 -zACODE */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The same file as bcc's src/heap/GETSTAT.C; its code is the same in both programs. */
/* Role: far-memory heap: returns HEAP_STATUS, the result of the last heap call. */
/* Overview: far entry that returns HEAP_STATUS, the result of the last heap
   call: 0, or 1000h (no memory), 1001h (no descriptors), 1002h (bad handle
   or argument).  BCC.EXE also has 1003h (swap-file error); CPP.EXE has no
   swap file. */
extern unsigned int HEAP_STATUS;
static unsigned int far pascal _loadds GET_HEAP_STATUS(void)   /* Returns HEAP_STATUS, the result code of the last heap call. */
{
    return HEAP_STATUS;
}
