/* MAKE.H: what MAKE's source files share - the makefile's targets, rules and macros, and
 * the functions and variables more than one file uses.
 *
 * MAKE 3.5 keeps no symbols, so every name is descriptive. Borland C++ 2.0 lays out each
 * file's uninitialised variables by a hash of the name, so the names of those were chosen
 * to land where the original's variables are; renaming one moves it. */

/* A macro (TABLES.C): its name, and its value after the name's NUL. */
struct macro {
	char flags;			/* MAC_BUSY while it is being expanded */
	struct macro *next;		/* the next in its hash chain */
	char *other;			/* never used */
	char name[1];
};
#define MAC_BUSY	2

/* A line of an in-line file (&& ... in a command). */
struct line {
	struct line *next;
	char *text;
};

/* An in-line file (&& or <<): written before its command runs, deleted after it. */
struct inl {
	char named;			/* << gave it a name of its own */
	char keep;			/* KEEP: a named one is not deleted */
	struct inl *next;
	char *name;			/* that name, or MAKEnnnn.$$$ */
	struct line *lines;
};

/* A command of a target or a rule. */
struct cmd {
	struct cmd *next;
	char *extra;			/* never used */
	char *text;
	struct inl *inl;		/* its in-line files */
};

/* A dependency of a target. */
struct dep {
	struct dep *next;
	struct file *file;
};

/* An implicit rule .from.to, kept on the list of the extension it makes. */
struct rule {
	char *frompath;			/* the directories of {from}.x{to}.y, or "" */
	char *topath;
	struct rule *next;
	struct ext *from;
	struct cmd *cmds;
};

/* An extension that a rule makes or uses, with its .path. directory. */
struct ext {
	char *name;
	struct ext *next;
	struct rule *rules;		/* the rules that make a file of this extension */
	char *path;
	unsigned char order;		/* its place in .SUFFIXES, 0FFh when it is not there */
};

/* A target or a dependency. */
struct file {
	char *name;
	char *path;			/* the directory of name<dir>, or "" */
	char *searchpath;		/* the directories of {a;b}name, or "" */
	struct cmd *cmds;
	struct file *next;
	struct dep *deps;
	struct ext *ext;
	char made;			/* never used */
	unsigned long time;		/* its date and time once known, 0 before */
	char state;			/* checkcirc(), update(): 1 while visited, 3 in a cycle */
	char pathed;			/* findpath() gave it its extension's .path. directory */
	char precious;			/* .PRECIOUS: kept when its commands fail */
	char doublecolon;		/* 2: a target of "::", each with commands of its own */
};

/* An -I directory, searched for !include files. */
struct incdir {
	int unused;
	struct incdir *next;
	char *dir;			/* with a / at its end */
};

/* definefile()'s flags */
#define DEF_TARGET	1		/* a target: the first is made when the command line names none */
#define DEF_DOUBLE	2		/* a target of "::" */

/* BUILD.C: bringing a target up to date */
extern int moredeps;
extern int nomoredeps;
extern int byrule;
extern int expanddeps;
extern struct file *wantfile;
extern int ampersand;
extern int makinginl;
extern struct file *targetfile;
unsigned long pascal make(struct file *f, int depth);

/* MAKEIN.C: reading the makefile */
int pascal openfile(char *name);
long tellin(void);
int pascal openat(char *name, long pos);
void closein(void);
void pascal unget(int c);
int nextch(void);

/* MAIN.C */
void pascal defstring(char *text, char *next, int *skip);
void pascal strarg(char *opt, char *next, int *skip);

/* PATHDUP.C */
char *pascal pathdup(char *s);

/* TABLES.C: macros, targets, extensions and rules */
#define CHAINS		1000		/* in the hash table of the macros */
struct macro *pascal define(char *name, char *value);
void pascal undefine(char *name);
void revpaths(void);
void pascal inclib(char *dir);
void showmacros(void);
int pascal isdef(char *name);
struct macro *findmacro(void);
struct file *pascal definefile(char *name, char *path, char *searchpath, int flags);
struct rule *pascal definerule(struct ext *to, struct ext *from, char *frompath, char *topath);
struct ext *pascal defineext(char *name);
void pascal adddep(struct file *t, struct file *f);
struct cmd *pascal newcmd(struct cmd *prev, char *text, char *extra);
void pascal setpath(struct ext *e, char *path);

/* PARSE.C: the makefile parser */
void pascal process(char *name);
char *pascal alloc(unsigned n);
int parsedirective(void);

/* directives (dirtype) */
#define D_NONE		0
#define D_INCLUDE	1
#define D_UNDEF		3
#define D_IFDEF		4
#define D_IFNDEF	5
#define D_ENDIF		6
#define D_IF		7
#define D_ELSE		8
#define D_ELIF		10
#define D_ERROR		12

extern int dirtype;

/* SKIP.C: skipping parts of the makefile */
void pascal skipif(int mode, int done);
int pascal skipblanks(int c);
void pascal skiprest(int c);

