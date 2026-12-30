/* PARSER.C: the parser: the tables of the grammar, and the functions that work on them, which know
 * nothing of TEMC's language but its Ctrl-Z at the end. The tables are an LALR(1) parser
 * generator's work; not yacc's, whose tables look different. The names and texts of the symbols
 * are the original's, and the rules follow from the tables.
 *
 * The grammar, with the number of each rule. Those with a name after them have an action, in
 * ACTIONS.C:
 *
 *	 0	Goal: Script <eof>
 *	 1	Script: ScriptName ScriptItems			actGoal
 *	 2,3	ScriptName: empty | SCRIPT <identifier> ;
 *	 4,5	ScriptItems: empty | ScriptItems ScriptItem
 *	 6	ScriptItem: KeyAssignment			actAssign
 *	 7		| MacroDefinition
 *	 8	KeyAssignment: KeySequence : Command ;
 *	 9	KeySequence: KeySpecifier			actFirstKey
 *	10		| KeySequence + KeySpecifier		actNextKey
 *	11		| KeySequence + ^ KeySpecifier		actNextCtrl
 *	12		| KeySequence + @ KeySpecifier		actNextAt
 *	13	KeySpecifier: Key				actPlain
 *	14		| KeyModifier Key
 *	15-18	Key: <number> | <identifier> | OtherKeys | END
 *	19-45	OtherKeys: one of  ` ~ ! @ # $ ^ % & * ( ) } { [ ] | \ : ; ' < > , . ? /
 *	46	KeyModifier: CTRL -				actCtrl
 *	47		| ALT -					actAlt
 *	48		| SHIFT -				actShift
 *	49	Command: BEGIN CommandList OptSemicolon END
 *	50		| MacroCommand
 *	51,52	CommandList: Command | CommandList ; Command
 *	53	MacroCommand: CommandName			actCommand
 *	54		| CommandName ( ParamList )		actCommandArgs
 *	55	CommandName: <identifier>			actName
 *	56,57	ParamList: Param | ParamList , Param
 *	58	Param: <number>					actNumber
 *	59		| <string>				actString
 *	60	MacroDefinition: MACRO CommandName CommandList OptSemicolon END ;	actMacro
 *	61,62	OptSemicolon: empty | ;
 *
 * bug: OtherKeys has no - = + or ". keyCode() has the codes of Alt-- and Alt-=, but a script cannot
 * give those keys. It has ' and ` ~ # $ too, but scan() takes ' as the start of a
 * string, and skips the others as unknown.
 *
 * The parser does not do an action at once. A reduction goes into pendingSteps, and the actions of
 * those come when the next token has been shifted without error, so that a repair can go back to
 * the last shift. While they run, acceptedStart and acceptedUpTo are the token before that one.
 *
 * After an error, recover() tries every token that could stand here, in front of the wrong one
 * and in its place, and also leaving the wrong one out, and takes the repair with which the
 * parser gets furthest. */
/* opts: -mc -N -d -K -O -Z -G -y */
/* opts101: -mc -d -K -O -Z -G */
#include <stdio.h>
#include <stdlib.h>
#ifndef TC101	/* match: without it, memcpy() gets its count as a long, as it is written here */
#include <string.h>
#endif
#include "TEMC.H"

#ifdef TC101
#define NTERMINALS 42
#else
#define NTERMINALS 43
#endif
#define NHASH (4 * NTERMINALS)
#define STACKSIZE 200

#ifdef TC101
/* match: names for the order of 1.01's data; see TEMC.H */
#define stackTop	stackHere
#define savedLineNumber	firstLineNo
#define hashSlot	symbolSlot
#define state	presentState
#define thisToken	terminalCode
#define possible	legalTokens
#define savedAcceptEnd	keptAcceptEnd
#define errorState	errorStateNo
#define savedAccStart	prevGoodFrom
#define maxStackTop	upperMaximum
#define earlierStates	statesBelow
#define savedUnusedInt	previousSwitch
#define reportingOn	parsingForReal
#define savedLineStart	backupLineText
#define indexByHash	terminalIndex
#define terminalScores	insertProgress
#endif

/* a reduction whose action is still to be done, and what it wrote over on the stack */
typedef struct {
	int state;
	int rule;
} PENDING;

int lookupTerminal(int dflt);
int lookupPrefix(int dflt);

