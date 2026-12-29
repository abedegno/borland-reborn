/* SORT.H: sorting an array of records (0AF3) */
#ifndef SORT_H
#define SORT_H

/* the result of COMPARE is above 0 when A belongs after B; it gets A with the segment of RECORDS as it is, which may be a handle */
extern void sortRecords(int count, void far *records, int size, int (*compare)(void far *a, void far *b));	/* 0AF3:0025 */

#endif