/* EXEC.C: running a command */
unsigned long pascal getage(char *name);
unsigned long now(void);
char *pascal pathfind(char *name);
char *pascal filetime(char *name);
int pascal execute(char *cmd, char *args);
void importenv(void);

/* MACRO.C: macro expansion */
int pascal ifexpand(int c);
int pascal ifdefexpand(int c);
int pascal ifndefexpand(int c);
char *getinlname(void);
char *puttempname(void);
char *pascal expandtarget(struct file *t, char *s);
void pascal expandline(int c);
void pascal expandcmd(char *cmd, char *path);
void pascal skipline(int c);
void pascal put(int c);

/* IFEXPR.C: !if expressions */
int pascal ifexpr(char *s);

/* CONFIG.C: options */
char *pascal getoptions(int argc, char **argv);
int pascal istarget(char *arg);
void pascal macroarg(char *arg);
void pascal setoption(char *opt, char *next, int *skip);
void pascal setmakeflags(char **argv);
char *pascal strsave(char *s);

/* ERRORS.C: messages; fatal() and error() add "file line" when reading a makefile */
void fatal(char *fmt, ...);
void error(char *fmt, ...);
void msg(char *fmt, ...);
void pascal quit(int status);

/* SPAWN.C and SWAP.ASM: -S, swapping MAKE out of memory while a command runs */
int pascal redirect(char *name, int fd, int mode);
void pascal unredirect(int saved, int fd);
int pascal swapspawn(char *prog, char *args);
int pascal doswap(char *prog, char *args, char *dir, int dirlen);
void pascal setswapdir(char *dir);
extern unsigned far swapsize;		/* bytes that stay in memory */

/* the options (CONFIG.C) */
extern int debug;			/* -= (undocumented): debugging output */
extern int help;			/* -? -h */
extern int autodep;			/* -a .AUTODEPEND */
extern int silent;			/* -s .SILENT */
extern int showtimes;			/* -m */
extern int noexec;			/* -n */
extern int buildall;			/* -B */
extern int keeptemp;			/* -K .KEEP */
extern int nmake;			/* -N: as NMAKE does it */
extern int ignore;			/* -i .IGNORE */
extern int envwins;			/* -e: environment variables win over macros */
extern int printall;			/* -p */
extern int query;			/* -q */
extern int nobuiltins;			/* -r */
extern int swap;			/* -S .SWAP */
extern int stringopt;			/* a string option was given: -W cannot save them */

/* the makefile being read (ERRORS.C, PARSE.C) */
extern char *errfile;
extern int lineno;
extern int errcount;

/* buffers and lists (MACRO.C, MAIN.C) */
#define MAXLINE		0x1000
extern char expbuf[];			/* a line as expanded; also CONFIG.C's file buffer */
extern char macname[];			/* a macro's or a file's name */
extern char *outptr;			/* where put() writes in expbuf */
extern int maxname;			/* the significant length of a macro's name */
extern char *makefile;
extern char *nullstr;			/* "" */
extern char **myenv;			/* main()'s environment */
extern struct file *filechain;		/* every target and dependency */
extern struct file *filelast;
extern struct file *firsttarget;	/* made when the command line names none */
extern struct ext *extensions;
extern struct ext *lastext;
extern struct macro *macros[];		/* by hash() */
extern struct incdir *incdirs;		/* -I directories */

/* the messages (MSGS.C) */
extern char errsmsg[], fatalmsg[], errormsg[], nohowmsg[], execmsg[], badarg[], nomakemsg[];
extern char nomemmsg[], errdirmsg[], redirmsg[], notermmsg[], circmsg[], toolongmsg[];
extern char ifeofmsg[], baddirmsg[], badincmsg[], longnamemsg[], noendmsg[], noincmsg[];
extern char macrolongmsg[], iflongmsg[], cmdlongmsg[], rulelongmsg[], badundefmsg[];
extern char elsemsg[], cmdsyntaxmsg[], elifmsg[], endifmsg[], badcharmsg[], syntaxmsg[];
extern char nomacromsg[], octalmsg[], charlongmsg[], divzeromsg[], redefmsg[], badtransmsg[];
extern char subsmsg[], replmsg[], noparenmsg[], inccyclemsg[], suffixesmsg[], bothcolonsmsg[];
extern char ifdeflongmsg[], ifndeflongmsg[], nomatchmsg[], noquotemsg[], stringopmsg[];
extern char mixedmsg[], nocolonmsg[], keepmsg[], eofmsg[], pathlistmsg[], rulepathsmsg[];

#ifdef PROTMODE
/* the protected-mode MAKE.EXE */
extern int far break_pressed;		/* BREAK.ASM: Ctrl-Break was pressed */
void far hook_ctrl_break(void *unused);
void far restore_ctrl_break(void *unused);
void far hook_fault(void);		/* FAULT.ASM */
void far restore_fault(void);
void unhookbreak(void);			/* MAIN.C */
void breakexit(void);
void checkbreak(void);
int extender(void);			/* PARSE.C */
#endif