/* The terminals. The words among them are also what lookupTerminal() finds. */
char *terminalNames[NTERMINALS] = {
	"<error>", "<identifier>", "<operator>", "<punctuator>", "<number>", "<string>",
	"<eof>", "SCRIPT", ";", ":", "+", "^",
#ifndef TC101
	"@",
#endif
	"END", "`", "~", "!", "#", "$", "%",
	"&", "*", "(", ")", "}", "{", "[", "]", "|", "\\", "'", "<", ">", ",", ".", "?",
	"/", "CTRL", "-", "ALT", "SHIFT", "BEGIN", "MACRO"
};

/* For a kind of token, which function finds its terminal: names must match as a whole, operators
 * and punctuators can match with their first characters. */
int (*lookups[])(int) = { lookupTerminal, lookupPrefix };

/* index in lookups for each T_ kind; -1: the kind is itself the terminal */
int terminalLookup[] = { -1, 0, 1, 1, -1, -1, -1 };

/* for showReduction() */
char *nonterminalNames[] = {
	"Goal", "Script", "ScriptName", "ScriptItems", "ScriptItem", "KeyAssignment",
	"KeySequence", "KeySpecifier", "Key", "OtherKeys", "KeyModifier", "Command",
	"CommandList", "MacroCommand", "CommandName", "ParamList", "Param",
	"MacroDefinition", "OptSemicolon"
};

/* The states. From state s, a shift goes to one of shiftTo[shiftStart[s]] up to
 * shiftTo[shiftStart[s + 1] - 1]: the one whose stateSymbol is the token. After a reduction,
 * gotoStart and gotoTo are used in the same way with the nonterminal. */
#ifdef TC101
#include "GRAM101.H"
#else
int shiftStart[] = {
	0, 1, 2, 3, 3, 4, 4, 38, 38, 39, 39, 39, 39, 40, 41, 42, 42, 42, 42, 42, 42, 42,
	42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42, 42,
	42, 42, 42, 42, 44, 44, 44, 74, 74, 74, 76, 76, 76, 76, 78, 111, 111, 113, 114,
	114, 114, 115, 116, 149, 182, 182, 183, 185, 186, 188, 188, 188, 188, 189, 189,
	190, 190, 190, 192, 192, 192, 192, 192, 194, 194
};

int shiftTo[] = {
	1, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25,
	26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 50, 52, 53, 54,
	55, 56, 9, 10, 11, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30,
	31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 58, 50, 58, 50, 64, 65, 9, 10, 11, 12,
	13, 14, 15, 16, 17, 19, 20, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34,
	35, 36, 37, 38, 39, 40, 41, 58, 50, 68, 70, 71, 9, 10, 11, 12, 13, 14, 15, 16, 17,
	18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37,
	38, 39, 40, 41, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25,
	26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 68, 58, 50, 76,
	77, 78, 81, 82, 83, 84, 77, 78
};

/* the symbol that leads to each state: a terminal, or minus a nonterminal */
int stateSymbol[] = {
	-1, 7, -1, -2, 1, 6, -3, 8, 42, 4, 1, 13, 37, 39, 40, 14, 15, 16, 12, 17, 18, 11,
	19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 9, 8, 30, 31, 32, 33, 34, 35, 36, -4,
	-5, -17, -6, -7, -8, -10, -9, 1, -14, 38, 38, 38, 9, 10, -8, 41, -12, -11, -13,
	-14, -11, 11, 12, -7, -12, 8, -18, 22, 8, -7, -7, -18, -11, 13, 4, 5, -15, -16,
	13, 8, 23, 33, -16
};

int gotoStart[] = {
	0, 2, 2, 2, 3, 3, 3, 11, 11, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12,
	12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12,
	12, 12, 12, 12, 12, 12, 12, 14, 14, 14, 18, 18, 18, 18, 21, 25, 25, 29, 30, 30,
	30, 30, 30, 34, 38, 38, 39, 42, 42, 44, 44, 44, 44, 44, 44, 44, 44, 44, 44, 44,
	44, 44, 44, 45, 45
};

int gotoTo[] = {
	2, 3, 6, 42, 43, 44, 45, 46, 47, 48, 49, 51, 57, 49, 59, 60, 61, 62, 63, 61, 62,
	66, 47, 48, 49, 67, 60, 61, 62, 69, 72, 47, 48, 49, 73, 47, 48, 49, 74, 75, 61,
	62, 79, 80, 85
};

