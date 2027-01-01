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
#define COM_MEMBERS     0xE200          /* of a class, structure or union: TDM_... */
#define COM_TYPE        0xE300          /* TD_... */
#define COM_ENUM_MEMBERS 0xE400
#define COM_SCOPE_START 0xE500
#define COM_SYMBOLS     0xE600          /* TDS_... */
#define COM_SCOPE_END   0xE700
#define COM_SOURCE_FILE 0xE800
#define COM_DEPENDENCY  0xE900          /* name and time of a file that was read; alone: the end of the list */
#define COM_COMPILER    0xEA00          /* version of the records, memory model */
#define COM_EXTERN      0xEB00          /* an external name with its type; for TASM, which writes EXTDEF itself */
#define COM_PUBLIC      0xEC00          /* the same for a public name */
#define COM_CLASS       0xED00          /* of C++, with its bases: TDC_... */
#define COM_CODE_OFFSETS 0xEE00
#define COM_METHOD_CLASS 0xF800         /* the function whose scopes follow is this member function */
#define COM_DEBUG_VERSION          0xF900          /* version of the debug information, 3.0: from it on symbols have a file and line (as TDUMP reads it) */
#define COM_OPTIMIZED   0xFA00          /* OPTIMIZATIONS_DONE */

/* the code of a type in a COM_TYPE record */
#define TD_NEAR_PTR     0x15
#define TD_FAR_PTR      0x16            /* then 1 for a huge pointer */
#define TD_SEG_PTR      0x17
#define TD_ARRAY        0x1A
#define TD_STRUCT       0x1E
#define TD_UNION        0x1F
#define TD_ENUM         0x22
#define TD_FUNCTION     0x23
#define TD_MEMBER_FUNCTION 0x2D
#define TD_CLASS        0x2E
#define TD_BASED_PTR    0x30
#define TD_NEAR_REF     0x34
#define TD_FAR_REF      0x35
#define TD_MEMBER_PTR   0x38            /* 2.0 had 33h, which does not say how many bases are possible */
#define TD_FAR_CALL     0x04            /* of a function, added to the convention */
/* about a member function */
#define TDMF_MEMBER     0x01            /* and not any other inline function */
#define TDMF_HAS_CODE   0x02            /* code is made for it (inline functions only) */
#define TDMF_OPERATOR   0x04
#define TDMF_INLINE     0x08
#define TDMF_PASCAL_THIS 0x10           /* pascal, and `this' is not the first argument */
/* about a class */
#define TDC_STRUCT      0x01            /* struct, not class */
#define TDC_FAR_VTABLE  0x02
#define TDC_FAR_THIS    0x04
#define TDC_FAR_THIS_IN_BASES 0x08      /* with TDC_FAR_THIS and without -Vb (the meaning is a guess) */
#define TDC_VIRTUAL_BASE 0x8000         /* added to the number of a base class */

/* where a symbol of a COM_SYMBOLS record is */
#define TDS_STATIC      0               /* group, segment and offset follow; of a function TDF_... is added */
#define TDS_FRAME       2               /* in the stack frame: its offset follows */
#define TDS_REGISTER    4               /* in a register: its number follows */
#define TDS_CONSTANT    5               /* a constant: its value follows */
#define TDS_TYPEDEF     6
#define TDS_TAG         7
#define TDS_PARAMETER   8               /* added for a parameter */
#define TDS_OPTIMIZED   8               /* alone: how many parts of the code follow (start, end, place), where the variable is there */
#define TYPE_ID_VOID    1               /* the numbers of these types are fixed */
#define TYPE_ID_DOUBLE  15
#define FIRST_TYPE_ID   24              /* of the types of the program */

/* the byte behind the type of a function, about the way to its return address: 8 it has a frame, and in the four bits above how
   many words lie between the place that BP points to and the address */
#define TDF_FUNCTION    0x18
#define TDF_INTERRUPT   0x98

/* the byte before a member in a COM_MEMBERS record; below 40h it is the width of a bit field */
#define TDM_OFFSET      0x40            /* not a member: the next one is at the offset that follows */
#define TDM_METHOD      0x48
#define TDM_DESTRUCTOR  0x49
#define TDM_CONSTRUCTOR 0x4A
#define TDM_CONVERSION  0x4B
#define TDM_VIRTUAL     0x04            /* added for a virtual function */
#define TDM_STATIC_DATA 0x60
#define TDM_TAG         0x70            /* a type that is declared in the class */
#define TDM_TYPEDEF     0x71
#define TDM_END         0xC0            /* the end: the size of the class follows */
#define TDM_LAST        0x80            /* the last constant of an enumeration */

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
