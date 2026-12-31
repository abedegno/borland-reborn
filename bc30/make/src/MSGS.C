/* target: MSGS */
/* opts: -mc -O -Z -d -a -y */
/* MSGS.C: MAKE's messages, a file of data only: the other files push them by address. */
#include "MAKE.H"

char errsmsg[] = "*** %d errors during make ***\n";
char fatalmsg[] = "Fatal";
char errormsg[] = "Error";
char nohowmsg[] = "'%s' does not exist - don't know how to make it";
char execmsg[] = "Unable to execute command: %s";
char badarg[] = "Incorrect command line argument: %s";
char nomakemsg[] = "Unable to open makefile";
char nomemmsg[] = "Not enough memory";
char errdirmsg[] = "Error directive: %s";
char redirmsg[] = "Unable to redirect input or output";
char notermmsg[] = "No terminator specified for in-line file operator";
char circmsg[] = "Circular dependency exists in makefile";
char subsmsg[] = "Macro substitute text %s is too long";
char replmsg[] = "Macro replace text %s is too long";
char noparenmsg[] = "%s - ')' missing in macro invocation";
char inccyclemsg[] = "Cycle in include files: '%s'";
char toolongmsg[] = "Command arguments too long";
char ifeofmsg[] = "Unexpected end of file in conditional started at line %d";
char baddirmsg[] = "Unknown preprocessor statement";
char badincmsg[] = "Bad filename format in include statement";
char longnamemsg[] = "Filename too long";
char noendmsg[] = "No filename ending";
char noincmsg[] = "Unable to open include file '%s'";
char macrolongmsg[] = "Macro expansion too long";
char iflongmsg[] = "If statement too long";
char cmdlongmsg[] = "Command too long";
char rulelongmsg[] = "Rule line too long";
char badundefmsg[] = "Bad undef statement syntax";
char elsemsg[] = "Misplaced else statement";
char cmdsyntaxmsg[] = "Command syntax error";
char elifmsg[] = "Misplaced elif statement";
char endifmsg[] = "Misplaced endif statement";
char badcharmsg[] = "Illegal character in constant expression '%c'";
char syntaxmsg[] = "Expression syntax error in !if statement";
char octalmsg[] = "Illegal octal digit";
char charlongmsg[] = "Character constant too long";
char divzeromsg[] = "Division by zero";
char redefmsg[] = "Redefinition of target '%s'";
char badtransmsg[] = "Bad macro output translator";
char suffixesmsg[] = "Too many suffixes in .SUFFIXES list";
char bothcolonsmsg[] = "Use of : and :: dependents for target '%s'";
char ifdeflongmsg[] = "Ifdef statement too long";
char ifndeflongmsg[] = "Ifndef statement too long";
char nomatchmsg[] = " No match found for wildcard '%s'";
char noquotemsg[] = "No closing quote";
char stringopmsg[] = "String type not allowed with this operand";
char mixedmsg[] = "Int and string types compared";
char nocolonmsg[] = "Colon expected";
char keepmsg[] = "Only <<KEEP or <<NOKEEP";
char eofmsg[] = "Unexpected end of file";
char pathlistmsg[] = "Cannot have path list for target";
char rulepathsmsg[] = "Cannot have multiple paths for implicit rule";
char nomacromsg[] = "No macro before =";