/* the rule to reduce by in each state, or -1; 0 is the end */
int reduceRule[] = {
	2, -1, -1, 4, -1, 0, 1, 3, -1, 15, 16, 18, -1, -1, -1, 19, 20, 21, 22, 23, 24, 25,
	26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 5,
	6, 7, -1, 9, 13, -1, 17, 55, -1, 46, 47, 48, -1, -1, 14, -1, 61, 51, 50, 53, -1,
	25, 22, 10, 61, 62, -1, -1, 8, 11, 12, -1, 52, -1, 58, 59, -1, 56, 49, 60, 54, -1,
	57
};

/* for each rule, the number of symbols on its right side */
char ruleLength[] = {
	2, 2, 0, 3, 0, 2, 1, 1, 4, 1, 3, 4, 4, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1,
	1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 4, 1, 1, 3, 1,
	4, 1, 1, 3, 1, 1, 6, 0, 1
};

/* and the nonterminal on its left */
int ruleSymbol[] = {
	0, 1, 2, 2, 3, 3, 4, 4, 5, 6, 6, 6, 6, 7, 7, 8, 8, 8, 8, 9, 9, 9, 9, 9, 9, 9, 9,
	9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 10, 10, 10, 11, 11, 12,
	12, 13, 13, 14, 15, 15, 16, 16, 17, 18, 18
};

char *(*actions[])(void) = {
	actGoal, actAssign, actFirstKey, actNextKey, actNextCtrl, actNextAt, actPlain,
	actCtrl, actAlt, actShift, actCommand, actCommandArgs, actName, actNumber,
	actString, actMacro
};

/* index in actions for each rule, or -1 */
int ruleAction[] = {
	-1, 0, -1, -1, -1, -1, 1, -1, -1, 2, 3, 4, 5, 6, -1, -1, -1, -1, -1, -1, -1, -1,
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
	-1, -1, -1, -1, 7, 8, 9, -1, -1, -1, -1, 10, 11, 12, -1, -1, 13, 14, 15, -1, -1
};
#endif

/* the line of the last message */
int errorLine = -1;

/* match: BCC places these by a hash of the name, so the names keep the order of the
 * original's data. savedUnusedInt and savedAcceptEnd have the same hash, and then the order here
 * counts. */
int earlierStates[STACKSIZE];		/* the stack: the states below the present one */
PENDING pendingSteps[STACKSIZE];	/* the reductions since the last shift, from [1] */
int savedNumbers[STACKSIZE];		/* saveStack()'s copy of earlierStates */
int terminalScores[NTERMINALS];		/* how far each terminal gets; see tryTokens() */
char *savedTokenPos, *savedAccStart;	/* saveScanner()'s copies */
int savedLineNumber, savedUnusedInt;
char *savedAcceptEnd, *savedLineStart, *savedCurrentEnd;
int errorState;				/* the state to repair an error in */
int indexByHash[NHASH];			/* terminal of each hash value, or -1 */
int possible[NTERMINALS];		/* 1 for the terminals that can stand here */
int errorsReported;
int state;				/* the present state */
int goalSymbol;				/* the nonterminal of the rule, as in stateSymbol */
int thisToken;
int *stackTop;
PENDING *lastStep;			/* the last of pendingSteps */
int reportingOn;			/* 0 while a repair is tried: no messages, no actions */
unsigned hashSlot;
int *savedTop;
int ruleNumber;
int *maxStackTop;
#ifdef TC101
int unusedCount;			/* not used */
#endif

void initParser(void);
void readToken(void);
int shift(void);
int reduce(void);
int recover(void);
void tryTokens(char *next, int bonus, int *best, int *bestScore);
void tryDelete(char *next, int bonus, int *score);
int parseAhead(void);
void saveScanner(void);
void restoreScanner(void);
void saveStack(void);
void restoreStack(void);
void addExpected(int from, int *set);
void showReduction(void);
void report(char *kind, char *msg, char *start, char *end);
void stackOverflow(void);

/* Parses the script, with its actions. Returns the number of errors, or minus that if it gave up
 * at one that it could not repair.
 * match: with loops in place of the gotos, here and in readToken(), parseAhead() and
 * lookupPrefix(), BCC makes other code. */
