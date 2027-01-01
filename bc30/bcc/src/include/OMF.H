/* OMF.H: numbers of the object file: its records, the comment records for Turbo Debugger, and the fixups */
#ifndef OMF_H
#define OMF_H

/* types of the records */
#define OMF_THEADR      0x80
#define OMF_COMENT      0x88
#define OMF_MODEND      0x8A
#define OMF_EXTDEF      0x8C
#define OMF_PUBDEF      0x90
#define OMF_LINNUM      0x94
#define OMF_LNAMES      0x96
#define OMF_SEGDEF      0x98
#define OMF_GRPDEF      0x9A
#define OMF_FIXUPP      0x9C
#define OMF_LEDATA      0xA0
#define OMF_COMDEF      0xB0
#define OMF_LPUBDEF     0xB6

/* the first word of a COMENT record: an attribute byte of 0, then the class */
#define COM_TRANSLATOR  0
#define COM_OVERLAY     0xA100          /* written for overlay code */
#define COM_EXPORT      0xA000          /* for the linker of Windows programs; a 2 follows, then the name */
#define COM_EXTERN_TYPE 0xE000          /* the type of the external name before it */
#define COM_PUBLIC_TYPE 0xE100          /* the type of the public name before it */
#define COM_SOURCE_FILE 0xE800
#define COM_DEPENDENCY  0xE900          /* name and time of a file that was read; alone: the end of the list */
#define COM_COMPILER    0xEA00          /* version of the records, memory model */
#define COM_PUBLIC      0xEC00          /* a name with its type */
#define COM_CODE_OFFSETS 0xEE00
#define COM_F9          0xF900          /* only a 3 in it; not known */
#define COM_OPTIMIZED   0xFA00          /* OPTIMIZATIONS_DONE */

#define COMDEF_WORD     0x81            /* in COMDEF: before a length that does not fit in 7 bits */
#define COMDEF_DWORD    0x88            /* before one that does not fit in 16 bits */
#define COMDEF_FAR      0x61            /* the number of elements and the size of one follow */
#define COMDEF_NEAR     0x62            /* the size follows */

/* kinds of Relocation */
#define FIX_BLOCK       0               /* an offset in the segment itself, of a switch table (probably) */
#define FIX_OFFSET      1               /* the offset of a symbol */
#define FIX_SEGMENT     3               /* its segment */
#define FIX_NUMBER      5               /* an offset in the segment itself; the "symbol" is a number to add */
#define FIX_RELATIVE    6               /* the distance to the symbol: a near call or jump */
#define FIX_FAR_POINTER 7
#define FIX_DATA_SEGMENT 10             /* the segment or group of the data */
#define FIX_EMULATOR    11              /* one of the names FIxRQQ, FJxRQQ for the 8087 emulator */
#define FIX_HERE        16              /* the offset of the fixup itself */

/* the fix data byte of an entry in FIXUPP: how the frame and the target are named */
#define FIXDAT_GROUP_SEGMENT 0x14
#define FIXDAT_GROUP_EXTERN  0x16
#define FIXDAT_HERE_EXTERN   0x46       /* the frame is that of the fixup itself */
#define FIXDAT_SEGMENT       0x54
#define FIXDAT_EXTERN        0x56

#define SEGMENT_NONE    0xFFFF          /* of a communal variable: the linker places it */
#define SEGMENT_COMMON  0x8000          /* in Segment.parent, which is left out of the number in the object file */
#endif
