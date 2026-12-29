/* EXEFILE.H: the parts of an .EXE file that PATCHCFG.C and BRAND.C read to find the data segment in it */

/* the header at the start of the file */
struct exeheader {
	int	signature, lastpage, pages, relocations;
	unsigned headerparas;
	int	minalloc, maxalloc, ss, sp, checksum, ip, cs;
	unsigned relocoffset, overlay;
};

/* a far address, as in the relocation table */
struct segoff {
	unsigned off, seg;
};
