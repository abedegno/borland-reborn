/* target: ovr149 */
/* opts: -mm -O -d -Y -Z */
/* TYPETEXT.C: a type as text, in the language of the current module */
#include "TD.H"
#include "E1.H"
#include "A2.H"
#include "E8.H"
#include "E3.H"
char *strcpy(char *to, char *from);

/* ---- names of the simple types */
typedef struct {
	int id;
	char *names[5];			/* one for each language */
} typeName;
typedef struct {
	int id;
	char *name;
} otherName;
typedef struct {			/* a type with this range has a name, any other is shown as a range */
	int id;
	long low, high;
} usualRange;
extern typeName typeNames[];		/* 528Dh, the last one has no names */
extern otherName otherNames[];		/* 5311h, the same */
extern usualRange usualRanges[7];	/* 5383h */

/* ---- the text grows from the inside out: joinTexts() puts more before and behind it. It lies in a local array of
   typeText(), with the space where it is put together behind it */
#define LONGEST_TYPE	128
#define DEEPEST_TYPE	16
extern char *typeSpare;			/* 9972h */
extern char *typeLine;			/* 9976h */
extern unsigned char typeLength;	/* 997Ah */

/* the name of the type T, which leads to no other */
static void near pascal nameOfType(register char *to, typeRecord far *t)
{
	int named;
	typeName *n;
	otherName *o;
	int column;
	usualRange *r;
	register int id;

	id = t->id;
	named = 0;
	column = language - 1;
	if (id == TID_NEAR386)
		id = TID_SLONG;
	else if (id == TID_FAR386)
		id = TID_PWORD;
	else if (id == TID_ENUM) {
		strcpy(to, enumText);
		to += 5;
	}
	if (t->name)
		nameText(t->name, to);
	else {
		r = usualRanges;
		for (r = usualRanges; r < usualRanges + 7; r++)
			if (r->id == id) {
				if (id == TID_TYPEDEF && t->to || r->low != RANGE(t)->low || r->high != RANGE(t)->high) {
					scalarTypeText(to, id == TID_TYPEDEF ? LOW(t) : RANGE(t)->low, t);
					strcat(to, dotsText);
					scalarTypeText(to + strlen(to), id == TID_TYPEDEF ? HIGH(t) : RANGE(t)->high, t);
					return;
				}
				break;
			}
	}
	for (n = typeNames; n->names[0]; n++)
		if (n->id == id) {
			strcpy(to, n->names[column]);
			named = 1;
		}
	if (!named)
		for (o = otherNames; o->name; o++)
			if (o->id == id) {
				strcpy(to, o->name);
				named = 1;
			}
	if (!named)
		if (id == TID_LABEL) {
			if (t->info)
				strcpy(to, farText);
			strcat(to, labelText);
		} else if (id != TID_ENUM && id != TID_TYPEDEF)
			strcpy(to, questionText);
	if (language == LANGUAGE_PASCAL)
		toCapitals(to);
}

/* a type of the CLASS with ID is not built on another one */
static int near pascal isLastType(register int class, register int id)
{
	return class == TC_INTEGER || class == TC_REAL || class == TC_CHOICE || class == TC_STRUCT || id == TID_LABEL
		|| class == TC_OTHER && id != TID_FILE || id == TID_PSTR;
}

/* make typeLine out of the texts given, of which it can be one. A 0 ends them */
static void near joinTexts(char *text, ...)
{
	int room = LONGEST_TYPE - typeLength - 1;
	register char *to = typeSpare;
	register char **next = &text;

	typeLength = 0;
	while (*next) {
		while (**next && typeLength < room) {
			*to++ = *(*next)++;
			typeLength++;
		}
		next++;
	}
	*to = 0;
	movmem(typeSpare, typeLine, typeLength + 1);
	typeSpare = typeLine + typeLength + 1;
}

