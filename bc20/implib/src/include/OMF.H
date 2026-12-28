/* OMF.H: the object-module records of an import library.
 *
 * A record is a type byte, a word with the length of what follows, the contents, and a byte
 * that makes the sum of all the record's bytes zero. A name in a record is a length byte and
 * the characters.
 *
 * A library is a header record, the modules, each starting on a page of the size the header
 * gives, a record that pads the file to a multiple of 512 bytes, and the dictionary. */

#define THEADR	0x80			/* starts a module: its name */
#define COMENT	0x88			/* a comment: flags, class, text */
#define MODEND	0x8A			/* ends a module */
#define LIBHDR	0xF0			/* starts a library */
#define LIBEND	0xF1			/* the padding before the dictionary */

/* A module of an import library has no code. It holds one comment of class A0h, "OMF
 * extensions", subtype 1: a function to import from a DLL. After the subtype come a byte, 1 to
 * import by ordinal and 0 to import by name; the function's name in the program; the DLL's
 * module name; and a word, the ordinal, or 0 to import under the same name. */
#define CC_OMFEXT	0xA0
#define IMPDEF		1

#define PAGESIZE	16		/* a library page, as LIBHDR's length of 0Dh gives it */
#define BLOCKSIZE	512		/* a dictionary block */
#define NBUCKETS	37		/* the hash buckets that start each dictionary block */
#define BLOCKFULL	0xFF		/* the byte after them, when the block has no room left */
