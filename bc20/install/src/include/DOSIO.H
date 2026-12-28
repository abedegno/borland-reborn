/* DOSIO.H: the installer's own file functions (FILEIO.C) */
int dosdelete(char far *name);
int dosrename(char far *to, char far *from);
int dosfind(char far *pattern, char next, int attributes);
int isfile(char far *name);
/* dosopen()'s modes */
#define OPEN_READ	0
#define OPEN_WRITE	1
#define OPEN_CREATE	3
int dosopen(char far *name, int mode);
int dosread(int handle, void far *buffer, unsigned count);
int doswrite(int handle, void far *buffer, unsigned count);
void dosclose(int handle);
long dosseek(int handle, long offset, int from);
int makedir(char far *name);
int setdrive(char drive);
char getdrive(void);
int setdir(char far *path);
int getdir(char drive, char far *path);
void catchbreak(void);
void releasebreak(void);
void dossetdta(void far *dta);
