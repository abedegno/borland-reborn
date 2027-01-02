; MESSAGES.INC: every message of the compiler by its number, which MSG.H and DIAG.C use. MESSAGES.ASM includes it twice: for the
; table and for the texts. In the IDE some numbers belong to the debugger's expressions, or are not used. CPP has the compiler's
; whole list, though most of these never come from it.

; fatal errors
		message	000h, 'Noerror'
		message	001h, 'Register allocation failure'
		message	002h, "Unable to create output file '%s'"
		message	003h, 'Error directive: %s'
		message	004h, 'Bad call of intrinsic function'
		message	005h, 'Irreducible expression tree'
		message	006h, 'Out of memory'
		message	007h, "Unable to open input file '%s'"
		message	008h, 'Error writing output file'
		message	009h, 'Compiler table limit exceeded'

; errors
ifdef	IDE
		unused	00Ah
else
		message	00Ah, "Unable to open '%s'"
endif
		message	00Bh, '286/287 instructions not enabled'
		message	00Ch, 'Cannot add or subtract relocatable symbols'
		message	00Dh, 'Illegal to take address of bit field'
		message	00Eh, 'Memory reference expected'
		message	00Fh, 'Invalid combination of opcode and operands'
		message	010h, 'Invalid register combination (e.g. [BP+BX])'
		message	011h, 'Assembler stack overflow'
		message	012h, "Attempt to grant or reduce access to '%s'"
		message	013h, "'%s' cannot be distinguished from '%s'"
		message	014h, "Member is ambiguous: '%s' and '%s'"
		message	015h, "Ambiguity between '%s' and '%s'"
		message	016h, "Ambiguous member name '%s'"
		message	017h, 'Global anonymous union not static'
		message	018h, "'%s' cannot be declared in an anonymous union"
		message	019h, 'Array must have at least one element'
		message	01Ah, 'Array size too large'
		message	01Bh, 'Array of references is not allowed'
		message	01Ch, 'Cannot modify a const object'
		message	01Dh, "Assignment to 'this' not allowed, use X::operator new instead"
		message	01Eh, 'Assembler statement too long'
		message	01Fh, 'Must take address of a memory location'
		message	020h, 'operator-> must return a pointer or a class'
		message	021h, "'%s' must be a previously defined class or struct"
		message	022h, 'Misplaced break'
		message	023h, "Cannot cast from '%s' to '%s'"
		message	024h, 'Misplaced continue'
		message	025h, "Cannot convert '%s' to '%s'"
		message	026h, 'Conversion operator cannot have a return type specification'
		message	027h, "The constructor '%s' is not allowed"
		message	028h, 'Declaration terminated incorrectly'
		message	029h, 'Misplaced decimal point'
		message	02Ah, 'Incorrect use of default'
		message	02Bh, 'Declare operator delete (void*) or (void*, size_t)'
		message	02Ch, 'operator delete must return void'
		message	02Dh, 'Destructor name must match the class name'
		message	02Eh, "Unknown preprocessor directive: '%s'"
		message	02Fh, 'Bad file name format in %s directive'
		message	030h, 'Bad %s directive syntax'
		message	031h, 'Invalid use of dot'
		message	032h, 'Misplaced elif directive'
		message	033h, 'Misplaced else'
		message	034h, 'Misplaced else directive'
		message	035h, 'Misplaced endif directive'
		message	036h, 'Unknown language, must be C or C++'
		message	037h, 'Illegal use of floating point'
		message	038h, 'Friends must be functions or classes'
		message	039h, 'Invalid indirection'
		message	03Ah, 'Illegal initialization'
		message	03Bh, "Cannot initialize '%s' with '%s'"
		message	03Ch, 'main must have a return type of int'
		message	03Dh, "'%s' is not a non-static data member and can't be initialized here"
		message	03Eh, 'Illegal use of member pointer'
		message	03Fh, 'operator new must have an initial parameter of type size_t'
		message	040h, 'operator new must return an object of type void *'
		message	041h, 'Incorrect %s option: %s'
		message	042h, 'Overloadable operator expected'
		message	043h, "'%s' must be declared with one or no parameters"
		message	044h, "'%s' must be declared with one or two parameters"
		message	045h, "'%s' must be declared with no parameters"
		message	046h, "'%s' must be declared with one parameter"
		message	047h, "'%s' must be declared with two parameters"
		message	048h, "'%s' must be a member function or have a parameter of class type"
		message	049h, "Last parameter of '%s' must have type 'int'"
		message	04Ah, 'Parameter names are used only with a function body'
		message	04Bh, 'Invalid pointer addition'
		message	04Ch, 'Illegal pointer subtraction'
		message	04Dh, 'Illegal use of pointer'
		message	04Eh, 'Bad syntax for pure function definition'
		message	04Fh, "Identifier '%s' cannot have a type qualifier"
		message	050h, "Type qualifier '%s' must be a struct or class name"
		message	051h, "Storage class '%s' is not allowed here"
		message	052h, 'Incompatible type conversion'
		message	053h, 'Illegal structure operation'
		message	054h, "Invalid use of template '%s'"
		message	055h, 'Not an allowed type'
		message	056h, "Improper use of typedef '%s'"
		message	057h, "Virtual function '%s' conflicts with base class '%s'"
		message	058h, 'Multiple base classes require explicit class names'
		message	059h, 'Bit field too large'
		message	05Ah, 'Bit fields must contain at least one bit'
		message	05Bh, 'Bit fields must be signed or unsigned int'
		message	05Ch, 'Bit fields must have integral type'