int parse(void)
{
	initParser();
read:
	readToken();
shift:
	if (shift())
		goto read;
	if (reduce())
		goto shift;
	if (ruleNumber == 0)
		return errorsReported;
	if (recover())
		goto shift;
	return -errorsReported;
}

/* Sets up the stack, and the hash table of the terminals. */
void initParser(void)
{
	int i;

	state = 0;
	reportingOn = 1;
	errorsReported = 0;
	lastStep = pendingSteps;
	stackTop = earlierStates;
	maxStackTop = stackTop + STACKSIZE - 2;
	savedCurrentEnd = tokenEndPos;
	for (i = 0; i < NHASH; i++)
		indexByHash[i] = -1;
	for (i = 0; i < NTERMINALS; i++) {
		tokenPos = terminalNames[i];
		tokenEndPos = tokenPos + strlen(tokenPos);
		lookupTerminal(i);
		indexByHash[hashSlot] = i;
	}
	tokenEndPos = savedCurrentEnd;
}

/* Reads a token, and puts its terminal in thisToken. Reports tokens that are wrong in
 * themselves; an unknown one is skipped, and any other counts as a good one of its kind. */
void readToken(void)
{
again:
	if ((thisToken = scan()) <= 0) {
		if (thisToken == T_UNKNOWN) {
			if (reportingOn) {
				errorsReported++;
				error("Unexpected token '%s'.", tokenPos, tokenEndPos);
			}
			goto again;
		}
		if (reportingOn) {
			errorsReported++;
			if (thisToken == T_OPENCOMMENT)
				error("Unexpected end of file.", NULL, NULL);
			else if (thisToken == T_OPENSTRING)
				error("Unterminated string literal.", NULL, NULL);
			else
				error("Invalid symbol '%s'", tokenPos, tokenEndPos);
		}
		thisToken = -thisToken;
	}
	if (terminalLookup[thisToken] >= 0)
		thisToken = (*lookups[terminalLookup[thisToken]])(thisToken);
}

/* Shifts thisToken, if it can stand here: does the actions of the reductions before it, and goes to
 * the next state. Returns 0 if it cannot. */
int shift(void)
{
	int i;
	char *msg;
	PENDING *p;

	for (i = shiftStart[state]; i < shiftStart[state + 1]; i++) {
		if (stateSymbol[shiftTo[i]] == thisToken) {
			if (reportingOn) {
				p = pendingSteps;
				while (p < lastStep) {
					p++;
					ruleNumber = p->rule;
					if (ruleAction[ruleNumber] >= 0) {
						msg = (*actions[ruleAction[ruleNumber]])();
						if (msg != NULL) {
							errorsReported++;
							error(msg, acceptedStart, acceptedUpTo);
						}
					}
				}
			}
			acceptedStart = tokenPos;
			acceptedUpTo = tokenEndPos;
			lastStep = pendingSteps;
			if (stackTop == maxStackTop)
				stackOverflow();
			*++stackTop = state;
			state = shiftTo[i];
			return 1;
		}
	}
	return 0;
}

/* Reduces by the rule of the present state. Returns 0 if it has none; also at the end of
 * the script, with 0 in ruleNumber. */
int reduce(void)
{
	int i;

	if ((ruleNumber = reduceRule[state]) <= 0)
		return 0;
	if (stackTop++ == maxStackTop)
		stackOverflow();
	lastStep++;
	lastStep->state = *stackTop;
	lastStep->rule = ruleNumber;
	*stackTop = state;
	goalSymbol = -ruleSymbol[ruleNumber];
	stackTop -= ruleLength[ruleNumber];
	state = *stackTop;
	for (i = gotoStart[state]; ; i++) {
		if (stateSymbol[gotoTo[i]] == goalSymbol) {
			state = gotoTo[i];
			return 1;
		}
	}
}

/* Repairs an error: puts a token in, replaces the wrong one or leaves it out, whichever lets the
 * parser go on for longest, and reports it. Of equally good repairs, leaving out comes before
 * replacing, and replacing before putting in. Returns 0 if there is nothing to do, as at the
 * end of the script. */
