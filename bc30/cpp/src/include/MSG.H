/* MSG.H: the numbers of the messages */
#ifndef MSG_H
#define MSG_H
#define MSG_REGISTER_ALLOCATION 0x01    /* Register allocation failure */
#define MSG_CANNOT_CREATE       0x02    /* Unable to create output file '%s' */
#define MSG_ERROR_DIRECTIVE     0x03    /* Error directive: %s */
#define MSG_BAD_INTRINSIC       0x04    /* Bad call of intrinsic function */
#define MSG_OUT_OF_MEMORY       0x06    /* Out of memory */
#define MSG_CANNOT_OPEN_INPUT   0x07    /* Unable to open input file '%s' */
#define MSG_WRITE_ERROR         0x08    /* Error writing output file */
#define MSG_TABLE_LIMIT         0x09    /* Compiler table limit exceeded */
#define MSG_CANNOT_OPEN         0x0A    /* Unable to open '%s' */
#define MSG_286_INSTRUCTIONS    0x0B    /* 286/287 instructions not enabled */
#define MSG_CANNOT_ADD_SUBTRACT 0x0C    /* Cannot add or subtract relocatable symbols */
#define MSG_BITFIELD_ADDRESS    0x0D    /* Illegal to take address of bit field */
#define MSG_MEMORY_REFERENCE    0x0E    /* Memory reference expected */
#define MSG_INVALID_COMBINATION 0x0F    /* Invalid combination of opcode and operands */
#define MSG_INVALID_REGISTER    0x10    /* Invalid register combination */
#define MSG_ASM_STACK_OVERFLOW  0x11    /* Inline assembly stack overflow */
#define MSG_ARRAY_NEEDS_ELEMENT 0x19    /* Array must have at least one element */
#define MSG_ARRAY_TOO_LARGE     0x1A    /* Array size too large */
#define MSG_ARRAY_OF_REFERENCES 0x1B    /* Array of references is not allowed */
#define MSG_CONST_MODIFIED      0x1C    /* Cannot modify a const object */
#define MSG_ASSIGNMENT_TO_THIS  0x1D    /* Assignment to 'this' not allowed, use X::operator new instead */
#define MSG_NOT_IN_MEMORY       0x1F    /* Must take address of a memory location */
#define MSG_BAD_DECLARATION_END 0x28    /* Declaration terminated incorrectly */
#define MSG_BAD_FILE_NAME       0x2F    /* Bad file name format in %s directive */
#define MSG_BAD_DIRECTIVE       0x30    /* Bad %s directive syntax */
#define MSG_MISPLACED_ELIF      0x32    /* Misplaced elif directive */
#define MSG_MISPLACED_ELSE      0x34    /* Misplaced else directive */
#define MSG_REAL_MISUSED        0x37    /* Illegal use of floating point */
#define MSG_INVALID_INDIRECTION 0x39    /* Invalid indirection */
#define MSG_ILLEGAL_INITIALIZATION 0x3A    /* Illegal initialization */
#define MSG_MEMBER_POINTER_MISUSED 0x3E    /* Illegal use of member pointer */
#define MSG_BAD_OPTION          0x41    /* Incorrect %s option: %s */
#define MSG_NAMES_ONLY_WITH_BODY 0x4A    /* Parameter names are used only with a function body */
#define MSG_POINTER_ADDITION    0x4B    /* Invalid pointer addition */
#define MSG_POINTER_SUBTRACTION 0x4C    /* Illegal pointer subtraction */
#define MSG_POINTER_MISUSED     0x4D    /* Illegal use of pointer */
#define MSG_NAME_WITH_QUALIFIER 0x4F    /* Identifier '%s' cannot have a type qualifier */
#define MSG_STORAGE_NOT_ALLOWED 0x51    /* Storage class '%s' is not allowed here */
#define MSG_INCOMPATIBLE_TYPES  0x52    /* Incompatible type conversion */
#define MSG_STRUCT_MISUSED      0x53    /* Illegal structure operation */
#define MSG_TYPE_NOT_ALLOWED    0x55    /* Not an allowed type */
#define MSG_TEMPLATE_MISUSED    0x54    /* Invalid use of template '%s' */
#define MSG_TYPEDEF_MISUSED     0x56    /* Improper use of typedef '%s' */
#define MSG_CHAR_CONSTANT_LENGTH 0x64    /* Character constant must be one or two characters long */
#define MSG_CANNOT_EXECUTE      0x66    /* Unable to execute command '%s' */
#define MSG_CONFLICTING_MODIFIERS 0x6A    /* Conflicting type modifiers */
#define MSG_NOT_A_PARAMETER     0x74    /* '%s' cannot start a parameter declaration */
#define MSG_DEFAULT_USES_LOCAL  0x79    /* Default expression may not use local variables */
#define MSG_DIVISION_ZERO       0x87    /* Division by zero */
#define MSG_TOO_MANY_STORAGE    0x8C    /* Too many storage classes in declaration */
#define MSG_TOO_MANY_TYPES      0x8D    /* Too many types in declaration */
#define MSG_EOF_IN_CONDITIONAL  0x94    /* Unexpected end of file in conditional started on line %d */
#define MSG_EXPRESSION_SYNTAX   0x95    /* Expression syntax */
#define MSG_TOO_FEW_PARAMETERS  0x98    /* Too few parameters in call */
#define MSG_TOO_FEW_PARAMETERS_TO 0x99  /* Too few parameters in call to '%s' */
#define MSG_ILLEGAL_EMIT_PARAMETER 0x8F /* Illegal parameter to __emit__ */
#define MSG_FILE_NOT_FOUND      0x9A    /* Could not find file '%s' */
#define MSG_FILE_NAME_TOO_LONG  0x9B    /* File name too long */
#define MSG_TOO_MUCH_GLOBAL_DATA 0x9F   /* Too much global data defined in file */
#define MSG_GROUP_OVERFLOWED    0xA1    /* Group overflowed maximum size: %s */
#define MSG_CANNOT_OPEN_INCLUDE 0xA5    /* Unable to open include file '%s' */
#define MSG_CANNOT_CREATE_LN    0xAB    /* Unable to create turboc.$ln */
#define MSG_EXTRA_PARAMETER     0xB4    /* Extra parameter in call */
#define MSG_TOO_MANY            0xB6    /* Too many error or warning messages */
#define MSG_MULTIPLE_DECLARATION 0xBC    /* Multiple declaration for '%s' */
#define MSG_COMMA_EXPECTED      0xC8    /* , expected */
#define MSG_COLON_EXPECTED      0xCB    /* No : following the ? */
#define MSG_DECLARATION_EXPECTED 0xCC    /* Declaration was expected */
#define MSG_NO_FILE_NAMES       0xD0    /* No file names given */
#define MSG_NO_FILE_NAME_END    0xD1    /* No file name ending */
#define MSG_LVALUE_REQUIRED     0xD8    /* Lvalue required */
#define MSG_MISSING_BRACKET     0xE3    /* %s missing ] */
#define MSG_PARENTHESIS_EXPECTED 0xE6    /* ) expected */
#define MSG_CONSTANT_REQUIRED   0xE9    /* Constant expression required */
#define MSG_CALL_OF_NONFUNCTION 0xEA    /* Call of nonfunction */
#define MSG_INCORRECT_NUMBER    0xF7    /* Incorrect number format */
#define MSG_CONSTANT_TOO_LARGE  0xF8    /* Numeric constant too large */
#define MSG_OVERLAYS_NEED_FAR_CODE 0x102   /* Overlays only supported in medium, large, and huge memory models */
#define MSG_PARAMETER_MISMATCH  0x103    /* Type mismatch in parameter %d in call to '%s' */
#define MSG_NONPORTABLE_POINTER_ERROR 0x108 /* Nonportable pointer conversion */
#define MSG_POINTER_TO_REFERENCE 0x109    /* Cannot define a pointer or reference to a reference */
#define MSG_ABSTRACT_CLASS      0x10A    /* Cannot create instance of abstract class '%s' */
#define MSG_DIFFERENT_TYPES     0x10B    /* Two operands must evaluate to the same type */
#define MSG_ALREADY_INCLUDED    0x10F    /* '%s' has already been included */
#define MSG_SIZEOF_BITFIELD     0x114    /* sizeof may not be applied to a bit field */
#define MSG_SIZEOF_FUNCTION     0x115    /* sizeof may not be applied to a function */
#define MSG_UNTERMINATED_STRING 0x11C    /* Unterminated string or character constant */
#define MSG_UNDEFINED_STRUCT    0x135   /* Undefined structure '%s' */
#define MSG_TEMPLATES_TOO_DEEP  0x12A   /* Template class nesting too deep: '%s' */
#define MSG_UNDEFINED_SYMBOL    0x136   /* Undefined symbol '%s' */
#define MSG_SIZE_UNKNOWN        0x137    /* Size of the type is unknown or zero */
#define MSG_REFERENCE_TO_VOID   0x13E    /* void & is not a valid type */
#define MSG_VOID_VALUE          0x140   /* Value of type void is not allowed */
#define MSG_MODEL_NOT_FOR_WINDOWS 0x141    /* Cannot use tiny or huge memory model with Windows */
#define MSG_AMBIGUOUS_OPERATORS 0x142    /* Ambiguous operators need parentheses */
#define MSG_POSSIBLY_ASSIGNMENT 0x143    /* Possibly incorrect assignment */
#define MSG_NO_PROTOTYPE        0x147    /* Call to function with no prototype */
#define MSG_CONSTANT_IS_LONG    0x149    /* Constant is long */
#define MSG_CONDITION_IS_ALWAYS 0x14A    /* Condition is always %s */
#define MSG_DECLARED_NOT_USED   0x14B    /* '%s' is declared but never used */
#define MSG_COMPARED_OUT_OF_RANGE 0x14C    /* Constant out of range in comparison */
#define MSG_DIVISION_BY_ZERO    0x14E    /* Division by zero */
#define MSG_SUPERFLUOUS_ADDRESS 0x151    /* Superfluous & with function */
#define MSG_HEX_TOO_LONG        0x153    /* Hexadecimal value contains more than 3 digits */
#define MSG_MAY_LOSE_DIGITS     0x158   /* Conversion may lose significant digits */
#define MSG_REDEFINED           0x159    /* Redefinition of '%s' is not identical */
#define MSG_CHAR_SIGNS_MIXED    0x15A   /* Mixing pointers to signed and unsigned char */
#define MSG_NO_EFFECT           0x15E   /* Code has no effect */
#define MSG_OLD_STYLE_FUNCTION  0x161    /* Style of function definition is now obsolete */
#define MSG_ILL_FORMED_PRAGMA   0x164   /* Ill-formed pragma */
#define MSG_NONPORTABLE_POINTER 0x167   /* Nonportable pointer conversion */
#define MSG_TEMPORARY_USED      0x16A    /* Temporary used for parameter '%s' */
#define MSG_STRUCT_BY_VALUE     0x16E    /* Structure passed by value */
#define MSG_NONPORTABLE_COMPARISON 0x16F    /* Nonportable pointer comparison */
#define MSG_SUSPICIOUS_POINTER  0x170   /* Suspicious pointer conversion */
#define MSG_UNDEFINED_STRUCT_WARNING 0x172  /* Undefined structure '%s' */
#define MSG_MAXIMUM_PRECISION   0x179   /* Maximum precision used for member pointer type '%s' */
#define MSG_USED_UNDEFINED      0x173   /* Possible use of '%s' before definition */
#define MSG_MAIN_RESULT         0x3C    /* main must have a return type of int */
#define MSG_BITFIELD_TOO_LARGE  0x59    /* Bit field too large */
#define MSG_BITFIELD_EMPTY      0x5A    /* Bit fields must contain at least one bit */
#define MSG_BITFIELD_TYPE       0x5B    /* Bit fields must be signed or unsigned int */
#define MSG_SEMICOLON_MISSING   0x6C    /* Declaration missing ; */
#define MSG_DECLARATION_SYNTAX  0x6E    /* Declaration syntax error */
#define MSG_NAME_MISSING        0x73    /* Need an identifier to declare */
#define MSG_ENUM_SYNTAX         0x91    /* Enum syntax error */
#define MSG_ENUM_VALUE_TOO_LARGE 0x92    /* The value for '%s' is not within the range of an int */
#define MSG_EXTERN_WITH_VALUE   0x97    /* extern variable cannot be initialized */
#define MSG_FUNCTION_IN_STRUCT  0x9E    /* Functions may not be part of a struct or union */
#define MSG_MEMBER_NAMED_AS_CLASS 0xB9    /* Member '%s' has the same name as its class */
#define MSG_IDENTIFIER_EXPECTED 0xD4    /* Identifier expected */
#define MSG_BRACE_EXPECTED      0xD5    /* { expected */
#define MSG_PARAMETER_WITHOUT_NAME 0xE1    /* Parameter %d missing name */
#define MSG_NOTHING_DECLARED    0xEB    /* Declaration does not specify a tag or an identifier */
#define MSG_NOT_A_MEMBER        0xED    /* '%s' is not a member of '%s' */
#define MSG_NOT_IN_PARAMETERS   0xEF    /* '%s' is not a parameter */
#define MSG_TYPE_NAME_EXPECTED  0xF3    /* Type name expected */
#define MSG_MUST_BE_INITIALIZED 0xF4    /* %s variable '%s' must be initialized */
#define MSG_OPERATOR_NOT_FUNCTION 0xFB    /* Operator must be declared as function */
#define MSG_PARAMETER_TYPE      0x106    /* Type mismatch in parameter '%s' */
#define MSG_REDECLARED_TYPE     0x10C    /* Type mismatch in redeclaration of '%s' */
#define MSG_STRUCT_TOO_LARGE    0x11D    /* Structure size too large */
#define MSG_MEMBER_INITIALIZED_TWICE 0x12F    /* Member '%s' is initialized more than once */
#define MSG_FUNCTION_BY_TYPEDEF 0x131    /* Function definition cannot be a typedef'ed declaration */
#define MSG_NOT_AN_ENUM_TAG     0x132    /* '%s' must be a previously defined enumeration tag */
#define MSG_UNDEFINED_LABEL     0x133    /* Undefined label '%s' */
#define MSG_SIZE_OF_UNKNOWN     0x134    /* Size of '%s' is unknown or zero */
#define MSG_BITFIELD_TYPE_WARNING 0x146    /* Bit fields must be signed or unsigned int */
#define MSG_NEAR_ARRAY          0x156    /* Array variable '%s' is near */
#define MSG_RETURNS_MIXED       0x15B    /* Both return and return with a value used */
#define MSG_USE_QUALIFIED_NAME  0x15C    /* Use qualified name to access nested type '%s' */
#define MSG_NOT_INLINE          0x15D    /* Functions containing %s are not expanded inline */
#define MSG_NO_RESULT           0x160    /* Function should return a value */
#define MSG_OVERLOAD_OBSOLETE   0x162    /* overload is now unnecessary and obsolete */
#define MSG_DECLARE_BEFORE_PROTOTYPE 0x166    /* Declare '%s' prior to use in prototype */
#define MSG_ASM_TOO_LONG        0x1E    /* Assembler statement too long */
#define MSG_INVALID_DOT         0x31    /* Invalid use of dot */
#define MSG_COMPOUND_NOT_CLOSED 0x67    /* Compound statement missing } */
#define MSG_ASM_NOT_ALLOWED     0xC5    /* Inline assembly not allowed */
#define MSG_UNKNOWN_INSTRUCTION 0x144   /* Unknown assembler instruction */
#define MSG_AMBIGUOUS_MEMBER    0x16    /* Ambiguous member name '%s' */
#define MSG_INITIALIZED_TWICE   0x130   /* Variable '%s' is initialized more than once */
#define MSG_BOTH_EXTERN_AND_STATIC 0x152    /* '%s' is declared as both external and static */
#define MSG_PARAMETER_NEVER_USED 0x15F  /* Parameter '%s' is never used */
#define MSG_MEMBER_AMBIGUOUS    0x14    /* Member is ambiguous: '%s' and '%s' */
#define MSG_DESTRUCTOR_NOT_ACCESSIBLE 0x85  /* Destructor for '%s' is not accessible */
#define MSG_NOT_ACCESSIBLE      0xC4    /* '%s' is not accessible */
#define MSG_AMBIGUITY           0x15    /* Ambiguity between '%s' and '%s' */
#define MSG_NO_MATCH            0xDF    /* Could not find a match for '%s' */
#ifdef IDE
#define MSG_USER_BREAK          0x5D    /* User break */
#endif
#define MSG_VALUE_NEVER_USED    0x174   /* '%s' is assigned a value that is never used */
#endif