ifdef	IDE
		message	05Dh, 'User break'
else
		unused	05Dh
endif
		message	05Eh, 'Function call missing )'
		message	05Fh, "Class '%s' may not contain pure functions"
		message	060h, "Compiler could not generate %s for class '%s'"
		message	061h, 'Case bypasses initialization of a local variable'
		message	062h, 'Case statement missing :'
		message	063h, 'Case outside of switch'
		message	064h, 'Character constant must be one or two characters long'
		message	065h, "Objects of type '%s' cannot be initialized with { }"
ifdef	IDE
		unused	066h
else
		message	066h, "Unable to execute command '%s'"
endif
		message	067h, 'Compound statement missing }'
		message	068h, 'Destructor for %s required in conditional expression'
		message	069h, "%s cannot be declared 'const' or 'volatile'"
		message	06Ah, 'Conflicting type modifiers'
		message	06Bh, 'Constructor cannot have a return type specification'
		message	06Ch, 'Declaration missing ;'
		message	06Dh, 'Declaration is not allowed here'
		message	06Eh, 'Declaration syntax error'
		message	06Fh, "Base class '%s' contains dynamically dispatchable functions"
		message	070h, "Matching base class function '%s' has different dispatch number"
		message	071h, "Matching base class function '%s' is not dynamic"
		message	072h, "Functions '%s' and '%s' both use the same dispatch number"
		message	073h, 'Need an identifier to declare'
		message	074h, "'%s' cannot start a parameter declaration"
		message	075h, 'Default argument value redeclared'
		message	076h, "Default argument value redeclared for parameter '%s'"
		message	077h, 'Type mismatch in default argument value'
		message	078h, "Type mismatch in default value for parameter '%s'"
		message	079h, 'Default expression may not use local variables'
		message	07Ah, 'Define directive needs an identifier'
		message	07Bh, 'Too many default cases'
		message	07Ch, 'Default outside of switch'
		message	07Dh, "Operand of 'delete' must be non-const pointer"
		message	07Eh, "Trying to derive a far class from the huge base '%s'"
		message	07Fh, "Trying to derive a far class from the near base '%s'"
		message	080h, "Trying to derive a huge class from the far base '%s'"
		message	081h, "Trying to derive a huge class from the near base '%s'"
		message	082h, "Trying to derive a near class from the far base '%s'"
		message	083h, "Trying to derive a near class from the huge base '%s'"
		message	084h, 'Destructor cannot have a return type specification'
		message	085h, "Destructor for '%s' is not accessible"
		message	086h, "'%s' was previously declared with the language '%s'"
		message	087h, 'Division by zero'
		message	088h, "'%s' specifies multiple or duplicate access"
		message	089h, "Base class '%s' is included more than once"
		message	08Ah, "Body has already been defined for function '%s'"
		message	08Bh, 'Duplicate case'
		message	08Ch, 'Too many storage classes in declaration'
		message	08Dh, 'Too many types in declaration'
		message	08Eh, 'virtual specified more than once'
		message	08Fh, 'Illegal parameter to __emit__'
		message	090h, 'File must contain at least one external declaration'
		message	091h, 'Enum syntax error'
		message	092h, "The value for '%s' is not within the range of an int"
		message	093h, 'Unexpected end of file in comment started on line %d'
		message	094h, 'Unexpected end of file in conditional started on line %d'
		message	095h, 'Expression syntax'
		message	096h, 'Unexpected }'
		message	097h, 'extern variable cannot be initialized'
		message	098h, 'Too few parameters in call'
		message	099h, "Too few parameters in call to '%s'"
		message	09Ah, "Could not find file '%s'"
		message	09Bh, 'File name too long'
