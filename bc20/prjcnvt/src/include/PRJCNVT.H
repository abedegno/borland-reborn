/* PRJCNVT.H: what the source files of PRJCNVT share. */

#if !defined(TC101) && !defined(BC30)
/* The released STDIO.H has *(f)->curp++ in these two macros. PRJCNVT.EXE has the code of a macro
 * that moves curp first, so it was compiled with another STDIO.H. */
#undef getc
#undef putc
#define getc(f) \
	((--((f)->level) >= 0) ? (unsigned char)(++(f)->curp)[-1] : _fgetc(f))
#define putc(c, f) \
	((++((f)->level) < 0) ? (unsigned char)((++(f)->curp)[-1] = (c)) : _fputc((c), f))
#endif

/* a file named in an old project file */
typedef struct dep {
	char *name;
	struct dep *depends;		/* the files named in parentheses after it */
	struct dep *next;
} DEP;

/* PRJCNVT.C */
extern char *infilename;
extern FILE *outfile;
extern FILE *infile;
extern char *outfilename;

/* CONFIG.C */
extern char projfilename[];
extern OPTION prjoptions[];
#ifndef TC101
int is_project(FILE *fp);
#endif
int is_config(FILE *fp, unsigned version);
void read_config(FILE *fp);

/* CONVERT.C */
void convert(FILE *in, FILE *out);

/* PRJREAD.C */
DEP *read_list(FILE *fp);

/* STAMP.C */
long file_stamp(char *name);

/* PRJWRITE.C */
void write_header(FILE *fp);
void begin_files(FILE *fp);
void write_file(char *name, FILE *fp);
void end_files(FILE *fp);
void write_end(FILE *fp);
void write_options(FILE *fp);

/* MESSAGES.C */
extern char msg_memory[];
extern char msg_nofile[];
extern char msg_badprj[];
extern char msg_empty[];
extern char msg_diskfull[];
extern char msg_missing[];
#ifndef TC101
extern char msg_renaming[];
#endif

/* UTIL.C */
extern int error_count;
void error(char *msg);
void warning(char *fmt, ...);
void *xmalloc(unsigned n);
char *add_ext(char *name, char *ext, int force);
