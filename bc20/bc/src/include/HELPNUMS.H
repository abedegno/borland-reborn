/* HELPNUMS.H: the numbers of the topics in the help file that windows, menus and dialogs name */
#ifndef HELPNUMS_H
#define HELPNUMS_H

#define HC_NO_TOPIC                     2	/* where nothing else is said */
#define HC_IN_WINDOW                    3
#define HC_EDITOR_WINDOW                7
#define HC_WATCH_WINDOW                 8
#define HC_OUTPUT_WINDOW                9
#define HC_MESSAGE_WINDOW               10
#define HC_PROGRESS_WINDOW              11
#define HC_INSPECTOR_WINDOW             12
#define HC_REGISTER_WINDOW              13
#define HC_PROJECT_WINDOW               14
#define HC_COMPILER_MESSAGE             500	/* and the number of the message */
#define HC_LINKER_MESSAGE               1000
#define HC_SYSTEM                       15
#define HC_FILE_MENU                    16
#define HC_EDIT_MENU                    17
#define HC_SEARCH_MENU                  18
#define HC_RUN_MENU                     19
#define HC_COMPILE_MENU                 20
#define HC_DEBUG_MENU                   21
#define HC_PROJECT_MENU                 22
#define HC_OPTIONS_MENU                 23
#define HC_HELP_MENU                    25
#define HC_ABOUT                        28
#define HC_CLEAR_DESKTOP                29
#define HC_REPAINT_DESKTOP              30
#define HC_TRANSFER_TO                  31
#define HC_OPEN                         34
#define HC_NEW                          35
#define HC_SAVE                         36
#define HC_SAVE_AS                      37
#define HC_SAVE_ALL                     38
#define HC_CHANGE_DIR                   39
#define HC_PRINT                        40
#define HC_GET_INFO                     41
#define HC_DOS_SHELL                    42
#define HC_QUIT                         43
#define HC_UNDO                         46
#define HC_CUT                          47
#define HC_COPY                         48
#define HC_PASTE                        49
#define HC_COPY_EXAMPLE                 50
#define HC_SHOW_CLIPBOARD               51
#define HC_CLEAR                        52
#define HC_REDO                         53
#define HC_FIND                         55
#define HC_REPLACE                      56
#define HC_SEARCH_AGAIN                 57
#define HC_GO_TO_LINE_NUMBER            58
#define HC_PREVIOUS_ERROR               59
#define HC_NEXT_ERROR                   60
#define HC_LOCATE_FUNCTION              61
#define HC_RUN                          64
#define HC_PROGRAM_RESET                65
#define HC_GO_TO_CURSOR                 66
#define HC_TRACE_INTO                   67
#define HC_STEP_OVER                    68
#define HC_ARGUMENTS                    69
#define HC_COMPILE_TO_OBJ               72
#define HC_MAKE_EXE_FILE                73
#define HC_LINK_EXE_FILE                74
#define HC_BUILD_ALL                    75
#define HC_REMOVE_MESSAGES              76
#define HC_INSPECT                      79
#define HC_EVALUATE_MODIFY              80
#define HC_CALL_STACK                   81
#define HC_WATCHES                      82
#define HC_TOGGLE_BREAKPOINT            83
#define HC_BREAKPOINTS                  84
#define HC_ADD_WATCH                    87
#define HC_DELETE_WATCH                 88
#define HC_EDIT_WATCH                   89
#define HC_REMOVE_ALL_WATCHES           90
#define HC_OPEN_PROJECT                 93
#define HC_CLOSE_PROJECT                94
#define HC_ADD_ITEM                     95
#define HC_DELETE_ITEM                  96
#define HC_LOCAL_OPTIONS                97
#define HC_INCLUDE_FILES                98
#define HC_ADD_ITEM_ADD                 99
#define HC_ADD_ITEM_DONE                100
#ifdef TC101
#define HC_FULL_MENUS                   101
#endif
#define HC_COMPILER                     102
#define HC_TRANSFER                     103
#define HC_MAKE                         104
#define HC_LINKER                       105
#define HC_DEBUGGER                     106
#define HC_DIRECTORIES                  107
#define HC_ENVIRONMENT                  108
#define HC_SAVE_OPTIONS                 109
#ifdef TC101
#define HC_WINDOW_MENU                  24
#else
#define HC_WINDOW_MENU                  110
#endif
#define HC_APPLICATION                  111
#define HC_CODE_GENERATION              112
#define HC_CPP_OPTIONS                  113
#define HC_OPTIMIZATIONS                114
#define HC_SOURCE                       115
#define HC_MESSAGES                     116
#define HC_NAMES                        117
#define HC_ENTRY_EXIT_CODE              118
#define HC_PREFERENCES                  120
#define HC_EDITOR                       121
#define HC_MOUSE                        122
#define HC_DESKTOP                      123
#define HC_SIZE_MOVE                    125
#define HC_ZOOM                         126
#define HC_TILE                         127
#define HC_CASCADE                      128
#define HC_NEXT                         129
#define HC_CLOSE                        130
#define HC_MESSAGE                      131
#define HC_OUTPUT                       132
#define HC_WATCH                        133
#define HC_USER_SCREEN                  134
#define HC_REGISTER                     135
#define HC_PROJECT                      136
#define HC_PROJECT_NOTES                137
#define HC_LIST                         138
#define HC_CONTENTS                     141
#define HC_INDEX                        142
#define HC_TOPIC_SEARCH                 143
#define HC_PREVIOUS_TOPIC               144
#define HC_HELP_ON_HELP                 145
#define HC_HISTORY_LISTS                146
#define HC_CLIPBOARD                    147
#define HC_WATCH_EXPRESSIONS            148
#define HC_DESKTOP_BREAKPOINTS          149
#define HC_OK                           150
#define HC_CANCEL                       151
#define HC_MESSAGE_OK                   152
#define HC_PROLOG_HELP                  153
#define HC_APPLICATION_HELP             154
#define HC_FILE_NAME                    155
#define HC_OPEN_FILE_HELP               156
#define HC_FILE_LIST                    157
#define HC_OPEN_FILE_OPEN               158
#define HC_OPEN_FILE_REPLACE            159
#define HC_DOS_STANDARD                 160
#define HC_DOS_OVERLAY                  161
#define HC_WINDOWS_APP                  162
#define HC_WINDOWS_DLL                  163
#define HC_YES                          166
#define HC_NO                           167
#define HC_RETRY                        168
#define HC_ENTER                        169
#define HC_PROLOG_DOS                   170
#define HC_PROLOG_DOS_OVERLAY           171
#define HC_PROLOG_WINDOWS_ALL           172
#define HC_PROLOG_DLL_ALL               173
#define HC_PROLOG_WINDOWS_EXPORTED      174
#define HC_PROLOG_WINDOWS_SMART         175
#define HC_PROLOG_DLL_EXPORTED          176
#define HC_ABOUT_OK                     180
#define HC_PROGRAM_PARAMETERS           183
#define HC_PARAMETERS_HELP              184
#define HC_DIRECTORY_TREE_LIST          187
#define HC_CHANGE_DIR_OK                188
#define HC_CHANGE_DIR_HELP              190
#define HC_INFORMATION_HELP             193
#define HC_TEXT_TO_FIND                 196
#define HC_CASE_SENSITIVE               197
#define HC_WHOLE_WORDS_ONLY             198
#define HC_REGULAR_EXPRESSION           199
#define HC_DIRECTION                    200
#define HC_SCOPE                        201
#define HC_ORIGIN                       202
#define HC_FIND_HELP                    203
#define HC_NEW_TEXT                     206
#define HC_PROMPT_ON_REPLACE            207
#define HC_REPLACE_OK                   208
#define HC_REPLACE_HELP                 209
#define HC_ENTER_NEW_LINE_NUMBER        212
#define HC_GO_TO_LINE_HELP              213
#define HC_FUNCTION_NAME                216
#define HC_LOCATE_HELP                  217
#define HC_PROGRAM_ARGUMENTS            220
#define HC_ARGUMENTS_HELP               221
#define HC_INSPECT_OBJECT               224
#define HC_INSPECT_HELP                 225
#define HC_MODIFY_NEW_VALUE             228
#define HC_MODIFY_HELP                  229
#define HC_STARTING_INDEX               232
#define HC_COUNT                        233
#define HC_RANGE_HELP                   234
#define HC_EXPRESSION                   237
#define HC_RESULT                       238
#define HC_EVALUATE_NEW_VALUE           239
#define HC_EVALUATE                     240
#define HC_MODIFY_EXPRESSION            241
#define HC_EVALUATE_HELP                242
#define HC_CALL_STACK_LIST              245
#define HC_CALL_STACK_HELP              246
#define HC_WATCH_EXPRESSION             249
#define HC_WATCH_NEW_EXPRESSION         250
#define HC_WATCH_HELP                   251
#define HC_EDIT_WATCH_HELP              252
#define HC_BREAKPOINT_LIST              255
#define HC_BREAKPOINTS_EDIT             256
#define HC_BREAKPOINTS_DELETE           257
#define HC_BREAKPOINTS_VIEW             258
#define HC_AT                           259
#define HC_BREAKPOINTS_HELP             260
#define HC_CONDITION                    263
#define HC_PASS_COUNT                   264
#define HC_BREAK_FILE                   265
#define HC_BREAK_LINE                   266
#define HC_BREAK_EDIT_MODIFY            267
#define HC_BREAK_EDIT_NEW               268
#define HC_BREAK_EDIT_HELP              269
#define HC_SYMBOL_NAME                  272
#define HC_BREAK_AT_HELP                273
#define HC_COMMAND_LINE_OPTIONS         276
#define HC_OUTPUT_PATH                  277
#define HC_PROJECT_FILE_TRANSLATORS_LIST 278
#define HC_OVERLAY_THIS_MODULE          279
#define HC_EXCLUDE_DEBUG_INFORMATION    280
#define HC_EXCLUDE_FROM_LINK            281
#define HC_LOCAL_OPTIONS_HELP           282
#define HC_INCLUDE_FILES_LIST           285
#define HC_INCLUDES_VIEW                286
#define HC_INCLUDES_HELP                287
#ifdef TC101
#define HC_OVERLAY_CODE                 290
#endif
#define HC_WORD_ALIGNMENT               291
#define HC_MERGE_STRINGS                292
#define HC_UNSIGNED_CHARACTERS          293
#define HC_STANDARD_STACK_FRAME         294
#define HC_TEST_STACK_OVERFLOW          295
#define HC_MODEL_TINY                   296
#define HC_MODEL_SMALL                  297
#define HC_MODEL_MEDIUM                 298
#define HC_MODEL_COMPACT                299
#define HC_MODEL_LARGE                  300
#define HC_MODEL_HUGE                   301
#define HC_DEFINES                      302
#define HC_CODE_GEN_MORE                303
#define HC_CODE_GEN_HELP                304
#ifdef TC101
#define HC_SHORT_CODE_GEN_HELP          305
#endif
#define HC_FLOATING_POINT               308
#define HC_CALLING_CONVENTION           312
#define HC_INSTRUCTION_SET              314
#define HC_AUTOMATIC_FAR_DATA           315
#define HC_SS_ALWAYS_DS                 316
#define HC_GENERATE_UNDERBARS           317
#define HC_LINE_NUMBERS_DEBUG_INFO      318
#define HC_DEBUG_INFO_IN_OBJS           319
#define HC_TREAT_ENUMS_AS_INTS          320
#define HC_FAST_FLOATING_POINT          321
#define HC_SS_NEVER_DS                  322
#define HC_MORE_CODE_HELP               323
#define HC_PRE_COMPILED_HEADERS         324
#define HC_SS_BY_MODEL                  325
#ifndef TC101
#define HC_GENERATE_COMDEFS             326
#endif
#define HC_FAST_HUGE_POINTERS           327
#define HC_FAR_DATA_THRESHOLD           328
#ifdef TC101
#define HC_CPP_VIRTUAL_TABLES           326
#else
#define HC_CPP_VIRTUAL_TABLES           329
#endif
#define HC_USE_CPP_COMPILER             330
#define HC_OUT_LINE_INLINE_FUNCTIONS    332
#define HC_CPP_HELP                     333
#define HC_FAR_VIRTUAL_TABLES           334
#define HC_REGISTER_OPTIMIZATION        336
#define HC_JUMP_OPTIMIZATION            337
#define HC_REGISTER_VARIABLES           338
#define HC_OPTIMIZE_FOR                 341
#define HC_OPTIMIZE_HELP                343
#define HC_NESTED_COMMENTS              346
#define HC_KEYWORDS                     347
#define HC_IDENTIFIER_LENGTH            351
#define HC_SOURCE_HELP                  352
#define HC_ERRORS_STOP_AFTER            355
#define HC_WARNINGS_STOP_AFTER          356
#define HC_DISPLAY_WARNINGS             357
#define HC_PORTABILITY                  358
#define HC_ANSI_VIOLATIONS              359
#define HC_CPP_WARNINGS                 360
#define HC_FREQUENT_ERRORS              361
#ifdef TC101
#define HC_SHORT_MESSAGES_HELP          362
#endif
#define HC_MESSAGES_HELP                363
#define HC_PORTABILITY_HELP             367
#define HC_ANSI_MORE                    371
#define HC_ANSI_HELP                    372
#define HC_MORE_ANSI_HELP               376
#define HC_CPP_WARNINGS_HELP            380
#define HC_FREQUENT_MORE                384
#define HC_FREQUENT_HELP                385
#define HC_MORE_FREQUENT_HELP           389
#define HC_NAME_OF_SEGMENT              393
#define HC_TRANSFER_EDIT                396
#define HC_TRANSFER_DELETE              397
#define HC_TRANSFER_HELP                398
#define HC_PROGRAM_TITLES_LIST          399
#define HC_PROGRAM_TITLE                402
#define HC_PROGRAM_PATH                 403
#define HC_COMMAND_LINE                 404
#define HC_HOT_KEY                      405
#define HC_TRANSFER_EDIT_NEW            407
#define HC_TRANSFER_EDIT_MODIFY         408
#define HC_TRANSFER_EDIT_HELP           409
#define HC_TRANSLATOR                   410
#define HC_BREAK_MAKE_ON                413
#define HC_GENERATE_IMPORT_LIBRARY      414
#define HC_CHECK_AUTO_DEPENDENCIES      417
#define HC_MAKE_HELP                    418
#define HC_MAP_FILE                     421
#define HC_INITIALIZE_SEGMENTS          422
#define HC_DEFAULT_LIBRARIES            423
#define HC_GRAPHICS_LIBRARY             424
#define HC_WARN_DUPLICATE_SYMBOLS       425
#define HC_NO_STACK_WARNING             426
#define HC_CASE_SENSITIVE_LINK          427
#ifdef TC101
#define HC_OVERLAY_EXE                  428
#else
#define HC_CASE_SENSITIVE_EXPORTS       428
#endif
#define HC_LINKER_HELP                  429
#define HC_PACK_CODE_SEGMENTS           430
#define HC_CODE_PACK_SIZE               431
#define HC_SOURCE_DEBUGGING             432
#define HC_SEGMENT_ALIGNMENT            434
#define HC_DISPLAY_SWAPPING             435
#define HC_SHOW_INHERITED               438
#define HC_SHOW_METHODS                 439
#define HC_SHOW_DECIMAL                 440
#define HC_PROGRAM_HEAP_SIZE            443
#define HC_DEBUGGER_HELP                444
#define HC_INCLUDE_DIRECTORIES          447
#define HC_LIBRARY_DIRECTORIES          448
#define HC_OUTPUT_DIRECTORY             449
#define HC_DIRECTORIES_HELP             450
#define HC_SCREEN_SIZE                  453
#define HC_EDITOR_FILES                 455
#define HC_PREFERENCES_ENVIRONMENT      456
#define HC_PREFERENCES_DESKTOP          457
#define HC_PREFERENCES_PROJECT          458
#define HC_SOURCE_TRACKING              459
#define HC_SAVE_OLD_MESSAGES            461
#define HC_PREFERENCES_HELP             462
#define HC_SHORT_PREFERENCES_HELP       465
#define HC_CREATE_BACKUP_FILES          468
#define HC_INSERT_MODE                  469
#define HC_AUTOINDENT_MODE              470
#define HC_USE_TAB_CHARACTER            471
#define HC_OPTIMAL_FILL                 472
#define HC_BACKSPACE_UNINDENTS          473
#define HC_CURSOR_THROUGH_TABS          474
#define HC_TAB_SIZE                     475
#define HC_DEFAULT_EXTENSION            476
#define HC_EDITOR_HELP                  477
#define HC_GROUP_UNDO                   478
#define HC_PERSISTENT_BLOCKS            479
#define HC_RIGHT_MOUSE_BUTTON           480
#define HC_MOUSE_DOUBLE_CLICK_LIST      481
#define HC_REVERSE_MOUSE_BUTTONS        482
#define HC_MOUSE_HELP                   483
#define HC_DESKTOP_HELP                 484
#define HC_SAVE_OPTIONS_ENVIRONMENT     486
#define HC_SAVE_OPTIONS_DESKTOP         487
#define HC_SAVE_OPTIONS_PROJECT         488
#define HC_SAVE_OPTIONS_HELP            489
#define HC_WINDOWS_LIST                 492
#define HC_WINDOW_LIST_DELETE           493
#define HC_WINDOW_LIST_HELP             494
#define HC_OUTPUT_DOS                   495
#define HC_OUTPUT_OVERLAID              496
#define HC_OUTPUT_WINDOWS               497
#define HC_OUTPUT_WINDOWS_DLL           498
/* the warnings have a topic each, in the order of WARNINGS.H */
#ifdef TC101
#define HC_WARNINGS                     810
#else
#define HC_WARNINGS                     833
#endif
#define HC_WARN_ATT                     (HC_WARNINGS + 0)
#ifdef TC101
#define HC_WARN_BBF                     (HC_WARNINGS + 1)
#endif
#define HC_WARN_BDF                     (HC_WARNINGS + 2)
#define HC_WARN_BEI                     (HC_WARNINGS + 3)
#define HC_WARN_SCP                     (HC_WARNINGS + 4)
#define HC_WARN_LIN                     (HC_WARNINGS + 5)
#ifdef TC101
#define HC_WARN_LVC4                    (HC_WARNINGS + 7)
#else
#define HC_WARN_LVC4                    (HC_WARNINGS + 9)
#endif
#define HC_WARN_RET                     (HC_WARNINGS + 10)
#define HC_WARN_NCI                     (HC_WARNINGS + 11)
#define HC_WARN_INL                     (HC_WARNINGS + 12)
#define HC_WARN_OBI                     (HC_WARNINGS + 13)
#define HC_WARN_OFP                     (HC_WARNINGS + 14)
#define HC_WARN_OVL                     (HC_WARNINGS + 15)
#define HC_WARN_PIN                     (HC_WARNINGS + 16)
#define HC_WARN_OMF                     (HC_WARNINGS + 17)
#ifdef TC101
#define HC_WARN_DCL                     (HC_WARNINGS + 19)
#endif
#define HC_WARN_AMB                     (HC_WARNINGS + 20)
#define HC_WARN_AMP                     (HC_WARNINGS + 21)
#define HC_WARN_PAR                     (HC_WARNINGS + 22)
#define HC_WARN_ASC                     (HC_WARNINGS + 23)
#define HC_WARN_ASM                     (HC_WARNINGS + 24)
#define HC_WARN_BGT                     (HC_WARNINGS + 25)
#define HC_WARN_PRO2                    (HC_WARNINGS + 27)
#define HC_WARN_CLN                     (HC_WARNINGS + 28)
#define HC_WARN_CPT                     (HC_WARNINGS + 29)
#define HC_WARN_DEF                     (HC_WARNINGS + 30)
#define HC_WARN_RNG                     (HC_WARNINGS + 31)
#define HC_WARN_DUP                     (HC_WARNINGS + 32)
#define HC_WARN_PIA                     (HC_WARNINGS + 33)
#define HC_WARN_RVL                     (HC_WARNINGS + 34)
#define HC_WARN_SIG                     (HC_WARNINGS + 35)
#define HC_WARN_NOD                     (HC_WARNINGS + 36)
#define HC_WARN_EFF                     (HC_WARNINGS + 37)
#define HC_WARN_AUS                     (HC_WARNINGS + 38)
#define HC_WARN_ILL                     (HC_WARNINGS + 39)
#define HC_WARN_SUS                     (HC_WARNINGS + 40)
#define HC_WARN_RCH                     (HC_WARNINGS + 41)
#define HC_WARN_RPT                     (HC_WARNINGS + 42)
#define HC_WARN_STV                     (HC_WARNINGS + 43)
#define HC_WARN_VRT                     (HC_WARNINGS + 44)
#define HC_WARN_BIG                     (HC_WARNINGS + 45)
#define HC_WARN_UCP                     (HC_WARNINGS + 46)
#define HC_WARN_USE                     (HC_WARNINGS + 47)
#define HC_WARN_ZDI                     (HC_WARNINGS + 48)
#define HC_WARN_BCS                     (HC_WARNINGS + 49)
#define HC_WARN_STU                     (HC_WARNINGS + 50)
#define HC_WARN_EXT                     (HC_WARNINGS + 51)
#define HC_WARN_BFS                     (HC_WARNINGS + 52)
#define HC_WARN_DPU                     (HC_WARNINGS + 53)
#define HC_WARN_FDT                     (HC_WARNINGS + 54)
#define HC_WARN_EAS                     (HC_WARNINGS + 55)
#define HC_WARN_HID                     (HC_WARNINGS + 56)
#define HC_WARN_NCF                     (HC_WARNINGS + 57)
#define HC_WARN_IAS                     (HC_WARNINGS + 59)

#endif