ifdef	IDE
		message	09Ch, 'Function calls not supported'
else
		unused	09Ch
endif
ifdef	IDE
		message	09Dh, 'Not a valid expression format type'
else
		unused	09Dh
endif
		message	09Eh, 'Functions may not be part of a struct or union'
		message	09Fh, 'Too much global data defined in file'
		message	0A0h, 'Goto bypasses initialization of a local variable'
		message	0A1h, 'Group overflowed maximum size: %s'
		message	0A2h, "Illegal character '%c' (0x%x)"
		message	0A3h, "Implicit conversion of '%s *' to '%s *' not allowed"
ifdef	IDE
		message	0A4h, 'Cannot access an inactive scope'
else
		unused	0A4h
endif
		message	0A5h, "Unable to open include file '%s'"
		message	0A6h, "Reference member '%s' is not initialized"
		message	0A7h, 'Function defined inline after use as extern'
		message	0A8h, 'Inline assembly not allowed in inline and template functions'
		message	0A9h, 'Cannot have a %s in a local class'
		message	0AAh, 'Linkage specification not allowed'
ifdef	IDE
		unused	0ABh
else
		message	0ABh, 'Unable to create turboc.$ln'
endif
		message	0ACh, 'Templates can only be declared at file level'
		message	0ADh, "Wrong number of arguments in call of macro '%s'"
		message	0AEh, 'Invalid macro argument separator'
		message	0AFh, 'Macro argument syntax error'
		message	0B0h, 'Macro expansion too long'
		message	0B1h, 'Too many decimal points'
		message	0B2h, 'Too many exponents'
		message	0B3h, 'Too many initializers'
		message	0B4h, 'Extra parameter in call'
		message	0B5h, 'Extra parameter in call to %s'
		message	0B6h, 'Too many error or warning messages'
		message	0B7h, 'Cannot initialize a class member here'
		message	0B8h, "%s member '%s' in class without constructors"
		message	0B9h, "Member '%s' has the same name as its class"
		message	0BAh, 'Member %s cannot be used without an object'
		message	0BBh, 'Member function must be called or its address taken'
		message	0BCh, "Multiple declaration for '%s'"
		message	0BDh, "'%s' must be a member function"
		message	0BEh, 'Cannot have a near class member in a far class'
ifdef	IDE
		message	0BFh, 'Conversion of near pointer not allowed'
else
		unused	0BFh
endif
		message	0C0h, "Cannot find default constructor to initialize array element of type '%s'"
		message	0C1h, "Array allocated using 'new' may not have an initializer"
		message	0C2h, 'Cannot allocate a reference'
ifdef	IDE
		message	0C3h, "'new' and 'delete' not supported"
else
		unused	0C3h
endif
		tail_of	0C4h, 085h, 15		; '%s' is not accessible
		message	0C5h, 'Inline assembly not allowed'
		message	0C6h, 'No base class to initialize'
		message	0C7h, "Cannot find default constructor to initialize base class '%s'"
		message	0C8h, ', expected'
		message	0C9h, ': expected after %s'
		message	0CAh, 'Use :: to take the address of a member function'
		message	0CBh, 'No : following the ?'
		message	0CCh, 'Declaration was expected'
		message	0CDh, 'Default value missing'
		message	0CEh, "Default value missing following parameter '%s'"
		message	0CFh, 'Expression expected'
ifdef	IDE
		unused	0D0h
else
		message	0D0h, 'No file names given'
endif
		message	0D1h, 'No file name ending'
		message	0D2h, "Function '%s' should have a prototype"
		message	0D3h, 'Goto statement missing label'
		message	0D4h, 'Identifier expected'
		message	0D5h, '{ expected'
		message	0D6h, '( expected'
		message	0D7h, '< expected'
		message	0D8h, 'Lvalue required'
		message	0D9h, 'Member identifier expected'
		message	0DAh, "Cannot find default constructor to initialize member '%s'"
		message	0DBh, "Only member functions may be 'const' or 'volatile'"
		message	0DCh, "Non-virtual function '%s' declared pure"
		message	0DDh, "Use . or -> to call '%s'"
		message	0DEh, "Use . or -> to call '%s', or & to take its address"
		message	0DFh, "Could not find a match for '%s'"