int recover(void)
{
	int insertToken, replaceToken;
	int insertScore, replaceScore, deleteScore;
	int best;
	int ok = 0;

	errorsReported++;
	saveScanner();
	saveStack();
	state = errorState;
	insertScore = replaceScore = deleteScore = -1;
	tryTokens(savedTokenPos, -1, &insertToken, &insertScore);
	if (*savedTokenPos != CTRL_Z) {
		tryTokens(savedCurrentEnd, 0, &replaceToken, &replaceScore);
		tryDelete(savedCurrentEnd, 1, &deleteScore);
	}
	restoreStack();
	restoreScanner();
	if (*savedTokenPos == CTRL_Z && insertScore < 1) {
		error("Unexpected end of file.", tokenPos, NULL);
	} else {
		if (insertScore == replaceScore)
			insertScore = -1;
		if (insertScore == deleteScore)
			insertScore = -1;
		if (replaceScore == deleteScore)
			replaceScore = -1;
		best = insertScore;
		if (replaceScore > best)
			best = replaceScore;
		if (deleteScore > best)
			best = deleteScore;
		if (insertScore == best) {
			thisToken = insertToken;
			tokenEndPos = savedTokenPos;
			error("Expected '%s'.", terminalNames[thisToken], NULL);
		} else if (replaceScore == best) {
			thisToken = replaceToken;
			tokenEndPos = savedCurrentEnd;
			error("Expected '%s'.", terminalNames[thisToken], NULL);
		} else if (deleteScore == best) {
			tokenEndPos = savedCurrentEnd;
			error("Unexpected '%s'.", tokenPos, tokenEndPos);
			readToken();
		} else
			goto done;
		ok = 1;
	}
done:
	return ok;
}

/* Tries each possible token in front of the text at next. Returns the best one, and its score: the
 * number of tokens that then parse, plus bonus. The first of equally good ones wins; if none is
 * above 0, that is terminal 0, <error>. */
void tryTokens(char *next, int bonus, int *best, int *bestScore)
{
	int i, max;
	int leader;

	memset(terminalScores, 0, sizeof terminalScores);
	for (i = 0; i < NTERMINALS; i++) {
		if (possible[i] == 1) {
			thisToken = i;
			tokenEndPos = next;
			terminalScores[i] = parseAhead() + bonus;
			restoreStack();
		}
	}
	max = -1;
	for (i = 0; i < NTERMINALS; i++) {
		if (terminalScores[i] > max)
			max = terminalScores[leader = i];
		else if (terminalScores[i] == max) {
			if (possible[i] < possible[leader])
				leader = i;
		}
	}
	*best = leader;
	*bestScore = max;
}

/* The same for leaving the wrong token out: reads on at next. */
void tryDelete(char *next, int bonus, int *score)
{
	tokenEndPos = next;
	readToken();
	*score = parseAhead() + bonus;
	restoreStack();
}

/* Parses with thisToken and what follows, up to tokensAhead tokens. Returns how many it got past;
 * the end of the script counts as one. */
int parseAhead(void)
{
	int n = 0;

	tokenPos = NULL;
next:
	if (!shift()) {
		if (reduce())
			goto next;
		if (ruleNumber == 0)
			return n + 1;
		else
			return n;
	}
	readToken();
	if (++n < tokensAhead)
		goto next;
	return n;
}

/* Keeps the scanner's place while repairs are tried, and turns messages and actions off. */
void saveScanner(void)
{
	savedTokenPos = tokenPos;
	savedCurrentEnd = tokenEndPos;
	savedLineNumber = lineNo;
	savedLineStart = thisLine;
	savedUnusedInt = unusedSetting;
	savedAccStart = acceptedStart;
	savedAcceptEnd = acceptedUpTo;
	unusedSetting = 0;
	reportingOn = 0;
}

/* Goes back to it. Does not set tokenEndPos: recover() does that, as the repair needs it. */
void restoreScanner(void)
{
	lastStep = pendingSteps;
	tokenPos = savedTokenPos;
	lineNo = savedLineNumber;
	thisLine = savedLineStart;
	unusedSetting = savedUnusedInt;
	acceptedStart = savedAccStart;
	acceptedUpTo = savedAcceptEnd;
	reportingOn = 1;
}

/* Undoes the reductions since the last shift, collects the tokens that can stand here in possible, and
 * keeps the state and the stack for restoreStack(). */
