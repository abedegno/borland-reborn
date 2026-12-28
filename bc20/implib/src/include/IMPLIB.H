/* IMPLIB.H: what IMPLIB's files share. */

/* a value of the .DEF file's grammar */
typedef union {
	int num;
	char *str;
	long attrs;
} YYSTYPE;

#define NOWORD	(-1)			/* no ordinal, or no size of parameters, was given */

/* READDLL.C */
void readdll(char *name);

/* DEFPARSE.C */
int yyparse(void);
extern int yychar, yynerrs;
extern YYSTYPE yyval, yylval;

/* DEFLEX.C */
int yylex(void);
extern FILE *yyin, *yyout;
extern int yylineno;

/* IMPLIB.C */
extern int libfile;
extern char nowarningsflag;
extern char dllmodule[], libpath[];
extern char *defpath;
extern long lib_size;
extern long code_attributes, dataattrs;
void yyerror(char *format, ...);
void yywarning(char *format, ...);
void setmodule(char *name);
void setmodulepath(char *path);
void addimport(char *name, int ordinal, int words);

/* LIBDICT.C */
int initsymbols(int max);
int addsymbol(char *name, int page);
int writedict(int file);

/* ERRORS.C */
void warning(char *name, char *message, int line);
void error(char *name, char *message, int line);
void ioerror(char *name);

/* ARGS.C */
int yywrap(void);
void readdefs(int first, char **names);
void readdlls(int first, char **names);