ifdef	IDE
		message	0E0h, 'Overloaded function resolution not supported'
else
		unused	0E0h
endif
		message	0E1h, 'Parameter %d missing name'
		message	0E2h, 'Pointer to structure required on left side of -> or ->*'
		message	0E3h, '%s missing ]'
		message	0E4h, '} expected'
		message	0E5h, 'Function should return a value'
		message	0E6h, ') expected'
		message	0E7h, 'Structure required on left side of . or .*'
		message	0E8h, "'%s' is not a base class of '%s'"
		message	0E9h, 'Constant expression required'
		message	0EAh, 'Call of nonfunction'
		message	0EBh, 'Declaration does not specify a tag or an identifier'
		message	0ECh, "'this' can only be used within a member function"
		message	0EDh, "'%s' is not a member of '%s'"
		message	0EEh, "Cannot generate '%s' from template function '%s'"
		message	0EFh, "'%s' is not a parameter"
		message	0F0h, "'%s' is not a public base class of '%s'"
		message	0F1h, 'Expression of scalar type expected'
ifdef	IDE
		message	0F2h, 'No type information'
else
		unused	0F2h
endif
		message	0F3h, 'Type name expected'
		message	0F4h, "%s variable '%s' must be initialized"
		message	0F5h, "Cannot find '%s' to copy a vector"
		message	0F6h, 'do statement must have while'
		message	0F7h, 'Incorrect number format'
		message	0F8h, 'Numeric constant too large'
		message	0F9h, 'Illegal octal digit'
		message	0FAh, 'Operators may not have default argument values'
		message	0FBh, 'Operator must be declared as function'
ifdef	IDE
		message	0FCh, "Variable '%s' has been optimized and is not available"
else
		unused	0FCh
endif
		message	0FDh, "Class member '%s' declared outside its class"
		message	0FEh, "Overloaded '%s' ambiguous in this context"
		message	0FFh, "Cannot overload 'main'"
		message	100h, 'Only one of a set of overloaded functions can be "C"'
		message	101h, "Address of overloaded function '%s' doesn't match '%s'"
		message	102h, 'Overlays only supported in medium, large, and huge memory models'
		message	103h, "Type mismatch in parameter %d in call to '%s'"
		message	104h, "Type mismatch in parameter '%s' in call to '%s'"
		message	105h, 'Type mismatch in parameter %d'
		message	106h, "Type mismatch in parameter '%s'"
		message	107h, 'Access can only be changed to public or protected'
		message	108h, 'Nonportable pointer conversion'
		message	109h, 'Cannot define a pointer or reference to a reference'
		message	10Ah, "Cannot create instance of abstract class '%s'"
		message	10Bh, 'Two operands must evaluate to the same type'
		message	10Ch, "Type mismatch in redeclaration of '%s'"
		message	10Dh, "Reference initialized with '%s', needs lvalue of type '%s'"
		message	10Eh, "Reference member '%s' needs a temporary for initialization"
		message	10Fh, "'%s' has already been included"
ifdef	IDE
		message	110h, 'Repeat count needs an lvalue'
else
		unused	110h
endif
		message	111h, "Attempting to return a reference to local variable '%s'"
		message	112h, 'Attempting to return a reference to a local object'
		message	113h, 'Member pointer required on right side of .* or ->*'
		message	114h, 'sizeof may not be applied to a bit field'
		message	115h, 'sizeof may not be applied to a function'
		message	116h, 'Bit field cannot be static'
		message	117h, '%s statement missing ('
		message	118h, '%s statement missing )'
		message	119h, '%s statement missing ;'
		message	11Ah, 'Statement missing ;'
		message	11Bh, "Function '%s' cannot be static"
		message	11Ch, 'Unterminated string or character constant'
		message	11Dh, 'Structure size too large'
ifdef	IDE
		message	11Eh, 'Side effects are not allowed'
else
		unused	11Eh
