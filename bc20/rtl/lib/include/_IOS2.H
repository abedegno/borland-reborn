/* What the second half of the iostream sources share and Borland's headers do not declare. */
#ifndef __IOS2_H
#define __IOS2_H

/* One slot of an ios object's user array: xalloc() hands out the index, iword() and pword()
   return the slot as one or the other. iostream.h only names this union. */
union ios_user_union {
    long lword;
    void *pword;
};

/* stdiobuf keeps this many bytes for pushed back characters in front of its buffer. */
#define PUTBACK 4

#endif
