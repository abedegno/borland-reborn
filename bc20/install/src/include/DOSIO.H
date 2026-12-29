/* DOSIO.H: the installer's own file functions (FILEIO.C), and Ctrl-Break (BREAK.C). After an error they go back to
   the last guarded() */
int dosdelete(char far *name);
int dosrename(char far *to, char far *from);
int dosfind(char far *pattern, char next, int attributes);
int isfile(char far *name);
/* dosopen()'s modes */
#define OPEN_READ	0
#define OPEN_WRITE	1	/* creates the file when there is none */
#define OPEN_READWRITE	2	/* also creates it */
#define OPEN_CREATE	3	/* always a new, empty file */
int dosopen(char far *name, int mode);
int dosread(int handle, void far *buffer, unsigned count);
int doswrite(int handle, void far *buffer, unsigned count);
void dosclose(int handle);
/* where dosseek() counts from */
#define FROM_START	0
#define FROM_HERE	1
#define FROM_END	2
long dosseek(int handle, long offset, int from);
int makedir(char far *name);
int setdrive(char drive);
char getdrive(void);
int setdir(char far *path);
int getdir(char drive, char far *path);
void dossetdta(void far *dta);

void catchbreak(void);
void releasebreak(void);
