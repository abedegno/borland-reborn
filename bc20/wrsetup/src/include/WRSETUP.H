/* WRSETUP.H: the numbers that WRSETUP.C and WRSETUP.RC share */
#define CMD_ABOUT       100     /* the menu */
#define CMD_SETTINGS    110
#define CMD_EXIT        111

#define ID_9600         101     /* the settings dialog */
#define ID_19200        102
#define ID_38400        103
#define ID_115000       104
#ifdef BC30
#define ID_COM1         401
#define ID_COM2         402
#define ID_BAUD_GROUP   100
#define ID_PORT_GROUP   400
#define ID_LINK_GROUP   200
#define ID_SERIAL       201
#define ID_NETWORK      202
#define ID_DIRECTORY_TEXT 800
#define ID_NAME_TEXT    900
#define ID_NAME         901
#else
#define ID_COM1         501
#define ID_COM2         502
#define ID_BAUD_GROUP   110
#define ID_PORT_GROUP   111
#endif
#define ID_QUIT         601
#define ID_CLOCK        701
#define ID_DIRECTORY    801

#define BAUD_38400      3       /* the rates that WREMOTE knows by a small number */
#define BAUD_115000     4

#define LINK_SERIAL     1       /* 3.0: how WREMOTE reaches the debugger */
#define LINK_NETWORK    2
