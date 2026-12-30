/* MSG101.H: Turbo C++ 1.01's diagnostic message numbers, for MSG.H.  1.01 lacks message 9
   of Borland C++ 2.0 and 302 to 323, so the others have lower numbers here. */
#define MSG_IRREDUCIBLE_EXPRESSION 1        /* Irreducible expression tree */
#define MSG_REGISTER_ALLOCATION 2           /* Register allocation failure */
#define MSG_BAD_CALL_INTRINSIC 3            /* Bad call of intrinsic function */
#define MSG_UNABLE_OPEN_INPUT_FILE 4        /* Unable to open input file '%s' */
#define MSG_UNABLE_CREATE_OUTPUT 5          /* Unable to create output file '%s' */
#define MSG_OUT_MEMORY 6                    /* Out of memory */
#define MSG_ERROR_WRITING_OUTPUT 7          /* Error writing output file */
#define MSG_ERROR_DIRECTIVE 8               /* Error directive: %s */
#define MSG_DECLARATION_SYNTAX 9           /* Declaration syntax error */
#define MSG_WRONG_NUMBER_ARGUMENTS 10       /* Wrong number of arguments in call of '%s' */
#define MSG_ARRAY_SIZE_TOO_LARGE 11         /* Array size too large */
#define MSG_INVALID_MACRO_ARGUMENT 12       /* Invalid macro argument separator */
#define MSG_ASSEMBLER_STATEMENT 13          /* Assembler statement too long */
#define MSG_MACRO_ARGUMENT_SYNTAX 14        /* Macro argument syntax error */
#define MSG_IMPROPER_USE_TYPEDEF 15         /* Improper use of a typedef symbol */
#define MSG_BAD_FILE_NAME_FORMAT 16         /* Bad file name format in include directive */
#define MSG_INVALID_INDIRECTION 17          /* Invalid indirection */
#define MSG_ILLEGAL_USE_POINTER 18          /* Illegal use of pointer */
#define MSG_NOT_ALLOWED_TYPE 19             /* Not an allowed type */
#define MSG_INCOMPATIBLE_TYPE 20            /* Incompatible type conversion */
#define MSG_MISPLACED_DECIMAL 21            /* Misplaced decimal point */
#define MSG_INCORRECT_USE_DEFAULT 22        /* Incorrect use of default */
#define MSG_INVALID_USE_DOT 23              /* Invalid use of dot */
#define MSG_ILLEGAL_PARAMETER_EMIT 24       /* Illegal parameter to __emit__ */
#define MSG_FUNCTION_CALL_MISSING 25        /* Function call missing ) */
#define MSG_CASE_STATEMENT_MISSING 26       /* Case statement missing : */
#define MSG_CHARACTER_CONSTANT_TOO 27       /* Character constant too long */
#define MSG_COMPOUND_STATEMENT 28           /* Compound statement missing } */
#define MSG_CANNOT_MODIFY_CONST 29          /* Cannot modify a const object */
#define MSG_DECLARATION_MISSING 30          /* Declaration missing ; */
#define MSG_DEFINE_DIRECTIVE_NEEDS 31       /* Define directive needs an identifier */
#define MSG_TOO_MUCH_GLOBAL_DATA 32         /* Too much global data defined in file */
#define MSG_TWO_CONSECUTIVE_DOTS 33         /* Two consecutive dots */
#define MSG_TOO_MANY_STORAGE 34             /* Too many storage classes in declaration */
#define MSG_TOO_MANY_TYPES 35               /* Too many types in declaration */
#define MSG_MISPLACED_ELIF 36               /* Misplaced elif directive */
#define MSG_MISPLACED_ELSE 37               /* Misplaced else directive */
#define MSG_MISPLACED_ENDIF 38              /* Misplaced endif directive */
#define MSG_ENUM_SYNTAX_ERROR 39            /* Enum syntax error */
#define MSG_EOF_IN_COMMENT 40               /* Unexpected end of file in comment started on line %d */
#define MSG_UNEXPECTED_END_FILE_42 41       /* Unexpected end of file in conditional started on line %d */
#define MSG_EXPRESSION_SYNTAX 42            /* Expression syntax */
#define MSG_UNABLE_EXECUTE_COMMAND 43       /* Unable to execute command '%s' */
#define MSG_TOO_FEW_PARAMETERS 44           /* Too few parameters in call */
#define MSG_TOO_FEW_PARAMETERS_46 45        /* Too few parameters in call to '%s' */
#define MSG_ILLEGAL_USE_FLOATING 46         /* Illegal use of floating point */
#define MSG_FILE_NAME_TOO_LONG 47           /* File name too long */
#define MSG_CONFLICTING_TYPE 48             /* Conflicting type modifiers */
#define MSG_GOTO_STATEMENT_MISSING 50       /* Goto statement missing label */
#define MSG_GROUP_OVERFLOWED 51             /* Group overflowed maximum size: %s */
#define MSG_BAD_IFDEF_DIRECTIVE 52          /* Bad ifdef directive syntax */
#define MSG_BAD_IFNDEF_DIRECTIVE 53         /* Bad ifndef directive syntax */
#define MSG_ILLEGAL_CHARACTER_0X 54         /* Illegal character '%c' (0x%x) */
#define MSG_ILLEGAL_INITIALIZATION 55       /* Illegal initialization */
#define MSG_UNABLE_OPEN_INCLUDE 56          /* Unable to open include file '%s' */
#define MSG_NO_FILE_NAME_ENDING 57          /* No file name ending */
#define MSG_UNABLE_CREATE_TURBOC 58         /* Unable to create turboc.$ln */
#define MSG_LVALUE_REQUIRED 59              /* Lvalue required */
#define MSG_TOO_MANY_MESSAGES 60 /* Too many error or warning messages */
#define MSG_STATEMENT_MISSING 61            /* %s statement missing ( */
#define MSG_STATEMENT_MISSING_63 62         /* %s statement missing ) */
#define MSG_STATEMENT_MISSING_64 63         /* %s statement missing ; */
#define MSG_TYPE_MISMATCH 64                /* Type mismatch in redeclaration of '%s' */
#define MSG_DEFAULT_OUTSIDE_SWITCH 65       /* Default outside of switch */
#define MSG_MACRO_EXPANSION_TOO 66          /* Macro expansion too long */
#define MSG_TOO_MANY_DECIMAL 67             /* Too many decimal points */
#define MSG_TOO_MANY_EXPONENTS 68           /* Too many exponents */
#define MSG_TOO_MANY_INITIALIZERS 69        /* Too many initializers */
#define MSG_INLINE_ASSEMBLY_NOT 70          /* Inline assembly not allowed */
#define MSG_NO_TYPE_INFORMATION 71          /* No type information (the IDE only) */
#define MSG_NO_FILE_NAMES_GIVEN 72          /* No file names given */
#define MSG_INCORRECT_NUMBER 73             /* Incorrect number format */
#define MSG_NUMERIC_CONSTANT_TOO 74         /* Numeric constant too large */
#define MSG_ILLEGAL_OCTAL_DIGIT 75          /* Illegal octal digit */
#define MSG_TYPE_MISMATCH_77 76             /* Type mismatch in parameter %ld in call to '%s' */
#define MSG_TYPE_MISMATCH_78 77             /* Type mismatch in parameter '%s' in call to '%s' */
#define MSG_TYPE_MISMATCH_79 78             /* Type mismatch in parameter %ld */
#define MSG_TYPE_MISMATCH_80 79             /* Type mismatch in parameter '%s' */
#define MSG_POINTER_REQUIRED_LEFT 80        /* Pointer required on left side of -> */
#define MSG_INVALID_POINTER 81              /* Invalid pointer addition */
#define MSG_ILLEGAL_POINTER 82              /* Illegal pointer subtraction */
#define MSG_ILLEGAL_STRUCTURE 83            /* Illegal structure operation */
#define MSG_OPERATOR_NOT_FOLLOWED 84        /* # operator not followed by macro argument name */
#define MSG_UNTERMINATED_STRING 85          /* Unterminated string or character constant */
#define MSG_STRUCTURE_SIZE_TOO 86           /* Structure size too large */
#define MSG_BAD_UNDEF_DIRECTIVE 87          /* Bad undef directive syntax */
#define MSG_UNKNOWN_PREPROCESSOR 88         /* Unknown preprocessor directive: '%s' */
#define MSG_UNDEFINED_SYMBOL 89             /* Undefined symbol '%s' */
#define MSG_INCORRECT_OPTION 90             /* Incorrect %s option: %s */
#define MSG_COULD_NOT_FIND_FILE 91          /* Could not find file '%s' */
#define MSG_NONPORTABLE_POINTER 93          /* Nonportable pointer conversion */
#define MSG_EXTRA_PARAMETER_CALL 95         /* Extra parameter in call */
#define MSG_EXTRA_PARAMETER_CALL_97 96      /* Extra parameter in call to %s */
#define MSG_NEAR_POINTER_CONVERSION 98      /* Conversion of near pointer not allowed (the IDE only) */
#define MSG_MULTIPLE_BASE_CLASSES 99       /* Multiple base classes require explicit class names */
#define MSG_FIELD_AMBIGUOUS 100             /* Field '%s' is ambiguous in '%s' */
#define MSG_CANNOT_DISTINGUISHED 101        /* '%s' cannot be distinguished from '%s' */
#define MSG_INACCESSIBLE_BECAUSE 102        /* '%s' is inaccessible because also in '%s' */
#define MSG_EXPRESSION_ARITHMETIC 103       /* Expression of arithmetic type expected */
#define MSG_ACCESS_DECLARATIONS 104         /* Access declarations cannot grant or reduce access */
#define MSG_OPERATOR_OPERAND_TYPES 105      /* Operator cannot be applied to these operand types */
#define MSG_ARRAY_MUST_HAVE_LEAST 106       /* Array must have at least one element */
#define MSG_OPERATOR_MUST_RETURN 107        /* operator-> must return a pointer or a class */
#define MSG_CANNOT_ASSIGN 108               /* Cannot assign '%s' to '%s' */
#define MSG_MUST_PREVIOUSLY 109             /* '%s' must be a previously defined class or struct */
#define MSG_BASE_CLASS_CANNOT 110           /* Base class cannot be declared protected */
#define MSG_BIT_FIELDS_MUST_SIGNED 111      /* Bit fields must be signed or unsigned int */
#define MSG_MISPLACED_BREAK 112             /* Misplaced break */
#define MSG_SWITCH_SELECTION 113            /* Switch selection expression must be of integral type */
#define MSG_CANNOT_CAST_FROM 114            /* Cannot cast from '%s' to '%s' */
#define MSG_UNEXPECTED_FOUND 115            /* Unexpected : found */
#define MSG_REQUIRES_PRECEEDING 116         /* :: requires a preceeding identifier in this context */
#define MSG_CONSTRUCTOR_CANNOT 117          /* constructor cannot have a return type specification */
#define MSG_MISPLACED_CONTINUE 118          /* Misplaced continue */
#define MSG_DECLARATION_TERMINATED 119      /* Declaration terminated incorrectly */
#define MSG_NEED_IDENTIFIER 120             /* Need an identifier to declare */
#define MSG_DEFAULT_VALUE_MISSING 121       /* Default value missing */
#define MSG_DECLARE_OPERATOR 122            /* Declare operator delete (void*) or (void*, size_t) */
#define MSG_OPERATOR_DELETE_MUST 123        /* operator delete must return void */
#define MSG_DESTRUCTOR_NAME_MUST 124        /* Destructor name must match the class name */
#define MSG_DESTRUCTOR_CANNOT_HAVE 125      /* Destructor cannot have a return type specification */
#define MSG_MISPLACED_ELSE_127 126          /* Misplaced else */
#define MSG_UNKNOWN_LANGUAGE_MUST 127       /* Unknown language, must be C or C++ */
#define MSG_WAS_PREVIOUSLY 128              /* '%s' was previously declared with the language '%s' */
#define MSG_STORAGE_CLASS_NOT 129           /* Storage class '%s' not allowed for a field */
#define MSG_STORAGE_CLASS_NOT_131 130       /* Storage class '%s' not allowed for a function */
#define MSG_FUNCTIONS_CANNOT 131            /* Functions cannot return arrays or functions */
#define MSG_GOTO_BYPASSES 132               /* Goto bypasses initialization of a local variable */
#define MSG_PARAMETER_NAMES_ARE 133         /* Parameter names are used only with a function body */
#define MSG_EXTERN_VARIABLE_CANNOT 134      /* extern variable cannot be initialized */
#define MSG_CANNOT_INITIALIZE 135           /* Cannot initialize '%s' with '%s' */
#define MSG_CLASSES_CANNOT 136              /* Classes cannot be initialized with {} */
#define MSG_WAS_PREVIOUSLY_138 137          /* '%s' was previously declared without static */
#define MSG_MAIN_MUST_HAVE_RETURN 138       /* main must have a return type of int */
#define MSG_OPERANDS_DO_NOT_MATCH 139       /* .* operands do not match */
#define MSG_MEMBER_FUNCTIONS_CAN 140        /* Member functions can only have static storage class */
#define MSG_OPERATOR_NEW_MUST_HAVE 141      /* operator new must have an initial parameter of type size_t */
#define MSG_OPERATOR_NEW_MUST 142           /* operator new must return an object of type void * */
#define MSG_MUST_DECLARED_ONE 144           /* '%s' must be declared with one argument */
#define MSG_MUST_MEMBER_FUNCTION 146        /* '%s' must be a member function or have an argument of class type */
#define MSG_ONLY_ONE_SET 147                /* Only one of a set of overloaded functions can be \"C\" */
#define MSG_NOT_PARAMETER 148               /* '%s' is not a parameter */
#define MSG_TYPE_QUALIFIER_MUST 149         /* Type qualifier '%s' must be a struct or class name */
#define MSG_TWO_OPERANDS_MUST 150           /* Two operands must evaluate to the same type */
#define MSG_EXPRESSION_TYPE_DOES 151        /* Expression type does not match the return type */
#define MSG_UNEXPECTED_CHECK 152            /* Unexpected ) -- check for matching parenthesis */
#define MSG_THIS_CAN_ONLY_USED 153          /* 'this' can only be used within a member function */
#define MSG_NOT_LEGAL_HERE 154              /* '%s' is not legal here */
#define MSG_VIRTUAL_FUNCTION 155            /* Virtual function '%s' conflicts with '%s' */
#define MSG_BIT_FIELD_TOO_LARGE 156         /* Bit field too large */
#define MSG_BIT_FIELDS_MUST 157             /* Bit fields must contain at least one bit */
#define MSG_OVERLOADABLE_OPERATOR 158       /* Overloadable operator expected */
#define MSG_CONSTRUCTOR_NOT 159             /* The constructor '%s' is not allowed */
#define MSG_DEFAULT_ARGUMENT_CHANGED 160    /* Previously specified default argument value cannot be changed */
#define MSG_DECLARATION_NOT 161             /* Declaration is not allowed here */
#define MSG_VECTORS_CLASSES_MUST 162        /* Vectors of classes must use the default constructor */
#define MSG_DERIVE_FAR_FROM_NEAR 163        /* Trying to derive a far class from a near base */
#define MSG_DERIVE_NEAR_FROM_FAR 164        /* Trying to derive a near class from a far base */
#define MSG_DESTRUCTOR_NOT 165              /* Destructor for '%s' is not accessible */
#define MSG_DIVISION_ZERO 166               /* Division by zero */
#define MSG_TOO_MANY_DEFAULT_CASES 167      /* Too many default cases */
#define MSG_SPECIFIES_MULTIPLE 168          /* '%s' specifies multiple or duplicate access */
#define MSG_BASE_CLASS_INCLUDED 169         /* Base class '%s' is included more than once */
#define MSG_DUPLICATE_CASE 170              /* Duplicate case */
#define MSG_MEMBER_INITIALIZED 171          /* Member '%s' is initialized more than once */
#define MSG_MULTIPLE_DECLARATION 172        /* Multiple declaration for '%s' */
#define MSG_BASE_CLASS_INITIALIZED 173      /* Base class '%s' is initialized more than once */
#define MSG_HAS_ALREADY_BEEN 174            /* '%s' has already been included */
#define MSG_BODY_HAS_ALREADY_BEEN 175       /* Body has already been defined for this function */
#define MSG_VIRTUAL_SPECIFIED_MORE 176      /* virtual specified more than once */
#define MSG_FILE_MUST_CONTAIN 177           /* File must contain at least one external declaration */
#define MSG_DECLARATION_DOES_NOT 178        /* Declaration does not specify a tag or an identifier */
#define MSG_EXPRESSION_TOO 179              /* Expression is too complicated */
#define MSG_UNEXPECTED 180                  /* Unexpected } */
#define MSG_NOT_ACCESSIBLE 181              /* '%s' is not accessible */
#define MSG_UNION_MEMBERS_CANNOT 183        /* Union members cannot require initialization */
#define MSG_EXPRESSION_INTEGRAL 184         /* Expression of integral type expected */
#define MSG_FUNCTION_DEFINED 185            /* Function defined inline after use as extern */
#define MSG_UNDEFINED_LABEL 186             /* Undefined label '%s' */
#define MSG_AMBIGUITY_BETWEEN 187           /* Ambiguity between '%s' and '%s' */
#define MSG_CLASS_MEMBER_DECLARED 188       /* Class member '%s' declared outside its class */
#define MSG_MULTIPLE_SCOPE 189              /* Multiple scope qualifiers */
#define MSG_NOT_BASE_CLASS 190              /* '%s' is not a base class of '%s' */
#define MSG_MUST_MEMBER_FUNCTION_192 191    /* '%s' must be a member function */
#define MSG_CANNOT_HAVE_NEAR 192            /* Cannot have a near member in a far class */
#define MSG_PARAMETER_D_MISSING 193         /* Parameter %ld missing name */
#define MSG_CANNOT_SPECIFY_BASE 194         /* Cannot specify base classes except when defining the class */
#define MSG_NO_BASE_CLASS 195               /* No base class to initialize */
#define MSG_ILLEGAL_TAKE_ADDRESS 197        /* Illegal to take address of bit field */
#define MSG_CANNOT_INITIALIZE_199 198       /* Cannot initialize a field */
#define MSG_EXPECTED_AFTER 199              /* : expected after %s */
#define MSG_NO_FOLLOWING 200                /* No : following the ? */
#define MSG_EXPECTED_202 201                /* , expected */
#define MSG_NO_CONSTRUCTOR 202              /* No constructor parameters allowed for array of class */
#define MSG_CANNOT_FIND_COPY 203            /* Cannot find '%s' to copy a vector */
#define MSG_DECLARATION_WAS 204             /* Declaration was expected */
#define MSG_MUST_PREVIOUSLY_206 205         /* '%s' must be a previously defined enumeration tag */
#define MSG_EXPRESSION_EXPECTED 206         /* Expression expected */
#define MSG_FIELD_IDENTIFIER 207            /* Field identifier expected */
#define MSG_NOT_MEMBER 208                  /* '%s' is not a member of '%s' */
#define MSG_FRIENDS_MUST_FUNCTIONS 209      /* Friends must be functions or classes, not fields */
#define MSG_FUNCTIONS_MAY_NOT_PART 210      /* Functions may not be part of a struct or union */
#define MSG_IDENTIFIER_EXPECTED 211         /* Identifier expected */
#define MSG_OBJECT_MUST 212                 /* Object must be initialized */
#define MSG_INLINE_ASSEMBLY_NOT_214 213     /* Inline assembly not allowed in an inline function */
#define MSG_NO_BODY_DEFINED_THIS 214        /* No body defined for this inline function */
#define MSG_EXPECTED_216 215                /* { expected */
#define MSG_ATTEMPTING_RETURN 216           /* Attempting to return a reference to local name %s */
#define MSG_REFERENCE_MEMBER_NOT 218        /* Reference member '%s' is not initialized */
#define MSG_COULD_NOT_FIND_MATCH 219        /* Could not find a match for '%s' */
#define MSG_NO_MATCHING 220                 /* No matching ) */
#define MSG_USE_TAKE_ADDRESS 221            /* Use :: to take the address of a member function */
#define MSG_CANNOT_FIND_INITIALIZE 222      /* Cannot find '%s' to initialize base class */
#define MSG_CANNOT_FIND_INITIALIZE_224 223  /* Cannot find '%s' to initialize field '%s' */
#define MSG_CANNOT_FIND_INITIALIZE_225 224  /* Cannot find '%s' to initialize a vector */
#define MSG_CANNOT_RETURN_VALUE 225         /* '%s' cannot return a value */
#define MSG_USE_CALL 226                    /* Use . or -> to call %s */
#define MSG_OPERAND_EXPECTED 227            /* Operand expected */
#define MSG_MISSING 228                     /* %s missing ] */
#define MSG_EXPECTED_230 229                /* } expected */
#define MSG_MUST_TAKE_ADDRESS 230           /* Must take address of a memory location */
#define MSG_FUNCTION_SHOULD_RETURN 231      /* Function should return a value */
#define MSG_EXPECTED_233 232                /* ) expected */
#define MSG_STATEMENT_MISSING_234 233       /* Statement missing ; */
#define MSG_USE_TERMINATE 234               /* Use ; to terminate declarations */
#define MSG_STATEMENT_REQUIRED 235          /* Statement is required here */
#define MSG_BIT_FIELD_CANNOT 236            /* Bit field cannot be static */
#define MSG_GLOBAL_ANONYMOUS_UNION 237      /* Global anonymous union not static */
#define MSG_LEFT_SIDE_MUST 238              /* Left side must be a structure */
#define MSG_MUST_PREVIOUSLY_240 239         /* '%s' must be a previously defined structure tag */
#define MSG_CONSTANT_EXPRESSION 240         /* Constant expression required */
#define MSG_ONLY_ALLOWED_C 241              /* %s is only allowed in C++ */
#define MSG_FUNCTION_DEFINITION 242         /* Function definition cannot be a typedef'ed declaration */
#define MSG_CALL_NONFUNCTION 243            /* Call of nonfunction */
#define MSG_CASE_OUTSIDE_SWITCH 244         /* Case outside of switch */
#define MSG_RIGHT_SIDE_NOT_MEMBER 245       /* Right side of .* is not a member pointer */
#define MSG_TYPE_NAME_EXPECTED 246          /* Type name expected */
#define MSG_UNION_CANNOT_HAVE_BASE 247      /* union cannot have a base type */
#define MSG_CANNOT_USED_STATIC 248          /* '%s' cannot be used in a static member function */
#define MSG_VALUE_TYPE_VOID_NOT 249         /* Value of type void is not allowed */
#define MSG_DO_STATEMENT_MUST_HAVE 250      /* Do statement must have while */
#define MSG_OTHER_OBJECTS_CANNOT 251        /* Other objects cannot be declared in a function definition */
#define MSG_IDENTIFIER_CANNOT_HAVE 252      /* Identifier '%s' cannot have a type qualifier */
#define MSG_REGISTER_ONLY_STORAGE 253       /* register is the only storage class allowed */
#define MSG_EXPRESSION_SCALAR_TYPE 254      /* Expression of scalar type expected */
#define MSG_SIZEOF_MAY_NOT_APPLIED 255      /* sizeof may not be applied to a bit field */
#define MSG_SIZEOF_MAY_NOT_APPLIED_257 256  /* sizeof may not be applied to a function */
#define MSG_STORAGE_CLASS_NOT_258 257       /* Storage class '%s' is not allowed here */
#define MSG_CASE_BYPASSES 258               /* Case bypasses initialization of a local variable */
#define MSG_ACCESS_CHANGED_ONLY 259         /* Access can only be changed to public or protected */
#define MSG_VARIABLE_INITIALIZED 260        /* Variable '%s' is initialized twice */
#define MSG_IMPROPER_USE_TYPEDEF_262 261    /* Improper use of typedef '%s' */
#define MSG_OPERANDS_ARE_DIFFERING 262      /* Operands are of differing or incompatible type */
#define MSG_SIZE_THIS_EXPRESSION 263        /* Size of this expression is unknown or zero */
#define MSG_SIZE_UNKNOWN_ZERO 264           /* Size of '%s' is unknown or zero */
#define MSG_SIZE_TYPE_UNKNOWN_ZERO 265      /* Size of the type is unknown or zero */
#define MSG_UNDEFINED_STRUCTURE 266         /* Undefined structure '%s' */
#define MSG_FOUND_INSTEAD 267               /* Found : instead of :: */
#define MSG_VARIABLE_NAME_EXPECTED 268      /* Variable name expected */
#define MSG_BAD_RETURN_TYPE_TYPE 269        /* Bad return type for a type conversion operator */
#define MSG_LINKAGE_SPECIFICATION 270       /* Linkage specification not allowed */
#define MSG_REFERENCE_MEMBER_NEEDS 271      /* Reference member '%s' needs a temporary for initialization */
#define MSG_ACCESS_SPECIFIER_FOUND 272      /* Access specifier '%s' found in a union */
#define MSG_CANNOT_DECLARED 273             /* '%s' cannot be declared in an anonymous union */
#define MSG_FRIEND_NEEDS_SIGNATURE 275      /* Friend declarations need a function signature */
#define MSG_FUNCTION_CANNOT_STATIC 276      /* Function '%s' cannot be static */
#define MSG_CANNOT_CALL_MAIN_FROM 277       /* Cannot call 'main' from within the program */
#define MSG_CANNOT_OVERLOAD_MAIN 278        /* Cannot overload 'main' */
#define MSG_NON_VIRTUAL_FUNCTION 279        /* Non-virtual function '%s' declared pure */
#define MSG_BAD_SYNTAX_PURE 280             /* Bad syntax for pure function definition */
#define MSG_CANNOT_CREATE_VARIABLE 281      /* Cannot create a variable for abstract class '%s' */
#define MSG_PURE_FUNCTION_NOT 282           /* Pure function '%s' not overridden in '%s' */
#define MSG_FUNCTION_SHOULD_HAVE 289        /* Function '%s' should have a prototype */
#define MSG_OVERLAYS_ONLY 290               /* Overlays only supported in medium, large, and huge memory models */
#define MSG_CANNOT_DEFINE_POINTER 291       /* Cannot define a pointer or reference to a reference */
#define MSG_ARRAY_REFERENCES_NOT 292        /* Array of references is not allowed */
#define MSG_VOID_NOT_VALID_TYPE 293         /* void & is not a valid type */
#define MSG_ITEMS_TYPE_NEED 294             /* Items of type %s need constructors and can't be passed with ... */
#define MSG_NOT_DATA_MEMBER_CAN_T 295       /* '%s' is not a data member and can't be initialized here */
#define MSG_DESTRUCTOR_REQUIRED 296         /* Destructor for %s required in conditional expression */
#define MSG_VALUE_NOT_WITHIN_RANGE 297      /* The value for %s is not within the range of an int */
#define MSG_CASE_CONSTANT_OUT 298           /* Case constant is out of range of the selector */
#define MSG_FIELD_CANNOT_USED 299           /* Field %s cannot be used without an object */
#define MSG_ATTEMPTING_RETURN_301 300       /* Attempting to return a reference to a temporary object */
#define MSG_ASSIGNMENT_THIS 310             /* Assignment to 'this' is obsolete, use X::operator new instead */
#define MSG_BIT_FIELDS_MUST_SIGNED_334 311  /* Bit fields must be signed or unsigned int */
#define MSG_INITIALIZING 313                /* Initializing %s with %s */
#define MSG_BOTH_STRUCTURE_TAG 314          /* '%s' is both a structure tag and a name, now obsolete */
#define MSG_TEMPORARY_USED 315              /* Temporary used to initialize '%s' */
#define MSG_BOTH_RETURN_RETURN 320          /* Both return and return with a value used */
#define MSG_CONSTANT_MEMBER_NOT 321         /* Constant member '%s' is not initialized */
#define MSG_FUNCTIONS_CONTAINING 322        /* Functions containing %s are not expanded inline */
#define MSG_BASE_INITIALIZATION 323         /* Base initialization without a class name is now obsolete */
#define MSG_STYLE_FUNCTION 324              /* Style of function definition is now obsolete */
#define MSG_OVERLOAD_NOW 325                /* overload is now unnecessary and obsolete */
#define MSG_INITIALIZATION_ONLY 326         /* Initialization is only partially bracketed */
#define MSG_OBSOLETE_SYNTAX_USE 327         /* Obsolete syntax; use :: instead */
#define MSG_DECLARATION_DOES_NOT_352 329    /* Declaration does not specify a tag or an identifier */
#define MSG_AMBIGUOUS_OPERATORS 330         /* Ambiguous operators need parentheses */
#define MSG_SUPERFLUOUS_FUNCTION 331        /* Superfluous & with function */
#define MSG_PARAMETER_NEVER_USED 332        /* Parameter '%s' is never used */
#define MSG_UNKNOWN_ASSEMBLER 334           /* Unknown assembler instruction */
#define MSG_GOTO_BYPASSES_358 335           /* Goto bypasses initialization of a local variable */
#define MSG_CALL_FUNCTION_NO 336            /* Call to function '%s' with no prototype */
#define MSG_CALL_FUNCTION_NO_360 337        /* Call to function with no prototype */
#define MSG_CONSTANT_LONG 338               /* Constant is long */
#define MSG_NONPORTABLE_POINTER_362 339     /* Nonportable pointer comparison */
#define MSG_POSSIBLE_USE_BEFORE 340         /* Possible use of '%s' before definition */
#define MSG_CONSTANT_OUT_RANGE 341          /* Constant out of range in comparison */
#define MSG_REDEFINITION_NOT 342            /* Redefinition of '%s' is not identical */
#define MSG_POSSIBLY_INCORRECT 343          /* Possibly incorrect assignment */
#define MSG_FUNCTION_SHOULD_RETURN_367 344  /* Function should return a value */
#define MSG_CONVERSION_MAY_LOSE 345         /* Conversion may lose significant digits */
#define MSG_NO_DECLARATION 346              /* No declaration for function '%s' */
#define MSG_CODE_HAS_NO_EFFECT 347          /* Code has no effect */
#define MSG_ASSIGNED_VALUE_THAT 348         /* '%s' is assigned a value that is never used */
#define MSG_ILL_FORMED_PRAGMA 349           /* Ill-formed pragma */
#define MSG_SUSPICIOUS_POINTER 350          /* Suspicious pointer conversion */
#define MSG_UNREACHABLE_CODE 351            /* Unreachable code */
#define MSG_NONPORTABLE_POINTER_375 352     /* Nonportable pointer conversion */
#define MSG_STRUCTURE_PASSED_VALUE 353      /* Structure passed by value */
#define MSG_VOID_FUNCTIONS_MAY_NOT 354      /* Void functions may not return a value */
#define MSG_HEXADECIMAL_VALUE 355           /* Hexadecimal value contains more than 3 digits */
#define MSG_MIXING_POINTERS_SIGNED 356      /* Mixing pointers to signed and unsigned char */
#define MSG_DECLARED_BUT_NEVER 357          /* '%s' is declared but never used */
#define MSG_DIVISION_ZERO_381 358           /* Division by zero */
#define MSG_CASE_BYPASSES_382 359           /* Case bypasses initialization of a local variable */
#define MSG_UNDEFINED_STRUCTURE_383 360     /* Undefined structure '%s' */
#define MSG_DECLARED_BOTH_EXTERNAL 361      /* '%s' is declared as both external and static */
#define MSG_DECLARE_PRIOR_USE 363           /* Declare '%s' prior to use in prototype */
#define MSG_FUNCTION_DEFINITION_387 364     /* Function definition cannot be a typedef'ed declaration */
#define MSG_ASSIGNING 365                   /* Assigning %s to %s */
#define MSG_NON_CONST_FUNCTION 367          /* Non-const function %s called for const object */
#define MSG_NON_VOLATILE_FUNCTION 368       /* Non-volatile function %s called for volatile object */
#define MSG_ARRAY_VARIABLE_NEAR 369         /* Array variable '%s' is near */
