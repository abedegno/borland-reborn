/* The buffer sizes that filebuf's functions (the FSB* modules) share. */
#ifndef __IOS1_H
#define __IOS1_H

/* A filebuf keeps some characters before the read position, so that they can be put back:
   PUTBACK of them, or one when the buffer is SMALL_BUFFER characters or less. */
#define PUTBACK         4
#define SMALL_BUFFER    8
#define BUFFER_SIZE     (PUTBACK + 512)     /* what a filebuf allocates */

#define putback_size(length)    ((length) > SMALL_BUFFER ? PUTBACK : 1)

#endif