void saveStack(void)
{
	PENDING *p;

	savedTop = stackTop;
	errorState = state;
	memset(possible, 0, sizeof possible);
	addExpected(state, possible);
	if (lastStep > pendingSteps) {
		stackTop++;
		for (p = lastStep; p > pendingSteps; p--) {
			stackTop += ruleLength[p->rule] - 1;
			addExpected(errorState = *stackTop, possible);
			*stackTop = p->state;
		}
		stackTop--;
		savedTop = stackTop;
	}
	memcpy(savedNumbers, earlierStates, (stackTop - earlierStates + 1) * sizeof(int));
}

/* Goes back to the state and the stack that saveStack() kept. */
void restoreStack(void)
{
	state = errorState;
	stackTop = savedTop;
	memcpy(earlierStates, savedNumbers, (stackTop - earlierStates + 1) * sizeof(int));
}

/* Adds the tokens that can be shifted in state from to set. */
void addExpected(int from, int *set)
{
	int i;

	for (i = shiftStart[from]; i < shiftStart[from + 1]; i++)
		set[stateSymbol[shiftTo[i]]] = 1;
}

/* Prints the state and the rule of a reduction. Nothing calls it: a trace for debugging. */
void showReduction(void)
{
	int *p;
	int symbol;

	printf("     %4d  %s <= ", state, nonterminalNames[ruleSymbol[ruleNumber]]);
	for (p = stackTop - ruleLength[ruleNumber] + 1; p <= stackTop; p++) {
		if ((symbol = stateSymbol[*p]) < 0)
			printf("%s ", nonterminalNames[-symbol]);
		else
			printf("%s ", terminalNames[symbol]);
	}
	printf("\n");
}

/* Reports and counts a warning. */
void warning(char *msg)
{
	warnings++;
	report("Warning", msg, NULL, NULL);
}

/* Reports an error; the caller counts it. A %s in msg is the text from start to end. */
void error(char *msg, char *start, char *end)
{
	report("Error", msg, start, end);
}

/* Prints a message with the script's name and the line. With end, the text from start ends there;
 * without, at its zero byte.
 * bug: text has 160 bytes, whatever the length of the token. A string of 170 characters in the wrong
 * place overruns it, and the program hangs. */
void report(char *kind, char *msg, char *start, char *end)
{
#ifdef TC101
	int unused = 0;
	char text[160];
	char c;
#else
	char c;
	char text[160];
#endif

	errorLine = lineNo;
	if (end != NULL) {
		if (*start != CTRL_Z) {
			c = *end;
			*end = 0;
		} else {
			start = "<eof>";
			end = NULL;
		}
	}
	text[sprintf(text, msg, start)] = 0;
	printf("%s %s %d: %s\n", kind, scriptPath, errorLine, text);
	if (end != NULL)
		*end = c;
}

/* Looks the token up in terminalNames, whatever its case. Returns its number, or dflt; leaves the
 * place in the hash table in hashSlot. */
int lookupTerminal(int dflt)
{
	char *p;
	char c;
	int i;

	c = *tokenEndPos;
	*tokenEndPos = 0;
	p = tokenPos;
#ifdef TC101
	hashSlot = *p++ | 0x20;
	while (p < tokenEndPos)
		hashSlot += *p++ | 0x20;
#else
	hashSlot = *p | 0x20;
	while (++p < tokenEndPos)
		hashSlot += *p | 0x20;
#endif
	for (hashSlot %= NHASH; (i = indexByHash[hashSlot]) != -1; hashSlot = (hashSlot + 1) % NHASH) {
		if (stricmp(tokenPos, terminalNames[i]) == 0) {
			*tokenEndPos = c;
			return i;
		}
	}
	*tokenEndPos = c;
	return dflt;
}

/* Looks the token up, and then without its last character, and so on. Leaves tokenEndPos after the
 * part that was found, so the scanner goes on there. Returns dflt if no part is a terminal. */
int lookupPrefix(int dflt)
{
	int i;
	char *end;

	end = tokenEndPos;
shorter:
	if ((i = lookupTerminal(-1)) != -1)
		return i;
	if (--tokenEndPos > tokenPos)
		goto shorter;
	tokenEndPos = end;
	return dflt;
}

/* Gives up when blocks are nested too deeply. */
void stackOverflow(void)
{
	printf("Parser Stack Overflow.\n");
	exit(1);
}
