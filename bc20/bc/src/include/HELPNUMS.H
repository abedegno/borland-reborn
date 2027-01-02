/* HELPNUMS.H: the numbers of the topics in the help file that windows, menus and dialogs name */
#ifndef HELPNUMS_H
#define HELPNUMS_H

/* 3.0 has the same topics and new ones, and other numbers. They were found with the hints that stand beside them in the menus and dialogs; (inferred): from
   the numbers around them */
#ifdef BC30
#define HC_NO_TOPIC                     399
#define HC_IN_WINDOW                    400
#define HC_EDITOR_WINDOW                402
#define HC_WATCH_WINDOW                 403
#define HC_OUTPUT_WINDOW                404
#define HC_MESSAGE_WINDOW               405
#define HC_PROGRESS_WINDOW              406
#define HC_INSPECTOR_WINDOW             407
#define HC_REGISTER_WINDOW              408
#define HC_PROJECT_WINDOW               409
#define HC_COMPILER_MESSAGE             0	/* and the number of the message; likewise the next two */
#define HC_LIBRARIAN_MESSAGE            1030
#define HC_LINKER_MESSAGE               945
#define HC_SYSTEM                       410
#define HC_FILE_MENU                    411
#define HC_EDIT_MENU                    412
#define HC_SEARCH_MENU                  413
#define HC_RUN_MENU                     414
#define HC_COMPILE_MENU                 415
#define HC_DEBUG_MENU                   416
#define HC_PROJECT_MENU                 417
#define HC_OPTIONS_MENU                 418
#define HC_HELP_MENU                    420
#define HC_ABOUT                        421
#define HC_CLEAR_DESKTOP                422	/* (inferred) */
#define HC_REPAINT_DESKTOP              423
#define HC_TRANSFER_TO                  424
#define HC_OPEN                         425
#define HC_NEW                          426
#define HC_SAVE                         427	/* (inferred) */
#define HC_SAVE_AS                      428	/* (inferred) */
#define HC_SAVE_ALL                     429
#define HC_CHANGE_DIR                   430	/* (inferred) */
#define HC_PRINT                        431
#define HC_GET_INFO                     432	/* (inferred) */
#define HC_DOS_SHELL                    433
#define HC_QUIT                         434
#define HC_UNDO                         435
#define HC_CUT                          436
#define HC_COPY                         437
#define HC_PASTE                        438
#define HC_COPY_EXAMPLE                 439
#define HC_SHOW_CLIPBOARD               440
#define HC_CLEAR                        441
#define HC_REDO                         442
#define HC_FIND                         443
#define HC_REPLACE                      444
#define HC_SEARCH_AGAIN                 445
#define HC_GO_TO_LINE_NUMBER            446	/* (inferred) */
#define HC_PREVIOUS_ERROR               447	/* (inferred) */
#define HC_NEXT_ERROR                   448	/* (inferred) */
#define HC_LOCATE_FUNCTION              449
#define HC_RUN                          450	/* (inferred) */
#define HC_PROGRAM_RESET                451	/* (inferred) */
#define HC_GO_TO_CURSOR                 452	/* (inferred) */
#define HC_TRACE_INTO                   453	/* (inferred) */
#define HC_STEP_OVER                    454	/* (inferred) */
#define HC_ARGUMENTS                    455
#define HC_COMPILE_TO_OBJ               456	/* (inferred) */
#define HC_MAKE_EXE_FILE                457	/* (inferred) */
#define HC_LINK_EXE_FILE                458	/* (inferred) */
#define HC_BUILD_ALL                    459
#define HC_REMOVE_MESSAGES              460
#define HC_INSPECT                      461	/* (inferred) */
#define HC_EVALUATE_MODIFY              462
#define HC_CALL_STACK                   463
#define HC_WATCHES                      464
#define HC_TOGGLE_BREAKPOINT            465
#define HC_BREAKPOINTS                  466	/* (inferred) */
#define HC_ADD_WATCH                    467
#define HC_DELETE_WATCH                 468
#define HC_EDIT_WATCH                   469
#define HC_REMOVE_ALL_WATCHES           470
#define HC_OPEN_PROJECT                 471
#define HC_CLOSE_PROJECT                472
#define HC_ADD_ITEM                     473
#define HC_DELETE_ITEM                  474
#define HC_LOCAL_OPTIONS                475	/* (inferred) */
#define HC_INCLUDE_FILES                476	/* (inferred) */
#define HC_ADD_ITEM_ADD                 477
#define HC_ADD_ITEM_DONE                478
#define HC_FULL_MENUS                   479	/* (inferred) */
#define HC_COMPILER                     480
#define HC_TRANSFER                     481
#define HC_MAKE                         482
#define HC_LINKER                       483
#define HC_DEBUGGER                     485
#define HC_DIRECTORIES                  486
#define HC_ENVIRONMENT                  487
#define HC_SAVE_OPTIONS                 488
#define HC_WINDOW_MENU                  419
#define HC_APPLICATION                  484	/* (inferred) */
#define HC_CODE_GENERATION              489
#define HC_CPP_OPTIONS                  490
#define HC_OPTIMIZATIONS                491
#define HC_SOURCE                       492
#define HC_MESSAGES                     493
#define HC_NAMES                        494
#define HC_ENTRY_EXIT_CODE              495
#define HC_PREFERENCES                  496
#define HC_EDITOR                       497
#define HC_MOUSE                        498
#define HC_DESKTOP                      499
#define HC_SIZE_MOVE                    502
#define HC_ZOOM                         503
#define HC_TILE                         504	/* (inferred) */
#define HC_CASCADE                      505	/* (inferred) */
#define HC_NEXT                         506
#define HC_CLOSE                        507
#define HC_MESSAGE                      508
#define HC_OUTPUT                       509
#define HC_WATCH                        510
#define HC_USER_SCREEN                  511
#define HC_REGISTER                     512
#define HC_PROJECT                      513
#define HC_PROJECT_NOTES                514
#define HC_LIST                         515
#define HC_CONTENTS                     516
#define HC_INDEX                        517
#define HC_TOPIC_SEARCH                 518
#define HC_PREVIOUS_TOPIC               519
#define HC_HELP_ON_HELP                 520
#define HC_HISTORY_LISTS                904
#define HC_CLIPBOARD                    905
#define HC_WATCH_EXPRESSIONS            906
#define HC_DESKTOP_BREAKPOINTS          907
#define HC_OK                           522
#define HC_CANCEL                       523
#define HC_MESSAGE_OK                   524
#define HC_PROLOG_HELP                  525	/* (inferred) */
#define HC_APPLICATION_HELP             526	/* (inferred) */
#define HC_FILE_NAME                    527
#define HC_OPEN_FILE_HELP               528	/* (inferred) */
#define HC_FILE_LIST                    529
#define HC_OPEN_FILE_OPEN               530	/* (inferred) */
#define HC_OPEN_FILE_REPLACE            531	/* (inferred) */
#define HC_DOS_STANDARD                 532
#define HC_DOS_OVERLAY                  533
#define HC_WINDOWS_APP                  534
#define HC_WINDOWS_DLL                  535
#define HC_YES                          536
#define HC_NO                           537
#define HC_RETRY                        538
#define HC_ENTER                        539
#define HC_PROLOG_DOS                   540
#define HC_PROLOG_DOS_OVERLAY           540	/* (inferred) */
#define HC_PROLOG_WINDOWS_ALL           540
#define HC_PROLOG_DLL_ALL               540
#define HC_PROLOG_WINDOWS_EXPORTED      540
#define HC_PROLOG_WINDOWS_SMART         540
#define HC_PROLOG_DLL_EXPORTED          540
#define HC_ABOUT_OK                     541
#define HC_PROGRAM_PARAMETERS           542
#define HC_PARAMETERS_HELP              543	/* (inferred) */
#define HC_DIRECTORY_TREE_LIST          544
#define HC_CHANGE_DIR_OK                545
#define HC_CHANGE_DIR_HELP              548	/* (inferred) */
#define HC_INFORMATION_HELP             554	/* (inferred) */
#define HC_TEXT_TO_FIND                 555
#define HC_CASE_SENSITIVE               556
#define HC_WHOLE_WORDS_ONLY             557
#define HC_REGULAR_EXPRESSION           558
#define HC_DIRECTION                    559
#define HC_SCOPE                        560
#define HC_ORIGIN                       561
#define HC_FIND_HELP                    562	/* (inferred) */
#define HC_NEW_TEXT                     563
#define HC_PROMPT_ON_REPLACE            564
#define HC_REPLACE_OK                   565
#define HC_REPLACE_HELP                 566	/* (inferred) */
#define HC_ENTER_NEW_LINE_NUMBER        567
#define HC_GO_TO_LINE_HELP              568
#define HC_FUNCTION_NAME                569
#define HC_LOCATE_HELP                  570	/* (inferred) */
#define HC_PROGRAM_ARGUMENTS            571
#define HC_ARGUMENTS_HELP               572
#define HC_INSPECT_OBJECT               573
#define HC_INSPECT_HELP                 574	/* (inferred) */
#define HC_MODIFY_NEW_VALUE             575
#define HC_MODIFY_HELP                  576	/* (inferred) */
#define HC_STARTING_INDEX               577
#define HC_COUNT                        578
#define HC_RANGE_HELP                   579	/* (inferred) */
#define HC_EXPRESSION                   580
#define HC_RESULT                       581
#define HC_EVALUATE_NEW_VALUE           582
#define HC_EVALUATE                     583
#define HC_MODIFY_EXPRESSION            584
#define HC_EVALUATE_HELP                585	/* (inferred) */
#define HC_CALL_STACK_LIST              586
#define HC_CALL_STACK_HELP              587	/* (inferred) */
#define HC_WATCH_EXPRESSION             588	/* (inferred) */
#define HC_WATCH_NEW_EXPRESSION         589	/* (inferred) */
#define HC_WATCH_HELP                   590	/* (inferred) */
#define HC_EDIT_WATCH_HELP              591	/* (inferred) */
#define HC_BREAKPOINT_LIST              592
#define HC_BREAKPOINTS_EDIT             593
#define HC_BREAKPOINTS_DELETE           594
#define HC_BREAKPOINTS_VIEW             595
#define HC_AT                           596
#define HC_BREAKPOINTS_HELP             597	/* (inferred) */
#define HC_CONDITION                    598
#define HC_PASS_COUNT                   599
#define HC_BREAK_FILE                   600
#define HC_BREAK_LINE                   601
#define HC_BREAK_EDIT_MODIFY            602
#define HC_BREAK_EDIT_NEW               603
#define HC_BREAK_EDIT_HELP              604	/* (inferred) */
#define HC_SYMBOL_NAME                  605
#define HC_BREAK_AT_HELP                606	/* (inferred) */
#define HC_COMMAND_LINE_OPTIONS         607
#define HC_OUTPUT_PATH                  608
#define HC_PROJECT_FILE_TRANSLATORS_LIST 609
#define HC_OVERLAY_THIS_MODULE          610	/* (inferred) */
#define HC_EXCLUDE_DEBUG_INFORMATION    611	/* (inferred) */
#define HC_EXCLUDE_FROM_LINK            612	/* (inferred) */
#define HC_LOCAL_OPTIONS_HELP           613	/* (inferred) */
#define HC_INCLUDE_FILES_LIST           614
#define HC_INCLUDES_VIEW                615
#define HC_INCLUDES_HELP                616	/* (inferred) */
#define HC_OVERLAY_CODE                 617	/* (inferred) */
#define HC_WORD_ALIGNMENT               618
#define HC_MERGE_STRINGS                619
#define HC_UNSIGNED_CHARACTERS          620
#define HC_STANDARD_STACK_FRAME         621
#define HC_TEST_STACK_OVERFLOW          622
#define HC_MODEL_TINY                   623
#define HC_MODEL_SMALL                  624
#define HC_MODEL_MEDIUM                 625
#define HC_MODEL_COMPACT                626
#define HC_MODEL_LARGE                  627
#define HC_MODEL_HUGE                   628
#define HC_DEFINES                      629
#define HC_CODE_GEN_MORE                630
#define HC_CODE_GEN_HELP                631	/* (inferred) */
#define HC_SHORT_CODE_GEN_HELP          632	/* (inferred) */
#define HC_FLOATING_POINT               633
#define HC_CALLING_CONVENTION           637
#define HC_INSTRUCTION_SET              640
#define HC_AUTOMATIC_FAR_DATA           643
#define HC_SS_ALWAYS_DS                 644	/* (inferred) */
#define HC_GENERATE_UNDERBARS           645
#define HC_LINE_NUMBERS_DEBUG_INFO      646
#define HC_DEBUG_INFO_IN_OBJS           647
#define HC_TREAT_ENUMS_AS_INTS          648
#define HC_FAST_FLOATING_POINT          649	/* (inferred) */
#define HC_SS_NEVER_DS                  650	/* (inferred) */
#define HC_MORE_CODE_HELP               651	/* (inferred) */
#define HC_PRE_COMPILED_HEADERS         652
#define HC_SS_BY_MODEL                  653
#define HC_GENERATE_COMDEFS             654
#define HC_FAST_HUGE_POINTERS           655
#define HC_FAR_DATA_THRESHOLD           656
#define HC_CPP_VIRTUAL_TABLES           657
#define HC_USE_CPP_COMPILER             661
#define HC_OUT_LINE_INLINE_FUNCTIONS    663
#define HC_CPP_HELP                     664
#define HC_FAR_VIRTUAL_TABLES           665
#define HC_REGISTER_OPTIMIZATION        667
#define HC_JUMP_OPTIMIZATION            668
#define HC_REGISTER_VARIABLES           701
#define HC_OPTIMIZE_FOR                 702
#define HC_OPTIMIZE_HELP                704
#define HC_NESTED_COMMENTS              705
#define HC_KEYWORDS                     706
#define HC_IDENTIFIER_LENGTH            710
#define HC_SOURCE_HELP                  711
#define HC_ERRORS_STOP_AFTER            712
#define HC_WARNINGS_STOP_AFTER          713
#define HC_DISPLAY_WARNINGS             715
#define HC_PORTABILITY                  719
#define HC_ANSI_VIOLATIONS              720
#define HC_CPP_WARNINGS                 721
#define HC_FREQUENT_ERRORS              722
#define HC_SHORT_MESSAGES_HELP          723	/* (inferred) */
#define HC_MESSAGES_HELP                724	/* (inferred) */
#define HC_PORTABILITY_HELP             731	/* (inferred) */
#define HC_ANSI_MORE                    726	/* (inferred) */
#define HC_ANSI_HELP                    739	/* (inferred) */
#define HC_MORE_ANSI_HELP               728	/* (inferred) */
#define HC_CPP_WARNINGS_HELP            763	/* (inferred) */
#define HC_FREQUENT_MORE                771
#define HC_FREQUENT_HELP                772	/* (inferred) */
#define HC_MORE_FREQUENT_HELP           773	/* (inferred) */
#define HC_NAME_OF_SEGMENT              785
#define HC_TRANSFER_EDIT                798
#define HC_TRANSFER_DELETE              799
#define HC_TRANSFER_HELP                800
#define HC_PROGRAM_TITLES_LIST          801
#define HC_PROGRAM_TITLE                802
#define HC_PROGRAM_PATH                 803
#define HC_COMMAND_LINE                 804
#define HC_HOT_KEY                      805
#define HC_TRANSFER_EDIT_NEW            806
#define HC_TRANSFER_EDIT_MODIFY         807
#define HC_TRANSFER_EDIT_HELP           808
#define HC_TRANSLATOR                   809
#define HC_BREAK_MAKE_ON                810
#define HC_GENERATE_IMPORT_LIBRARY      814
#define HC_CHECK_AUTO_DEPENDENCIES      820
#define HC_MAKE_HELP                    821
#define HC_MAP_FILE                     822
#define HC_INITIALIZE_SEGMENTS          826
#define HC_DEFAULT_LIBRARIES            827
#define HC_GRAPHICS_LIBRARY             832
#define HC_WARN_DUPLICATE_SYMBOLS       828
#define HC_NO_STACK_WARNING             829
#define HC_CASE_SENSITIVE_LINK          830
#define HC_CASE_SENSITIVE_EXPORTS       831
#define HC_LINKER_HELP                  843
#define HC_PACK_CODE_SEGMENTS           844
#define HC_CODE_PACK_SIZE               845
#define HC_SOURCE_DEBUGGING             853
#define HC_SEGMENT_ALIGNMENT            846
#define HC_DISPLAY_SWAPPING             856
#define HC_SHOW_INHERITED               859
#define HC_SHOW_METHODS                 860
#define HC_SHOW_DECIMAL                 861
#define HC_PROGRAM_HEAP_SIZE            864
#define HC_DEBUGGER_HELP                865
#define HC_INCLUDE_DIRECTORIES          866
#define HC_LIBRARY_DIRECTORIES          867
#define HC_OUTPUT_DIRECTORY             868
#define HC_DIRECTORIES_HELP             869
#define HC_SCREEN_SIZE                  871
#define HC_EDITOR_FILES                 873
#define HC_PREFERENCES_ENVIRONMENT      874
#define HC_PREFERENCES_DESKTOP          875
#define HC_PREFERENCES_PROJECT          876
#define HC_SOURCE_TRACKING              877
#define HC_SAVE_OLD_MESSAGES            884
#define HC_PREFERENCES_HELP             885
#define HC_SHORT_PREFERENCES_HELP       886	/* (inferred) */
#define HC_CREATE_BACKUP_FILES          887
#define HC_INSERT_MODE                  888
#define HC_AUTOINDENT_MODE              889
#define HC_USE_TAB_CHARACTER            890
#define HC_OPTIMAL_FILL                 891
#define HC_BACKSPACE_UNINDENTS          892
#define HC_CURSOR_THROUGH_TABS          893
#define HC_TAB_SIZE                     897
#define HC_DEFAULT_EXTENSION            898
#define HC_EDITOR_HELP                  899
#define HC_GROUP_UNDO                   894
#define HC_PERSISTENT_BLOCKS            895
#define HC_RIGHT_MOUSE_BUTTON           900
#define HC_MOUSE_DOUBLE_CLICK_LIST      901
#define HC_REVERSE_MOUSE_BUTTONS        902
#define HC_MOUSE_HELP                   903
#define HC_DESKTOP_HELP                 908
#define HC_SAVE_OPTIONS_ENVIRONMENT     928
#define HC_SAVE_OPTIONS_DESKTOP         929
#define HC_SAVE_OPTIONS_PROJECT         930
#define HC_SAVE_OPTIONS_HELP            931
#define HC_WINDOWS_LIST                 932
#define HC_WINDOW_LIST_DELETE           933
#define HC_WINDOW_LIST_HELP             934
#define HC_OUTPUT_DOS                   935
#define HC_OUTPUT_OVERLAID              935
#define HC_OUTPUT_WINDOWS               935
#define HC_OUTPUT_WINDOWS_DLL           935	/* (inferred) */
#define HC_WARNINGS                     322
#define HC_WARN_BBF                     326
#define HC_WARN_BEI                     336
#define HC_WARN_LIN                     361
#define HC_WARN_RET                     347
#define HC_WARN_NCI                     343
#define HC_WARN_INL                     349
#define HC_WARN_OBI                     325
#define HC_WARN_OFP                     353
#define HC_WARN_OVL                     354
#define HC_WARN_PIN                     355
#define HC_WARN_AMB                     322
#define HC_WARN_AMP                     337
#define HC_WARN_PAR                     351
#define HC_WARN_ASM                     324
#define HC_WARN_CLN                     329
#define HC_WARN_CPT                     367
#define HC_WARN_DEF                     371
#define HC_WARN_RNG                     332
#define HC_WARN_DUP                     345
#define HC_WARN_PIA                     323
#define HC_WARN_RVL                     352
#define HC_WARN_SIG                     344
#define HC_WARN_NOD                     369
#define HC_WARN_EFF                     350
#define HC_WARN_AUS                     372
#define HC_WARN_ILL                     356
#define HC_WARN_SUS                     368
#define HC_WARN_RCH                     360
#define HC_WARN_RPT                     359
#define HC_WARN_STV                     366
#define HC_WARN_BIG                     339
#define HC_WARN_UCP                     346
#define HC_WARN_USE                     331
#define HC_WARN_ZDI                     334
#define HC_WARN_STU                     370
#define HC_WARN_EXT                     338
#define HC_WARN_DPU                     358
#define HC_WARN_EAS                     335
#define HC_WARN_HID                     341
#define HC_WARN_NCF                     374
#define HC_WARN_PRO                     327
#define HC_WARN_CCC                     330
#define HC_WARN_DSZ                     333
#define HC_WARN_IBC                     340
#define HC_WARN_NST                     348
#define HC_WARN_PRE                     357
#define HC_WARN_LVC                     362
#define HC_WARN_VOI                     373
#define HC_WARN_IAS                     342
#define HC_COLORS                       500
#define HC_STARTUP                      501
#define HC_ACTIVE_FILE                  521
#define HC_CHDIR                        546
#define HC_REVERT                       547
#define HC_ADVANCED_CPP_HELP            666
#define HC_COMMON_SUBEXPRESSIONS        669
#define HC_OPTIMIZE_JUMPS               670
#define HC_GLOBAL_REGISTER_ALLOCATION   672
#define HC_INVARIANT_CODE_MOTION        673
#define HC_INDUCTION_VARIABLES          674
#define HC_DEAD_CODE_ELIMINATION        676
#define HC_COPY_PROPAGATION             677
#define HC_ASSUME_NO_POINTER_ALIASING   678
#define HC_INLINE_INTRINSIC_FUNCTIONS   679
#define HC_SMALLEST_CODE                680
#define HC_DEFAULT_OPTIMIZATIONS        682
#define HC_FASTEST_CODE                 683
#define HC_ADVANCED_CPP_OPTIONS         684
#define HC_MEMBER_POINTERS              685
#define HC_TEMPLATES                    689
#define HC_VIRTUAL_BASE_POINTERS        693
#define HC_DEEP_VIRTUAL_BASES           695
#define HC_PASCAL_MEMBERS               696
#define HC_MEMBER_POINTER_PRECISION     697
#define HC_CONSTRUCTOR_DISPLACEMENTS    698
#define HC_CLASS_VALUES_BY_REFERENCE    699
#define HC_VTABLE_POINTER_AT_END        700
#define HC_DISPLAY_MESSAGES             714
#define HC_FREQUENT_MORE_HELP           784
#define HC_CODE_GROUP                   786
#define HC_CODE_CLASS                   787
#define HC_DATA_SEGMENT                 788
#define HC_DATA_GROUP                   789
#define HC_DATA_CLASS                   790
#define HC_BSS_SEGMENT                  791
#define HC_BSS_GROUP                    792
#define HC_BSS_CLASS                    793
#define HC_FAR_DATA_SEGMENT             794
#define HC_FAR_DATA_GROUP               795
#define HC_FAR_DATA_CLASS               796
#define HC_NAMES_HELP                   797
#define HC_AFTER_COMPILING              817
#define HC_COMPRESS_DEBUG_INFO          825
#define HC_TURBO_VISION                 833
#define HC_LIBRARY_OBJECT_WINDOWS       834
#define HC_LIBRARY_RUN_TIME             838
#define HC_LIBRARY_CLASS                839
#define HC_SETTINGS                     841
#define HC_LIBRARIES                    842
#define HC_GENERATE_LIST_FILE           847
#define HC_CASE_SENSITIVE_LIBRARY       848
#define HC_PURGE_COMMENT_RECORDS        849
#define HC_CREATE_EXTENDED_DICTIONARY   850
#define HC_LIBRARY_PAGE_SIZE            851
#define HC_LIBRARIAN                    852
#define HC_SOURCE_DIRECTORIES           870
#define HC_COMMAND_SET                  879
#define HC_OVERWRITE_BLOCKS             896
#define HC_OPEN_WINDOWS                 909
#define HC_CLOSED_WINDOWS               910
#define HC_COLOR_GROUP                  911
#define HC_COLOR_ITEM                   912
#define HC_FOREGROUND                   913
#define HC_BACKGROUND                   914
#define HC_COLORS_HELP                  915
#define HC_SAVE_ENTIRE_PALETTE          916
#define HC_DUAL_MONITOR_MODE            917
#define HC_SNOW_CHECKING                918
#define HC_VIDEO_MODE                   919
#define HC_USE_EMS_MEMORY               922
#define HC_USE_EXTENDED_MEMORY          923
#define HC_SWAP_FILE_DRIVE              925
#define HC_STARTUP_HELP                 927
#define HC_LIBRARIES_HELP               940
#define HC_HELP_FILE                    941
#define HC_ACTIVE_FILE_HELP             944
#define HC_BROWSER_INFO_IN_OBJS         1403
#define HC_COMPILE_VIA_ASSEMBLER        1404
#define HC_GENERATE_ASSEMBLER_SOURCE    1405
#else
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

#endif
