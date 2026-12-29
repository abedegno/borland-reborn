/* INSTALL.H: the script that tells INSTALL what to do (SCRIPT.C), and the modules' shared declarations */
#include <setjmp.h>

/* ---- the script: texts ---- */

/* a text made from parts; the parts are joined */
struct text {
	int	kind;
	void	*value;
	struct text *next;
};
#define TEXT_LITERAL	0	/* value is the text */
#define TEXT_SETTING	1	/* the value of a struct setting */
#define TEXT_FILE	2	/* the file that is being installed */
#define TEXT_PATH	3	/* the full path of the struct text value */
#define TEXT_NAME	4	/* the last part of the path of the struct text value */
#define TEXT_DESTDRIVE	5	/* the drive to install on */
#define TEXT_SOURCEDRIVE 6	/* the drive to install from */

/* ---- conditions ---- */

struct condition {
	int	kind;
	void	*a, *b;
};
#define COND_EQUAL	0	/* the texts a and b are the same */
#define COND_AND	1	/* the conditions a and b */
#define COND_OR		2
#define COND_NOT	3	/* not the condition a */
#define COND_PASS1	4	/* the rule that is being done is of pass 1 */
#define COND_PASS0	5

/* a test of a drive or a file */
struct check {
	int	kind;
	struct text *name;
	struct condition *when;	/* only test when this holds */
};
#define CHECK_LABEL	0	/* the disk's volume label is name */
#define CHECK_EMPTY	1	/* the disk to install on has no files */
#define CHECK_FILE	2	/* there is a file name */
#define CHECK_WRITE	3	/* the file name can be created */

/* ---- settings: what the user can choose ---- */

struct setting {
	int	kind;
	char	*value;
	void	*choices;	/* struct text *; for SET_TOGGLE and SET_PICK an array of them that ends with 0 */
	struct check *check;
	struct text *error;	/* what to say when the check fails */
	int	index;		/* the choice */
};
#define SET_TEXT	0
#define SET_TOGGLE	1
#define SET_PICK	2
#define SET_PATH	3

/* ---- menus ---- */

struct action {
	int	kind;		/* an index into INTERP.C's table */
	void	*a, *b;
};
#define ACT_SET		0	/* change the struct setting a */
#define ACT_LEAVE	1	/* leave the menu */
#define ACT_ENTER	2	/* do what the item says */
#define ACT_MESSAGE	3
#define ACT_INSTALL	4	/* install by the rules a */
#define ACT_MENU	5	/* show the struct menu a */
#define ACT_HIDE	6
#define ACT_IF		7	/* do the actions b when the condition a holds */
#define ACT_CALL	8	/* call a function, with the texts of b */
#define ACT_BACK	9
#define ACT_DESCRIBE	10	/* show the text a in the window at the bottom */
#define ACT_UP		11
#define ACT_DOWN	12
#define ACT_FIRST	13
#define ACT_LAST	14
#define ACT_QUIT	15
#define ACT_ASSIGN	16	/* the struct setting a gets the text b */
#define ACT_END		17

/* what the actions of the interpreter return */
#define DONE		0
#define GO_BACK		(-2)
#define FAILED		(-3)

struct item {
	int	kind;
	struct text *text;
	int	key;			/* ITEM_KEY: the key; ITEM_DRIVE: the drive */
	struct action *enter;		/* what Enter does */
	struct action *describe;	/* what to do when the item is chosen */
	struct text *help;		/* ITEM_KEY: what the last line says about it */
};
#define ITEM_CHOICE	0
#define ITEM_KEY	1
#define ITEM_BLANK	3
#define ITEM_DRIVE	4

struct menu {
	int	x, y;
	struct item *items;
	int	count;
	int	width;
	int	helpy;
	unsigned window;
};

/* ---- what the computer needs ---- */

struct need {
	int	kind;
	unsigned kilobytes;
	struct text *error;
};
#define NEED_DISK	1
#define NEED_FREE	2	/* free memory */
#define NEED_MEMORY	3	/* memory in all */

/* ---- the installation ---- */

struct command {
	int	kind;
	void	*a, *b;
};
#define CMD_CALL	0	/* call the function a with the texts of b */
#define CMD_COPYPART	1	/* copy the part of a file b[0] to its place in b[1] */
#define CMD_COPY	2	/* copy the file b[0] to b[1] */
#define CMD_CREATE	3	/* write the text b[1] to the file b[0]; show the text a */
#define CMD_RUN		4	/* run the program b[0] with the arguments b[1]...; show the text a. Its output is lost */
#define CMD_RUNSHOW	5	/* the same; the output goes to the screen */
#define CMD_IF		6	/* do the commands b when the condition a holds */
#define CMD_END		7
#define CMD_MESSAGE	8	/* show the text b and wait */
#define CMD_APPEND	9	/* add the text b[1] to the file b[0] */
#define CMD_RUNNOTE	10	/* CMD_RUN; the output goes to the window with the notes */
#define CMD_MENU	11	/* show the menu b */
#define CMD_HIDE	12	/* take the menu b away */
#define CMD_ASSIGN	13	/* the struct setting a gets the text b */

/* what to do with the files whose names match */
struct filerule {
	char	*pattern;		/* 0: the end */
	struct command *commands;
};

struct rules {
	int	pass;			/* 2: the end */
	struct text *disk;		/* the name of the disk to install on */
	struct check *check;		/* how to know that disk */
	struct filerule *files;
};

