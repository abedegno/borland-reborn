/* PRJCNVT.H: what the four source files of PRJCNVT share. */

/* The released STDIO.H has *(f)->curp++ in these two macros. PRJCNVT.EXE has the code of a macro
 * that moves curp first, so it was compiled with another STDIO.H. */
#undef getc
#undef putc
#define getc(f) \
	((--((f)->level) >= 0) ? (unsigned char)(++(f)->curp)[-1] : _fgetc(f))
#define putc(c, f) \
	((++((f)->level) < 0) ? (unsigned char)((++(f)->curp)[-1] = (c)) : _fputc((c), f))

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

/* PRJREAD.C */
extern char projfilename[];
extern OPTION prjoptions[];
int is_project(FILE *fp);
int is_config(FILE *fp, unsigned version);
void read_config(FILE *fp);
void convert(FILE *in, FILE *out);
long file_stamp(char *name);

/* PRJWRITE.C */
void write_header(FILE *fp);
void begin_files(FILE *fp);
void write_file(char *name, FILE *fp);
void end_files(FILE *fp);
void write_end(FILE *fp);
void write_options(FILE *fp);

/* UTIL.C */
extern int errcount;
extern char msg_memory[];
extern char msg_nofile[];
extern char msg_badprj[];
extern char msg_empty[];
extern char msg_diskfull[];
extern char msg_missing[];
extern char msg_renaming[];
void error(char *msg);
void warning(char *fmt, ...);
void *xmalloc(unsigned n);
char *add_ext(char *name, char *ext, int force);