/* the declaration of NAME (or 0) with TYPE, in TO: at most SIZE characters */
void far pascal typeText(int type, register char *to, char *name, register int size)
{
	char savedLength = typeLength;
	unsigned char convention;
	typeRecord far *t;
	char id;
	char isFunction = 0;
	char *savedLine = typeLine;
	int *end;
	int *next;
	int before = 0;			/* the id of the type around this one */
	int fullSize = size;
	char line[LONGEST_TYPE];
	int types[DEEPEST_TYPE];	/* from the outside in */

	*to = to[size] = 0;
	typeLine = line;
	if (!type || type == UNKNOWN_TYPE) {
		typeSpare = typeLine;
		strcpy(typeLine, typeUnknownText);
	} else {
		int page;

		page = holdPageOrMark();
		end = types;
		while (type && end < types + DEEPEST_TYPE) {
			int class;

			class = lookRecordType(type, &t);
			id = t->id;
			if (t->name && class != TC_STRUCT && (class != TC_CHOICE || language == LANGUAGE_PASCAL)) {
				nameText(t->name, to);
				strcat(to, blankText);
				break;
			}
			if (isLastType(class, id))
				break;
			*end = type;
			type = t->to;
			end++;
		}
		before = id;
		if (*to == 0) {
			switch (id) {
			case TID_PSTR:
				strcpy(to, stringText);
				if (t->info != 0xFF)
					sprintf(to + strlen(to), lengthFormat, t->info);
				break;
			case TID_STRUCT:
			case TID_UNION:
			case TID_BIG_STRUCT:
			case TID_BIG_UNION:
			case TID_CLASS:
				if (id == TID_CLASS && !isStructKeyword(t->to)) {
					if (language != LANGUAGE_PASCAL)
						strcpy(to, classText);
				} else if (language == LANGUAGE_ASM)
					strcpy(to, strucText);
				else if (language != LANGUAGE_PASCAL)
					strcpy(to, id == TID_STRUCT || id == TID_BIG_STRUCT || id == TID_CLASS ? structText : unionText);
				nameText(t->name, to + strlen(to));
				if (!*to && language == LANGUAGE_PASCAL)
					strcpy(to, id == TID_CLASS && !isStructKeyword(t->to) ? objectText : recordText);
				strcat(to, blankText);
				break;
			case TID_TEXT_FILE:
				strcpy(to, textFileText);
				break;
			default:
				nameOfType(to, t);
				strcat(to, blankText);
			}
			size -= strlen(to);
		}
		typeLength = 0;
		typeSpare = typeLine;
		if (language != LANGUAGE_PASCAL && name)
			strcpy(typeSpare, name);
		else
			*typeSpare = 0;
		typeLength = strlen(typeSpare);
		typeSpare += typeLength + 1;
		for (next = types; next < end; next++) {
			typeRecord far *t;
			unsigned count;
			char number[6];
			char *between;

			if ((t = typeNumbered(*next)) == 0)
				continue;
			switch (t->id) {
			case TID_FUNCTION:
			case TID_PROTOTYPE:
			case TID_SPECIAL:
				convention = t->info & CONVENTION;
				if (language == LANGUAGE_C || language == LANGUAGE_ASM || language == LANGUAGE_CPP) {
					if (before == TID_NEAR || before == TID_FAR || before == TID_TO_MEMBER || before == TID_SEG)
						joinTexts(openText, typeLine, closeText, 0);
					joinTexts(typeLine, callText, 0);
					switch (convention) {
					case NEAR_PASCAL:
					case FAR_PASCAL:
						joinTexts(pascalPrefix, typeLine, 0);
						if (convention == NEAR_PASCAL)
							break;
					case FAR_C:
						joinTexts(farText, typeLine, 0);
						break;
					case INTERRUPT:
						joinTexts(interruptText, typeLine, 0);
					}
				} else {
					if (convention == INTERRUPT)
						joinTexts(typeLine, interruptBehind, 0);
					else if (t->to == TYPE_VOID) {
						joinTexts(procedureText, name ? blankText : 0, name, 0);
						*to = 0;
					} else {
						if (name)
							joinTexts(blankText, name, 0);
						joinTexts(functionText, typeLine, spacedColon, 0);
					}
					isFunction = 1;
				}
				break;
			case TID_ARRAY:
				if ((before == TID_NEAR || before == TID_FAR || before == TID_SEG) && language != LANGUAGE_PASCAL)
					joinTexts(openText, typeLine, closeText, 0);
				number[0] = 0;
				if ((count = elementCount(t, typeSize(t->to))) > 0)
					sprintf(number, unsignedText, count);
				joinTexts(typeLine, openIndex, number, closeIndex, 0);
				break;
			case TID_PARRAY:
				typeText(INDEX_TYPE(t), scratch, 0, size);
				if (language == LANGUAGE_PASCAL)
					joinTexts(arrayText, openIndex, scratch, closeIndex, ofText, 0);
				else
					joinTexts(typeLine, arrayBehind, openIndex, scratch, closeIndex, ofText, 0);
				typeText(t->to, scratch, 0, size);
				joinTexts(typeLine, scratch, 0);
				next = end;
				*to = 0;
				break;
			case TID_NEAR:
			case TID_FAR:
			case TID_SEG:
				if (language == LANGUAGE_PASCAL) {
					if (t->to == TYPE_VOID) {
						next++;
						size += strlen(to);
						strcpy(to, pointerText);
						size -= strlen(to);
					} else if (t->info & TO_CHARACTERS) {
						next++;
						size += strlen(to);
						strcpy(to, pcharText);
						size -= strlen(to);
					} else {
						movmem(to, to + 1, strlen(to) + 1);
						*to = '^';
						size--;
					}
				} else {
					between = language == LANGUAGE_ASM ? ptrText : starText;
					if (t->id == TID_NEAR)
						joinTexts(between, typeLine, 0);
					else if (t->id == TID_SEG)
						joinTexts(segText, between, typeLine, 0);
					else if (t->info == HUGE_POINTER)
						joinTexts(hugeText, between, typeLine, 0);
					else
						joinTexts(farText, between, typeLine, 0);
				}
				break;
			case TID_TO_MEMBER:
				classNameTo(CLASS_OF(t), scratch);
				joinTexts(scratch, colonsText, starText, typeLine, 0);
				break;
			case TID_NEAR_REF:
			case TID_FAR_REF:
				if (t->id == TID_NEAR_REF)
					joinTexts(referenceText, typeLine, 0);
				else
					joinTexts(t->info == HUGE_POINTER ? hugeText : farText, referenceText, typeLine, 0);
				break;
			case TID_SET:
				joinTexts(typeLine, setText, to, 0);
				*to = 0;
				break;
			case TID_FILE:
				if (t->to == TYPE_VOID)
					between = 0;
				else {
					between = ofText;
					typeText(t->to, to, 0, size);
				}
				joinTexts(typeLine, fileText, between, to, 0);
				*to = 0;
			}
			before = t->id;
		}
		switchToPage(page);
	}
	if (language == LANGUAGE_PASCAL) {
		if (!isFunction) {
			joinTexts(!name || !*name ? noText : spacedColon, typeLine, 0);
			if (!name)
				name = noText;
			joinTexts(name, typeLine, to, 0);
		} else
			joinTexts(typeLine, to, 0);
		size = fullSize;
		*to = 0;
	}
	strncat(to, typeLine, size);
	/* bug: with an empty text this looks at the character before TO */
	if (to[(size = strlen(to)) - 1] == ' ')
		*(to + size - 1) = 0;
	typeLine = savedLine;
	typeLength = savedLength;
}