endif
		message	11Fh, 'Switch selection expression must be of integral type'
		message	120h, "Cannot call near class member function with a pointer of type '%s'"
		message	121h, "Type mismatch in parameter '%s' in template class name '%s'"
		message	122h, "Type mismatch in parameter %d in template class name '%s'"
		message	123h, "Too few arguments in template class name '%s'"
		message	124h, "Extra argument in template class name '%s'"
		message	125h, 'Template argument must be a constant expression'
		message	126h, 'Invalid template argument list'
		message	127h, 'Nontype template argument must be of scalar type'
		message	128h, "Template function argument '%s' not used in argument types"
		message	129h, "Template functions may only have 'type-arguments'"
		message	12Ah, "Template class nesting too deep: '%s'"
		message	12Bh, 'Templates must be classes or functions'
		message	12Ch, "Invalid template qualified name '%s::%s'"
		message	12Dh, 'Two consecutive dots'
		message	12Eh, "Base class '%s' is initialized more than once"
		message	12Fh, "Member '%s' is initialized more than once"
		message	130h, "Variable '%s' is initialized more than once"
		message	131h, "Function definition cannot be a typedef'ed declaration"
		message	132h, "'%s' must be a previously defined enumeration tag"
		message	133h, "Undefined label '%s'"
		message	134h, "Size of '%s' is unknown or zero"
		message	135h, "Undefined structure '%s'"
		message	136h, "Undefined symbol '%s'"
		message	137h, 'Size of the type is unknown or zero'
		message	138h, 'union cannot be a base type'
		message	139h, 'union cannot have a base type'
		message	13Ah, "Union member '%s' is of type class with %s"
		message	13Bh, "'%s' is an indirect virtual base class of '%s'"
		message	13Ch, "'virtual' can only be used with member functions"
		message	13Dh, 'unions cannot have virtual member functions'
		message	13Eh, 'void & is not a valid type'
		message	13Fh, "'%s' cannot return a value"
		message	140h, 'Value of type void is not allowed'
		message	141h, 'Cannot use tiny or huge memory model with Windows'
		message	142h, 'Ambiguous operators need parentheses'
		message	143h, 'Possibly incorrect assignment'
		message	144h, 'Unknown assembler instruction'
		message	145h, 'Base initialization without a class name is now obsolete'
		same_as	146h, 05Bh
		message	147h, 'Call to function with no prototype'
		message	148h, "Call to function '%s' with no prototype"
		message	149h, 'Constant is long'
		message	14Ah, 'Condition is always %s'
		message	14Bh, "'%s' is declared but never used"
		message	14Ch, 'Constant out of range in comparison'
		message	14Dh, "Array size for 'delete' ignored"
		same_as	14Eh, 087h
		message	14Fh, 'Assigning %s to %s'
		message	150h, 'Initializing %s with %s'
		message	151h, 'Superfluous & with function'
		message	152h, "'%s' is declared as both external and static"
		message	153h, 'Hexadecimal value contains more than 3 digits'
		message	154h, "Base class '%s' is inaccessible because also in '%s'"
		message	155h, "'%s' hides virtual function '%s'"
		message	156h, "Array variable '%s' is near"
		message	157h, "Constant member '%s' is not initialized"
		message	158h, 'Conversion may lose significant digits'
		message	159h, "Redefinition of '%s' is not identical"
		message	15Ah, 'Mixing pointers to signed and unsigned char'
		message	15Bh, 'Both return and return with a value used'
		message	15Ch, "Use qualified name to access nested type '%s'"
		message	15Dh, 'Functions containing %s are not expanded inline'
		message	15Eh, 'Code has no effect'
		message	15Fh, "Parameter '%s' is never used"
		same_as	160h, 0E5h
		message	161h, 'Style of function definition is now obsolete'
		message	162h, 'overload is now unnecessary and obsolete'
		message	163h, 'Initialization is only partially bracketed'
		message	164h, 'Ill-formed pragma'
		message	165h, "Overloaded prefix 'operator %s' used as a postfix operator"
		message	166h, "Declare '%s' prior to use in prototype"
		same_as	167h, 108h
		message	168h, 'Unreachable code'
		message	169h, "Temporary used to initialize '%s'"
		message	16Ah, "Temporary used for parameter '%s'"
		message	16Bh, "Temporary used for parameter '%s' in call to '%s'"
		message	16Ch, 'Temporary used for parameter %d'
		message	16Dh, "Temporary used for parameter %d in call to '%s'"
		message	16Eh, 'Structure passed by value'
		message	16Fh, 'Nonportable pointer comparison'
		message	170h, 'Suspicious pointer conversion'
		message	171h, "No declaration for function '%s'"
		same_as	172h, 135h
		message	173h, "Possible use of '%s' before definition"
		message	174h, "'%s' is assigned a value that is never used"
		message	175h, 'Void functions may not return a value'
		message	176h, 'Non-const function %s called for const object'
		message	177h, 'Non-volatile function %s called for volatile object'
		message	178h, "Conversion to '%s' will fail for members of virtual base '%s'"
		message	179h, "Maximum precision used for member pointer type '%s'"
