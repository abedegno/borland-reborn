/* IMPDEF.H: what IMPDEF's files share. */

extern "C" {

/* DEMANGLE.C */
int unmangle(char *src, char *dest, unsigned maxlen, char *qualP, char *baseP, int doArgs);

/* ../../implib/src/ERRORS.C, IMPLIB's file */
void error(char *name, char *message, int line);
void ioerror(char *name);

}
