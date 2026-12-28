/* DOSCALLS.H: DOS's file functions (DOSCALLS.ASM), which first ask for the right disk when a computer with
   one floppy drive uses it as A: and B:. 0 or more is success, less than 0 the negative DOS error, unless
   noted */
int	pascal diskdelete(char far *name);			/* 1: failed */
int	pascal diskrename(char far *to, char far *from);	/* 1: failed */
void	pascal diskgetdta(void far * far *dta);
void	pascal disksetdta(void far *dta);
int	pascal disksetdrive(char drive);
char	pascal diskgetdrive(void);
int	pascal diskmedia(char drive);
int	pascal disksetdir(char far *path);
int	pascal diskgetdir(char drive, char far *path);
int	pascal diskfind(char far *pattern, char next, int attributes);
int	pascal diskisfile(char far *name);			/* 0: there is no such file, or it is a device */
int	pascal diskopen(char far *name, int mode);
void	pascal diskclose(int handle);
int	pascal diskread(int handle, void far *buffer, unsigned count);
int	pascal diskwrite(int handle, void far *buffer, unsigned count);
int	pascal diskmakedir(char far *path);			/* 1: failed */
long	pascal diskseek(int handle, long offset, int from);
