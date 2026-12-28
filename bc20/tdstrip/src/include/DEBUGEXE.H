/* DEBUGEXE.H: the parts of an EXE file made with TLINK /v, and of an object file

   After the program's image the file has, each starting on a multiple of 16 bytes:
     overlays   a struct block "FBOV" with the size of what follows it, then the overlays; "FBRS" is
                skipped in the same way
     symbols    a struct debugheader and the tables it counts
   In a Windows program the symbols are the end of the file, after the block "NB02" and 8 more bytes; the
   last 8 bytes are another block, whose size counts back from the end to the first. */

struct exeheader {
	unsigned signature;		/* EXE_SIGNATURE */
	unsigned lastPage;		/* bytes in the last page of 512; 0 is a whole one */
	unsigned pages;
	unsigned relocCount;
	unsigned headerSize;		/* these three in paragraphs */
	unsigned minAlloc;		/* memory needed after the image */
	unsigned maxAlloc;
	unsigned ss;
	unsigned sp;
	unsigned checksum;
	unsigned ip;
	unsigned cs;
	unsigned relocs;		/* where the relocation table is; NEW_EXE or more: a Windows program */
	unsigned overlay;
	char newHeader[36];
};
#define EXE_SIGNATURE	0x5A4D
#define NEW_EXE		0x40

struct block {
	char signature[4];
	long size;
};

struct debugheader {			/* bc20/tlink's DEBUG_HEADER_REC names every field */
	unsigned magic;			/* DEBUG_MAGIC */
	unsigned version;
	char counts[28];		/* the sizes of the tables */
	unsigned long imageSize;	/* of the EXE file without symbols, or 0. The file has
					   the uninitialized data after it, as zeros. */
	char rest[12];
};
#define DEBUG_MAGIC	0x52FB

/* object files: record types */
#define COMENT		0x88
#define LINNUM		0x94
