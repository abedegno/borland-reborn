/* SRCLOC.H: a position in the source text, stored in expression nodes and passed by value. */
#ifndef SRCLOC_H
#define SRCLOC_H

struct SourceLocation { unsigned int file,line,column; };
typedef char SourceLocationSize[(sizeof(struct SourceLocation)==6)?1:-1];

#endif
