/* WINMAN.H: the window manager (WINMAN.ASM). A window is known by the number wopen() returns. Columns and
   rows count from 1; 0 is where the cursor is */
#define WIN_ERROR	0xffff		/* wopen() failed */

/* border */
#define BORDER_NONE	0
#define BORDER_SINGLE	1
#define BORDER_DOUBLE	2

/* flags of wputat() and wsetflags() */
#define WF_NEWLINE	1	/* go to the next line afterwards */
#define WF_KEEPCURSOR	2	/* leave the cursor where it was */

/* the shapes of the cursor */
#define CURSOR_OFF	0
#define CURSOR_LINE	1
#define CURSOR_BLOCK	2

/* the display as videoinfo() finds it */
struct videoinfo {
	int	kind;		/* VIDEO_... */
	int	screen;
	int	kind2, screen2;	/* the same of a second display */
	char	biosdata[144];	/* the BIOS's data from 40:0 */
	unsigned segment;	/* of the screen's memory */
	char	mode;
	char	rows;
	unsigned cursor;
	unsigned char colour;		/* 0 is black and white, 1 colour, 2 colour set to black and white */
	char	equipment;	/* the machine */
	char	snow;		/* not 0: wait for the retrace */
};

unsigned pascal wcurrent(void);
int	pascal wsetattr(int attribute, int now);
void	pascal wborder(int border, int attribute);
void	pascal wclear(void);
void	pascal wclose(void);
void	pascal wgoto(int column, int row);
int	pascal wcursorshape(int shape);
int	pascal wsetflags(int flags);
void	pascal wsetcursor(int shape);
void	pascal wshow(unsigned window);
void	pascal videoinfo(struct videoinfo *info);
int	pascal wtakeerror(void);
int	pascal werror(void);
void	pascal wselect(unsigned window);
void	pascal wtitle(char *title, int attribute);
unsigned pascal wopen(int left, int top, int right, int bottom, int border, int borderattr, int attribute, int shape, int save);
void	pascal whide(int hide);
void	pascal wend(int unload);
int	pascal winit(void *memory, unsigned size, int windows, void *borders, int border_size);
void	pascal wputs(char *text);
void	pascal wprint(int column, int row, char *text, int attribute);
void	pascal wputflags(int column, int row, char *text, int flags);
void	pascal wputat(int column, int row, char *text);
