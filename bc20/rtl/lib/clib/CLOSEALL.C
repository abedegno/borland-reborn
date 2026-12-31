/* opts: -O -Z */
/* CLOSEALL.C: fcloseall(), which closes every stream a program opened */
#include <stdio.h>
#include <io.h>

#ifdef BC30
#define FILES   _nfile
#else
#define FILES   FOPEN_MAX
#endif

/* closes all streams but the five standard ones; gives the number closed, or EOF */
int fcloseall(void)
{
    int i;
    FILE *fp;
    int closed;

    for (i = 5, fp = _streams + 5, closed = 0; i < FILES; fp++, i++)
        if (fp->fd >= 0) {
            if (fclose(fp)) closed = -9999;     /* stays below 0 whatever is added */
            else closed++;
        }
    return closed < 0 ? EOF : closed;
}
