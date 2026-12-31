/* target: SKIP */
/* opts: -mc -O -Z -d -a -y */
/* SKIP.C: skipping parts of a makefile: the !if parts that are not taken, blanks, and the rest of a line */
#include "MAKE.H"

/* skips lines up to the end of an !if part: mode 2 stops at !else or a true !elif (done 0) at depth 0,
 * 1 at !else, 0 only at !endif */
void pascal skipif(int mode, int done)
{
	int line;
	register int depth;
	register int c;

	line = lineno - 1;
	depth = 0;
	do {
		do
			c = nextch();
		while (c == ' ');
		if (c == -1) {
			error(ifeofmsg, line);
			return;
		}
		if (c == '!') {
			c = parsedirective();
			if (dirtype == D_IF || dirtype == D_IFDEF || dirtype == D_IFNDEF)
				depth++;
			else if (dirtype == D_ENDIF)
				depth--;
			else if (dirtype == D_ELSE && depth == 0) {
				if (mode == 1)
					depth--;
				else if (mode == 2) {
					if (done == 0)
						depth--;
					else
						mode = 0;
				} else
					error(elsemsg);
			} else if (dirtype == D_ELIF && depth == 0) {
				if (mode != 2)
					error(elifmsg);
				else if (done == 0) {
					if (ifexpand(c) && ifexpr(expbuf))
						return;
					continue;
				}
			}
		}
		skipline(c);
	} while (depth >= 0);
}

int pascal skipblanks(register int c)	/* skips spaces from c on: the first other character */
{
	while (c == ' ')
		c = nextch();
	return c;
}

void pascal skiprest(register int c)	/* reads to the end of the line */
{
	while (c != -1 && c != '\n')
		c = nextch();
}
