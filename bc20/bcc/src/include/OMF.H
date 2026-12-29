/* Role: numbers of the object file: OMF records, Turbo Debugger comment records, fixups and
   the flags of the output layer. */
#ifndef OMF_H
#define OMF_H

/* types of the OMF records */
#define OMF_THEADR        0x80
#define OMF_COMENT        0x88
#define OMF_MODEND        0x8A
#define OMF_EXTDEF        0x8C
#define OMF_PUBDEF        0x90
#define OMF_LINNUM        0x94
#define OMF_LNAMES        0x96
#define OMF_SEGDEF        0x98
#define OMF_GRPDEF        0x9A
#define OMF_FIXUPP        0x9C
#define OMF_LEDATA        0xA0
#define OMF_COMDEF        0xB0
#define OMF_LPUBDEF       0xB6

/* COMDEF: the kind of a communal variable, and what stands before a length that does not
   fit in 7 bits */
#define COMDEF_FAR        0x61
#define COMDEF_NEAR       0x62
#define COMDEF_WORD       0x81
#define COMDEF_DWORD      0x88

/* the first word of a COMENT record: an attribute byte of 0, then the class */
#define COM_EXPORT        0xA000  /* a Windows definition; subtype 2 is an export */
#define COM_OVERLAY       0xA100  /* written for overlay code */
#define COM_EXTERN_TYPE   0xE000  /* the type of the external name before it */
#define COM_PUBLIC_TYPE   0xE100  /* the type of the public name before it */
#define COM_MEMBERS       0xE200  /* the members of a class, structure or union */
#define COM_TYPE          0xE300  /* a type */
#define COM_ENUM_MEMBERS  0xE400  /* the constants of an enumeration */
#define COM_SCOPE_START   0xE500
#define COM_SYMBOLS       0xE600  /* a list of symbols */
#define COM_SCOPE_END     0xE700
#define COM_SOURCE_FILE   0xE800
#define COM_DEPENDENCY    0xE900  /* name and time of a file read; alone: end of the list */
#define COM_COMPILER      0xEA00  /* version of the records, memory model */
#define COM_EXTERN        0xEB00  /* an external name with its type */
#define COM_PUBLIC        0xEC00  /* a public or static name with its type and address */
#define COM_CLASS         0xED00  /* the bases of a class */
#define COM_CODE_OFFSETS  0xEE00
#define COM_METHOD_CLASS  0xF800  /* the class of the function being compiled */

/* the code of a type in a COM_TYPE record */
#define TD_NEAR_PTR       0x15
#define TD_FAR_PTR        0x16
#define TD_SEG_PTR        0x17
#define TD_ARRAY          0x1A
#define TD_STRUCT         0x1E
#define TD_UNION          0x1F
#define TD_ENUM           0x22
#define TD_FUNCTION       0x23
#define TD_MEMBER_FUNCTION 0x2D
#define TD_CLASS          0x2E
#define TD_BASED_PTR      0x30
#define TD_MEMBER_PTR     0x33
#define TD_NEAR_REF       0x34
#define TD_FAR_REF        0x35

/* where a symbol of a COM_SYMBOLS record is */
#define TDS_FRAME         2     /* in the stack frame: its offset follows */
#define TDS_REGISTER      4     /* in a register: its number follows */
#define TDS_CONSTANT      5     /* a constant: its value follows */
#define TDS_TYPEDEF       6
#define TDS_TAG           7
#define TDS_PARAMETER     8     /* added for a parameter */
#define TYPE_ID_DOUBLE 15       /* the debug index of double, which is fixed */
/* the byte before a member in a COM_MEMBERS record; below 8 it is the width of a bit field */
#define TDM_OFFSET        0x40  /* not a member: the next one is at the offset that follows */
#define TDM_METHOD        0x48
#define TDM_DESTRUCTOR    0x49
#define TDM_CONSTRUCTOR   0x4A
#define TDM_CONVERSION    0x4B
#define TDM_VIRTUAL       0x04  /* added for a virtual function */
#define TDM_STATIC_METHOD 0x50
#define TDM_STATIC_DATA   0x60
#define TDM_END           0xC0  /* the end: the size of the class follows */
#define TDM_LAST          0x80  /* added for the last member of a structure, the last constant of an enumeration */

/* the byte behind the type of a function whose frame is known */
#define TDF_FUNCTION      0x18
#define TDF_INTERRUPT     0x98

/* kinds of the relocations of a segment (RELOC_KIND, FRAGFIX_KIND) */
#define FIX_OFFSET        1     /* the offset of a symbol */
#define FIX_SEGMENT       3     /* its segment */
#define FIX_BLOCK_OFFSET  5     /* an offset in the segment itself */
#define FIX_RELATIVE      6     /* the distance to the symbol: a near call or jump */
#define FIX_FAR_POINTER   7
#define FIX_DATA_SEGMENT  10    /* the segment or group of the data */
#define FIX_EMULATOR      11    /* one of the names FIxRQQ, FJxRQQ for the 8087 emulator */
#define FIX_HERE          16    /* the offset of the fixup itself */

/* the fix data byte of a FIXUPP entry: how the frame and the target are named */
#define FIXDAT_GROUP_SEGMENT 0x14
#define FIXDAT_GROUP_EXTERN  0x16
#define FIXDAT_HERE_EXTERN   0x46  /* the frame is that of the fixup itself */
#define FIXDAT_SEGMENT       0x54
#define FIXDAT_EXTERN        0x56
/* numbers in place of the id of a segment */
#define SEGMENT_NONE      0xFFFF   /* communal: the linker places it */
#define SEGMENT_VIRTUAL   0x4000   /* from here on: a virtual segment, 0x4000 and its external index */

/* CODE_OUTPUT_FLAGS */
#define CODEF_PATH_GIVEN  0x01  /* the output file was named on the command line */
#define CODEF_FLOAT_USED  0x02
#define CODEF_IN_CODE     0x04  /* bytes go to the code of the function being compiled */
/* ASM_OUTPUT_FLAGS */
#define ASMF_HEADER_DONE  0x01
#define ASMF_NEEDS_DGROUP 0x02  /* DGROUP@ must be declared */
#define ASMF_USES_VARARGS 0x04  /* the function takes the address behind its last parameter */
#define ASMF_DEFAULT_CODE 0x08  /* the code segment has its default name */

/* CSYM_PREP_FLAGS, read with GET_PREPARED_FLAGS */
#define PREPF_NEAR_DATA   0x0004
#define PREPF_REGISTER    0x0008 /* the variable is in a register */
#define PREPF_FAR_DATA    0x0010
#define PREPF_DEBUG_FLAGS 0x0020 /* a function whose debug flags are written */
#define PREPF_COMMUNAL    0x0080
#define PREPF_AT_NAME     0x0100 /* its name begins with '@'; of a function: write a debug record */
#define PREPF_EXPORT      0x0200

#endif
