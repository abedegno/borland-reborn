/* PRJ2MAK.H: what the source files of PRJ2MAK share. */

/* a translator of the Transfer menu */
typedef struct trans {
	char *title;
	char *program;
#ifndef TC101
	char *options;
#endif
	struct trans *next;
} TRANS;

/* a file of the project, as the project file has it */
typedef struct prjnode {
	int flags;			/* FILE_... of PRJFILE.H */
	char *name;
	char *options;			/* the last three may be NULL or "" */
	char *output;
	char *translator;
	struct prjnode *next;
} PRJNODE;

/* a line of commands of a rule */
typedef struct cmd {
	char *text;
	struct cmd *next;
} CMD;

/* a file a target depends on. For the project itself: what is linked, with how to link it */
typedef struct dep {
	char *name;
	char is_lib;
	char nolink;
	char nodebug;
	char overlay;
	struct dep *next;
} DEP;

/* a target of the makefile */
typedef struct target {
	char *name;
	CMD *cmds;			/* NULL: the implicit rule makes it */
	DEP *deps;
	char nolink;
	char nodebug;
	char overlay;
	struct target *next;
} TARGET;

/* a list of some of the DEPs of the project */
typedef struct link {
	DEP *dep;
	struct link *next;
} LINK;

/* where the value of an option of the project file is kept */
typedef struct {
	int id;
	int size;
	void *data;
} OPTION;

/* an option that the project file sets to something else than the default */
typedef struct optnode {
	OPTION *opt;
	struct optnode *next;
} OPTNODE;

/* the switch of an option */
#ifdef TC101
typedef struct {
	int id;				/* of the option */
	int kind;			/* SW_... */
	void *text;			/* SW_CONVERT: a function of SWITCHES.C; else the switch, with
					 * a % for the option's value but for SW_FLAG */
} SWITCH;
#else
typedef struct {
	int id;				/* of the option */
	char text[8];
	int value;			/* the value the switch stands for. Never used. */
	int kind;			/* SW_... */
	int size;
	void *data;			/* never used: the table of options has it too */
	char *(*convert)();	/* SW_CONVERT: a function of SWITCHES.C */
} SWITCH;
#endif

#define SW_FLAG		0		/* text as it is: the option is not the default */
#define SW_STRING	1		/* text, then the option, a string */
#define SW_NUMBER	2		/* text, then the option, a number of 1 or 2 bytes */
#define SW_CONVERT	3

/* PRJ2MAK.C */
extern char *cfgfilename;
extern char *prjfilename;
extern char exename[];
extern int any_nodebug;
#ifdef TC101
extern FILE *makfp;
extern char *makfilename;
#else
extern int switch_count;
extern int writing;
#endif

/* CONFIG.C */
extern char auto_depend;
OPTNODE *read_options(FILE *fp);
char *linker_switches(OPTNODE *list);
#ifndef TC101
int sort_switches(SWITCH *table);
#endif
void write_config(FILE *out, OPTNODE *list, char *cfgname, char *makname);

/* PROJECT.C */
PRJNODE *read_project(FILE *fp);
TRANS *read_transfers(FILE *fp);
int is_project(FILE *fp);

/* TARGETS.C */
extern char cc_macro[];
TARGET *build_targets(char *exename, PRJNODE *file, TRANS *transfers);
char *expand(char **pp, char *filename);
#ifndef TC101
extern int have_rc;
extern char resname[];
extern char defname[];
char *find_program(TRANS *list, char *title);
char *find_options(TRANS *list, char *title);
#endif

/* MAKEFILE.C */
void write_header(FILE *out, TRANS *transfers);
#ifdef TC101
void write_link(FILE *out, TARGET *prj, char *cfgname, char *switches);
void finish_makefile(FILE *out);
#else
void write_link(FILE *out, TARGET *prj, char *cfgname, char *switches, TRANS *transfers);
#endif
void write_rule(FILE *out, TARGET *target);

/* MESSAGES.C */
extern char msg_memory[], msg_nofile[], msg_badprj[], msg_empty[], msg_diskfull[], msg_missing[];
#ifndef TC101
extern char head_translators[], head_implicit[], head_files[], head_path[], implicit_rules[];
extern char head_lists[], head_explicit[], head_config[];
#endif

#ifdef TC101
/* SWITCHES.C */
char *switch_text(int id, void *data);

#endif
/* UTIL.C */
extern int err_count;
void error(char *fmt, ...);
void warning(char *fmt, ...);
void *xmalloc(unsigned n);
char *xstrdup(char *s);
#ifdef TC101
char *find_file(char *dirs, char *name, char *missing);
#else
char *upper(char *s);
#endif
int is_linked(char *name);
int not_source(char *name);
char *add_ext(char *name, char *ext, int force, int keepdir);
char *exe_name(char *name, char *dir);
