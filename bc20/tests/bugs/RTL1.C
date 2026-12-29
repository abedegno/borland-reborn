/* The library: small mistakes, each with a control beside it. "right" is what it should be. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <io.h>
#include <fcntl.h>
#include <sys\stat.h>
#include <errno.h>
#include <alloc.h>
#include <dos.h>

static char text[] = "ABCDEFGHIJ\nKLMNOP\n";

static void make(void)
{
    FILE *f = fopen("DATA.TXT", "w");
    fputs(text, f);
    fclose(f);
}

int main(int argc, char **argv)
{
    FILE *f, *g[30];
    int i, h, n;
    char *p;

    if (argc > 1) {
        printf("%d arguments:", argc - 1);
        for (i = 1; i < argc; i++) printf(" [%s]", argv[i]);
        printf("\n");
        return 0;
    }
    make();

    /* ftell after an error */
    f = fopen("DATA.TXT", "r");
    getc(f);
    printf("ftell: %ld (right: 1)", ftell(f));
    close(fileno(f));
    printf(", after the handle is closed %ld (right: -1)\n", ftell(f));

    /* fgetc of an unbuffered stream whose read fails */
    f = fopen("DATA.TXT", "r");
    setbuf(f, NULL);
    printf("fgetc, unbuffered: %d", fgetc(f));
    printf(" %d", fgetc(f));
    _BX = fileno(f);            /* closed behind the library's back, so that DOS gives an error */
    _AH = 0x3E;
    geninterrupt(0x21);
    i = read(fileno(f), &h, 1);
    printf(", when read gives %d: %d (right: -1)\n", i, fgetc(f));
    f = fopen("DATA.TXT", "r");
    close(fileno(f));
    printf("fgetc, buffered, after the handle is closed: %d (right: -1)\n", fgetc(f));

    /* fwrite to a stream whose write fails */
    for (i = 0; i < 2; i++) {
        f = fopen("OUT.TXT", i ? "wb" : "w");
        setbuf(f, NULL);
        close(fileno(f));
        n = fwrite("abc", 1, 3, f);
        printf("fwrite, unbuffered, %s, after the handle is closed: %d (right: 0)\n", i ? "binary" : "text", n);
    }

    /* isatty of a handle that is not open */
    errno = 0;
    _DX = 0;
    i = isatty(99);
    _DX = 0x80;
    n = isatty(99);
    printf("isatty(99): %d, and with another value in DX %d (right: 0 and 0), errno %d (right: %d)\n", i, n, errno, EBADF);

    /* open without a permission */
    unlink("NEW.TXT");
    errno = 0;
    h = open("NEW.TXT", O_CREAT | O_RDWR, 0);
    printf("open with permission 0: handle %d, errno %d, file %s\n", h, errno, access("NEW.TXT", 0) ? "not there" : "there");
    if (h >= 0) close(h);

    /* a product of more than 64 KB */
    p = calloc(16385u, 4);
    printf("calloc(16385, 4): %s\n", p ? "a block" : "NULL");

    /* streams until there are no more */
    for (n = 0; n < 30 && (g[n] = fdopen(1, "w")) != NULL; n++)
        ;
    printf("fdopen gave %d streams; the last is entry %d of %d\n", n, n ? (int) (g[n - 1] - _streams) : -1, FOPEN_MAX);
    return 0;
}
