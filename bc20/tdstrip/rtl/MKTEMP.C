/* opts: -O -Z */
/* MKTEMP.C: mktemp() */
#include <io.h>
#include <string.h>

char *mktemp(char *template)	/* turns template's last six characters, XXXXXX, into a name no file has (AA.AAA to ZZ.ZZZ): template, or NULL */
{
	register char *p;
	int len, a, b, c, d, e;

	len = strlen(template);
	if (len >= 6) {
		p = template + len - 6;
		if (strcmp(p, "XXXXXX") == 0) {
			p[2] = '.';
			for (a = 'A'; a <= 'Z'; a++) {
				p[0] = a;
				for (b = 'A'; b <= 'Z'; b++) {
					p[1] = b;
					for (c = 'A'; c <= 'Z'; c++) {
						p[3] = c;
						for (d = 'A'; d <= 'Z'; d++) {
							p[4] = d;
							for (e = 'A'; e <= 'Z'; e++) {
								p[5] = e;
								if (access(template, 0777) == -1)	/* bug: this asks to write too, so the name of a read-only file counts as free */
									return template;
							}
						}
					}
				}
			}
		}
	}
	return NULL;
}
