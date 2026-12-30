/* TEMC.H: what TEMC's modules share.
 *
 * Without a define, the source is Borland C++ 2.0's TEMC. With TC101 it is Turbo C++ 1.01's, and with
 * TC100 as well, 1.00's. In the comments, 1.0x means both, and so does 1.01 where 1.00 is not named. */

#define CTRL_Z 0x1A		/* closes the text of the script */

/* what scan() returns: the kind of the token, which is also the number of the terminal in
 * terminalNames[], or minus the terminal for a token with an error in it */
#define T_UNKNOWN	0
#define T_NAME		1
#define T_OPERATOR	2
#define T_PUNCTUATOR	3
#define T_NUMBER	4
#define T_STRING	5
#define T_EOF		6
#define T_BADNUMBER	(-T_NUMBER)
#define T_OPENSTRING	(-T_STRING)
#define T_OPENCOMMENT	(-T_EOF)

#ifdef TC101
/* match: Turbo C 2.01 places variables by another hash of the name than BCC 2.0 does. These names
 * give the order of the data in Turbo C++ 1.0x's TEMC; the names in the source give 2.0's.
 * PARSER.C and ACTIONS.C have such names for their own variables. */
#define acceptedUpTo	shiftedToLimit
#define acceptedStart	previousPosition
#define scriptPath	macroFile
#define unusedSetting	scanState
#define tokenEndPos	scanNext
#define configName	targetPath
#define lineNo		currentLine
#define thisLine	lineStart
#define charClass	characterClass
#define errorsReported	numberOfErrors
#endif

/* the scanner's place in the script (SCANNER.C) */
extern char *tokenPos, *tokenEndPos;		/* the token that was read last */
extern char *acceptedStart, *acceptedUpTo;	/* the last one that the parser has shifted */
extern char *thisLine;
extern int lineNo;
extern char *scriptPath;
extern int unusedSetting;	/* saved, cleared and restored, but never used */
extern int tokensAhead;		/* how many tokens a repair of an error is tried on */

extern int warnings, errorsReported;

int scan(void);
void initScanner(void);

int parse(void);
void error(char *msg, char *start, char *end);
void warning(char *msg);

int initActions(void);
void *allocate(int size);

/* what the parser does for a rule: see actions[] in PARSER.C. Each returns NULL, or a
 * message, which the parser then reports as an error. */
char *actGoal(void);
char *actAssign(void);
char *actFirstKey(void);
char *actNextKey(void);
char *actNextCtrl(void);
char *actNextAt(void);
char *actPlain(void);
char *actCtrl(void);
char *actAlt(void);
char *actShift(void);
char *actCommand(void);
char *actCommandArgs(void);
char *actName(void);
char *actNumber(void);
char *actString(void);
char *actMacro(void);
