/* PRJ2MAK.H: what the source files of PRJ2MAK share. */

/* a translator of the Transfer menu */
typedef struct trans {
	char *title;
	char *program;
	char *options;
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
typedef struct {
	int id;				/* of the option */
	char text[8];
	int value;			/* the value the switch stands for. Never used. */
	int kind;			/* SW_... */
	int size;
	void *data;			/* never used: the table of options has it too */
	char *(*convert)();	/* SW_CONVERT: a function of SWITCHES.C */
} SWITCH;

#define SW_FLAG		0		/* text as it is: the option is not the default */
#define SW_STRING	1		/* text, then the option, a string */
#define SW_NUMBER	2		/* text, then the option, a number of 1 or 2 bytes */
#define SW_CONVERT	3

/* PRJ2MAK.C */
extern char *cfgfname;
extern char *prjfname;
extern char exename[];
extern int switch_count;
extern int any_nodebug;
extern int writing;

/* CONFIG.C */
extern char auto_depend;
OPTNODE *read_options(FILE *fp);
char *linker_switches(OPTNODE *list);
int sort_switches(SWITCH *table);
void write_config(FILE *out, OPTNODE *list, char *cfgname, char *makname);

/* PROJECT.C */
extern char cc_macro[];
extern int have_rc;
extern char resname[];
extern char defname[];
PRJNODE *read_project(FILE *fp);
TRANS *read_transfers(FILE *fp);
int is_project(FILE *fp);
char *find_program(TRANS *list, char *title);
char *find_options(TRANS *list, char *title);
char *expand(char **pp, char *filename);
TARGET *build_targets(char *exename, PRJNODE *file, TRANS *transfers);

/* MAKEFILE.C */
void write_header(FILE *out, TRANS *transfers);
void write_link(FILE *out, TARGET *prj, char *cfgname, char *switches, TRANS *transfers);
void write_rule(FILE *out, TARGET *target);

/* UTIL.C */
extern int errcount;
extern char msg_memory[], msg_nofile[], msg_badprj[], msg_empty[], msg_diskfull[], msg_missing[];
extern char head_translators[], head_implicit[], head_files[], head_path[], implicit_rules[];
extern char head_lists[], head_explicit[], head_config[];
void error(char *fmt, ...);
void warning(char *fmt, ...);
void *xmalloc(unsigned n);
char *xstrdup(char *s);
char *upper(char *s);
int is_linked(char *name);
int not_source(char *name);
char *add_ext(char *name, char *ext, int force, int keepdir);
char *exe_name(char *name, char *dir);