/* one of the source disks */
struct disk {
	char	*name;
	struct check *check;
	struct condition *when;
	char	done;
};

/* ---- SCRIPT.C ---- */

struct box {
	char	*text;
	int	x, y;
};

extern struct box title, copyright, welcome;
extern char background[], menucolor[], barcolor[], errorcolor[], statuscolor[], hotcolor[], textcolor[], askcolor[];
extern struct setting *settings[];
extern struct need needs[];
extern struct menu mainmenu;
extern char help_sourcedrive[], help_sourcepath[];
extern struct disk *disks;	/* the set the user has; one of these: */
extern int diskcount;
extern struct disk disks_720[], disks_1440[], disks_360[], disks_1200[];
extern int ndisks_720, ndisks_1440, ndisks_360, ndisks_1200;

/* ---- errors: guarded() is a setjmp() that rethrow() or an error comes back to ---- */

#define MAXTRY 10
extern int trylevel;
extern jmp_buf trybuffer[MAXTRY];
#define guarded() (++trylevel >= MAXTRY ? fatal(FATAL_INTERNAL) : setjmp(trybuffer[trylevel]))
int	rethrow(void);
int	unguard(void);

/* fatal()'s errors */
#define FATAL_NONE	0
#define FATAL_MEMORY	1
#define FATAL_INTERNAL	2
#define FATAL_WINDOW	3
#define FATAL_SUBDIRS	4
int	fatal(int error);
#define checkwindow() if (werror()) fatal(FATAL_WINDOW)

/* ---- INTERP.C ---- */

extern int palette;		/* 0 monochrome, 1 colour, 2 black and white: an index into SCRIPT.C's colours */
extern char borders[3][6];
extern unsigned helpwindow, statuswindow, notewindow;
extern int notewidth;
#define NOTEINDENT 5		/* the indent of the lists of files */
extern int newreadlist, newwritelist;	/* the next note begins a new list (RULES.C) */
extern char diskdrive, destdrive;
extern struct rules *currentrule;	/* the rule that is being done */
extern int currentpass;		/* its pass */
extern char output[];
extern char *textlines[];
extern char trailing[];
extern char diskline[];
extern jmp_buf quit;
void	note_read(char *text);
void	note_write(char *text);
void	note_close(void);
void	insertsource(char *disk);
void	insertdest(char *disk);
void	closenote(void);
int	leave(int key, int unused, int unused2);
/* match: without parameters, as RULES.C leaves out the last (unused) one */
int	message(), submenu(), hidemenu();
int	assign(int key, struct setting *setting, struct text *text);

/* ---- ASK.C ---- */

/* getkey()'s keys; those that send two bytes are the second + 80h */
#define KEY_HOME_CTRL	1	/* Ctrl-A: the start of the text */
#define KEY_CTRLC	3
#define KEY_RIGHT_CTRL	4	/* Ctrl-D */
#define KEY_END_CTRL	6	/* Ctrl-F: the end */
#define KEY_DELETE_CTRL	7	/* Ctrl-G */
#define KEY_BACKSPACE	8
#define KEY_TAB		9
#define KEY_ENTER	13
#define KEY_RESTORE	18	/* Ctrl-R: the text as it was */
#define KEY_LEFT_CTRL	19	/* Ctrl-S */
#define KEY_CLEAR	25	/* Ctrl-Y */
#define KEY_ESC		27
#define KEY_BACKTAB	143
#define KEY_F1		187
#define KEY_F9		195
#define KEY_HOME	199
#define KEY_UP		200
#define KEY_LEFT	203
#define KEY_RIGHT	205
#define KEY_END		207
#define KEY_DOWN	208
#define KEY_DELETE	211

extern int aborting, hardguard, hardrethrow;
int	ask(char *hardquestion, char *name, char *failkeys, char *okkeys, char *abortkeys);
void	sethard(void);
void	resethard(void);
int	nextkey(void);
int	getkey(void);

/* ---- EDIT.C ---- */

int	editline(char *text, int width, int max, int *position, int *left, int *fresh, int change);

/* ---- RULES.C ---- */

int	istrue(struct condition *condition);
int	checked(struct check *check);
int	install(struct rules *rules);

/* ---- MAKEPATH.C ---- */

int	makepath(char *path);

/* ---- SEARCH.C ---- */

extern char *filedta;
extern char foundpath[];
char	*nextfile(void);
void	restartfiles(void);
int	haslabel(char *label);
int	matches(char *pattern, char *name);

/* ---- COPY.C ---- */

int	copyfile(char *from, char *to, int part);
void	forgetfiles(void);
int	copyhooks(void (*reading)(char *), void (*writing)(char *));

/* ---- CATCHOUT.ASM ---- */

void	far catchoutput(void (far _loadds *function)(char far *text, int length));
void	far releaseoutput(void);

/* ---- TEXT.C ---- */

#define KEYBOARD_STATUS	1	/* keywaiting(): is there a key? */
char	*filepart(char *path);
char	*gettext(struct text *text);
char	*maketext(struct text *text, char aspath);
char	*fullpath(char *path);
void	*getmem(unsigned size);
int	keywaiting(int function);
/* match: without parameters; the callers pass a char */
long	diskfree();
unsigned diskclusters();
/* the numbers of clusters that tell the kinds of floppy disks apart; 1.2 MB is what none of them fits */
#define CLUSTERS_360	354
#define CLUSTERS_720	713
#define CLUSTERS_1440	2847

/* ---- PATCHCFG.C ---- */

int	patchcfg(char *file, char *includedir, char *libdir);
