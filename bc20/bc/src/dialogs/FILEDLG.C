/* target: ovr142 */
/* opts: -mm -p -Y -O -Z -d -y -zRFILEDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* in 3.0: 87 at 0000 */
/* opts in 3.0: -mm -zRFILEDLG_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* FILEDLG.C: dialogs that ask for a file or a directory */
#include "DIALOG.H"
#include "HELPNUMS.H"
#include "HINTS.H"
#include "DLGFUNCS.H"
#include "DIALOGS.H"
#include "FILENAME.H"

/* ---- File|Open */
#ifdef BC30
static char pathText[80] = " ";
#else
static char pathText[PATH_SIZE] = " ";
#endif
caption pathTitle = { 1, 16, 47, pathText };

static char filenameExtText[] = " FILENAME.EXT ";
caption filenameExtTitle = { 1, 17, 15, filenameExtText };

static char sampleSizeText[] = "32000000 ";
caption fileSizeTitle = { 16, 17, 10, sampleSizeText };

static char sampleDateText[] = "Jan 24,1950 ";
caption fileDateTitle = { 26, 17, 13, sampleDateText };

static char sampleTimeText[] = "12:00pm ";
caption fileTimeTitle = { 39, 17, 9, sampleTimeText };

static char openText[] = " ~Open    ";
button openFileOpen = { { 36, 3, 0, HC_OPEN_FILE_OPEN, hintOpenFileOpen }, openText, pressedOpen };

static char replaceText[] = " ~Replace ";
button openFileReplace = { { 36, 6, 0, HC_OPEN_FILE_REPLACE, hintOpenFileReplace }, replaceText, pressedReplace };

static char openFileCancelText[] = " Cancel  ";
static button openFileCancel = { { 36, 11, 0, HC_CANCEL, hintCancel }, openFileCancelText, pressedCancel };

static char openFileHelpText[] = " Help    ";
button openFileHelp = { { 36, 14, 0, HC_OPEN_FILE_HELP, hintDialogHelp }, openFileHelpText, pressHelp };
static drawnControl openFileDrawn = { showFileInfoLater, 0 };

static char nameText[] = "~Name                        ";
static caption nameTitle = { 3, 2, 0, nameText };
inputField nameField = { { 3, 3, 28, HC_FILE_NAME, hintFileName },
	0, 0, 8, checkFile, IF_CAPITALS, &nameTitle };

static char filesText[] = "~Files                          ";
static caption filesTitle = { 1, 0, 0, filesText };
listBox filesList = { { LIST_SHAPE(3, 5, 31, 8, WF_COLUMNS), HC_FILE_LIST, hintFileList,
	  listTreeLine, &filesTitle } };
static control openFileControls[] = {
	{ CK_DRAWN, &openFileDrawn },
	{ CK_INPUT, &nameField },
	{ CK_FILES, &filesList },
	{ CK_BUTTON, &openFileOpen },
	{ CK_BUTTON, &openFileReplace },
	{ CK_BUTTON, &openFileCancel },
	{ CK_BUTTON, &openFileHelp },
	{ CK_TEXT9, &pathTitle },
	{ CK_TEXT9, &filenameExtTitle },
	{ CK_TEXT9, &fileSizeTitle },
	{ CK_TEXT9, &fileDateTitle },
	{ CK_TEXT9, &fileTimeTitle }
};

#ifdef BC30
static char openFileWindowTitle[] = " Open a File ";
#else
static char openFileWindowTitle[] = " Load a File ";
#endif
dialog openFileDialog = { DIALOG_SHAPE(openFileWindowTitle, 47, 17),
	&openFileOpen, 12, openFileControls };

/* ---- the debugger does not find a source file */
static button findSourceOk = { { 36, 3, 0, HC_OK, hintOk }, okText, pressedOkWithFile };

static char cantFindSourceFileText[] = "~Can't Find Source File         ";
static caption cantFindSourceFileTitle = { 3, 2, 0, cantFindSourceFileText };
static inputField cantFindSourceFileField = { { 3, 3, 31, HC_FILE_NAME, hintFileName },
	0, 0, 0, checkFile, IF_CAPITALS, &cantFindSourceFileTitle };

static char ignoreText[] = " ~Ignore ";
static button findSourceIgnore = { { 36, 6, 0, HC_OK, hintOk }, ignoreText, pressedWithout };
static control findSourceControls[] = {
	{ CK_DRAWN, &openFileDrawn },
	{ CK_INPUT, &cantFindSourceFileField },
	{ CK_FILES, &filesList },
	{ CK_BUTTON, &findSourceOk },
	{ CK_BUTTON, &findSourceIgnore },
	{ CK_BUTTON, &openFileCancel },
	{ CK_BUTTON, &openFileHelp },
	{ CK_TEXT9, &pathTitle },
	{ CK_TEXT9, &filenameExtTitle },
	{ CK_TEXT9, &fileSizeTitle },
	{ CK_TEXT9, &fileDateTitle },
	{ CK_TEXT9, &fileTimeTitle }
};

static char findSourceWindowTitle[] = " Load Source File ";
dialog findSourceDialog = { DIALOG_SHAPE(findSourceWindowTitle, 47, 17),
	&findSourceOk, 12, findSourceControls };

/* ---- File|Save as */
static char saveFileAsText[] = "~Save File As                   ";
static caption saveFileAsTitle = { 3, 2, 0, saveFileAsText };
static inputField saveFileAsField = { { 3, 3, 31, HC_FILE_NAME, hintFileName },
	0, 0, 0, checkFile, IF_CAPITALS, &saveFileAsTitle };
static control saveAsControls[] = {
	{ CK_DRAWN, &openFileDrawn },
	{ CK_INPUT, &saveFileAsField },
	{ CK_FILES, &filesList },
	{ CK_BUTTON, &findSourceOk },
	{ CK_BUTTON, &openFileCancel },
	{ CK_BUTTON, &openFileHelp },
	{ CK_TEXT9, &pathTitle },
	{ CK_TEXT9, &filenameExtTitle },
	{ CK_TEXT9, &fileSizeTitle },
	{ CK_TEXT9, &fileDateTitle },
	{ CK_TEXT9, &fileTimeTitle }
};

static char saveAsWindowTitle[] = " Save File As ";
dialog saveAsDialog = { DIALOG_SHAPE(saveAsWindowTitle, 47, 17),
	&findSourceOk, 11, saveAsControls };

/* ---- Project|Open project */
#ifdef BC30
static char loadProjectFileText[] = "~Open Project File              ";
#else
static char loadProjectFileText[] = "~Load Project File              ";
#endif
static caption loadProjectFileTitle = { 3, 2, 0, loadProjectFileText };
static inputField loadProjectFileField = { { 3, 3, 31, HC_FILE_NAME, hintFileName },
	0, 0, 0, checkFile, IF_CAPITALS, &loadProjectFileTitle };
static control openProjectControls[] = {
	{ CK_DRAWN, &openFileDrawn },
	{ CK_INPUT, &loadProjectFileField },
	{ CK_FILES, &filesList },
	{ CK_BUTTON, &findSourceOk },
	{ CK_BUTTON, &openFileCancel },
	{ CK_BUTTON, &openFileHelp },
	{ CK_TEXT9, &pathTitle },
	{ CK_TEXT9, &filenameExtTitle },
	{ CK_TEXT9, &fileSizeTitle },
	{ CK_TEXT9, &fileDateTitle },
	{ CK_TEXT9, &fileTimeTitle }
};

#ifdef BC30
static char openProjectWindowTitle[] = " Open Project File ";
#else
static char openProjectWindowTitle[] = " Load Project File ";
#endif
dialog openProjectDialog = { DIALOG_SHAPE(openProjectWindowTitle, 47, 17),
	&findSourceOk, 11, openProjectControls };

/* ---- read a block from a file */
static char readBlockFromText[] = "~Read Block From                ";
static caption readBlockFromTitle = { 3, 2, 0, readBlockFromText };
static inputField readBlockFromField = { { 3, 3, 31, HC_FILE_NAME, hintFileName },
	0, 0, 0, checkFile, IF_CAPITALS, &readBlockFromTitle };
static control readBlockControls[] = {
	{ CK_DRAWN, &openFileDrawn },
	{ CK_INPUT, &readBlockFromField },
	{ CK_FILES, &filesList },
	{ CK_BUTTON, &findSourceOk },
	{ CK_BUTTON, &openFileCancel },
	{ CK_BUTTON, &openFileHelp },
	{ CK_TEXT9, &pathTitle },
	{ CK_TEXT9, &filenameExtTitle },
	{ CK_TEXT9, &fileSizeTitle },
	{ CK_TEXT9, &fileDateTitle },
	{ CK_TEXT9, &fileTimeTitle }
};

static char readBlockWindowTitle[] = " Read Block From File ";
dialog readBlockDialog = { DIALOG_SHAPE(readBlockWindowTitle, 47, 17),
	&findSourceOk, 11, readBlockControls };

/* ---- write a block to a file */
static char writeBlockToText[] = "~Write Block To                 ";
static caption writeBlockToTitle = { 3, 2, 0, writeBlockToText };
static inputField writeBlockToField = { { 3, 3, 31, HC_FILE_NAME, hintFileName },
	0, 0, 0, checkFile, IF_CAPITALS, &writeBlockToTitle };
static control writeBlockControls[] = {
	{ CK_DRAWN, &openFileDrawn },
	{ CK_INPUT, &writeBlockToField },
	{ CK_FILES, &filesList },
	{ CK_BUTTON, &findSourceOk },
	{ CK_BUTTON, &openFileCancel },
	{ CK_BUTTON, &openFileHelp },
	{ CK_TEXT9, &pathTitle },
	{ CK_TEXT9, &filenameExtTitle },
	{ CK_TEXT9, &fileSizeTitle },
	{ CK_TEXT9, &fileDateTitle },
	{ CK_TEXT9, &fileTimeTitle }
};

static char writeBlockWindowTitle[] = " Write Block to File ";
dialog writeBlockDialog = { DIALOG_SHAPE(writeBlockWindowTitle, 47, 17),
	&findSourceOk, 11, writeBlockControls };

/* ---- a name for a NONAME file that is saved */
#ifdef BC30
static char saveEditorFileAsText[] = "~Save File As                   ";
#else
static char saveEditorFileAsText[] = "~Save Editor File As            ";
#endif
static caption saveEditorFileAsTitle = { 3, 2, 0, saveEditorFileAsText };
static inputField saveEditorFileAsField = { { 3, 3, 31, HC_FILE_NAME, hintFileName },
	0, 0, 0, checkFile, IF_CAPITALS, &saveEditorFileAsTitle };
static control saveFileControls[] = {
	{ CK_DRAWN, &openFileDrawn },
	{ CK_INPUT, &saveEditorFileAsField },
	{ CK_FILES, &filesList },
	{ CK_BUTTON, &findSourceOk },
	{ CK_BUTTON, &openFileCancel },
	{ CK_BUTTON, &openFileHelp },
	{ CK_TEXT9, &pathTitle },
	{ CK_TEXT9, &filenameExtTitle },
	{ CK_TEXT9, &fileSizeTitle },
	{ CK_TEXT9, &fileDateTitle },
	{ CK_TEXT9, &fileTimeTitle }
};

#ifdef BC30
static char saveFileWindowTitle[] = " Save File As ";
#else
static char saveFileWindowTitle[] = " Save Editor File ";
#endif
dialog saveFileDialog = { DIALOG_SHAPE(saveFileWindowTitle, 47, 17),
	&findSourceOk, 11, saveFileControls };

/* ---- File|Change dir */
static char directoryNameText[] = "~Directory Name            ";
static caption directoryNameTitle = { 3, 2, 0, directoryNameText };
inputField directoryNameField = { { 3, 3, 26, HC_FILE_NAME, hintDirectoryName },
	0, 0, 4, takePathName, IF_CAPITALS, &directoryNameTitle };

static char directoryTreeText[] = "Directory ~Tree            ";
static caption directoryTreeTitle = { 1, 0, 0, directoryTreeText };
listBox directoryTreeList = { { LIST_SHAPE(3, 5, 25, 9, WF_LIST), HC_DIRECTORY_TREE_LIST, hintDirectoryTreeList,
	  listTreeLine, &directoryTreeTitle } };

static char chdirText[] = " ~Chdir  ";
static char revertText[] = " ~Revert ";
button changeDirOk = { { 31, 5, 0, HC_CHANGE_DIR_OK, hintOk }, okText, pressedOkForChdir };
#ifdef BC30
button changeDirChdir = { { 31, 8, 0, HC_CHDIR, hintChdir }, chdirText, pressedChdirButton };
#else
button changeDirChdir = { { 31, 8, 0, HC_CHANGE_DIR_OK, hintChdir }, chdirText, pressedChdirButton };
#endif
#ifdef BC30
static button changeDirRevert = { { 31, 11, 0, HC_REVERT, hintRevert }, revertText, revertPressed };
#else
static button changeDirRevert = { { 31, 11, 0, HC_CANCEL, hintRevert }, revertText, revertPressed };
#endif
static button changeDirHelp = { { 31, 14, 0, HC_CHANGE_DIR_HELP, hintDialogHelp }, helpText, pressHelp };
static control changeDirControls[] = {
	{ CK_INPUT, &directoryNameField },
	{ CK_LIST, &directoryTreeList },
	{ CK_BUTTON, &changeDirOk },
	{ CK_BUTTON, &changeDirChdir },
	{ CK_BUTTON, &changeDirRevert },
	{ CK_BUTTON, &changeDirHelp }
};

static char changeDirWindowTitle[] = " Change Directory ";
dialog changeDirDialog = { DIALOG_SHAPE(changeDirWindowTitle, 41, 15),
	&changeDirOk, 6, changeDirControls };

/* ---- Project|Add item */
static drawnControl addItemDrawn = { startAddDialog, 0 };

static char addText[] = " ~Add     ";
#ifdef TC101
static button addItemAdd = { { 36, 6, 0, HC_OK, hintOk }, addText, pressedAddButton };
#else
static button addItemAdd = { { 36, 6, 0, HC_ADD_ITEM_ADD, hintAdd }, addText, pressedAddButton };
#endif

#ifdef TC101
static char addItemNameText[] = "~Name";
static caption addItemNameTitle = { 3, 2, 0, addItemNameText };
#else
static char doneText[] = " ~Done    ";
static button addItemDone = { { 36, 11, 0, HC_ADD_ITEM_DONE, hintAddItemDone }, doneText, pressedCancel };
static caption addItemNameTitle = { 3, 2, 0, nameText };
#endif
inputField addItemNameField = { { 3, 3, 28, HC_FILE_NAME, hintFileName },
	0, 0, 8, checkFile, IF_CAPITALS, &addItemNameTitle };
static control addItemControls[] = {
	{ CK_DRAWN, &addItemDrawn },
	{ CK_DRAWN, &openFileDrawn },
	{ CK_INPUT, &addItemNameField },
	{ CK_FILES, &filesList },
	{ CK_BUTTON, &addItemAdd },
#ifdef TC101
	{ CK_BUTTON, &openFileCancel },
#else
	{ CK_BUTTON, &addItemDone },
#endif
	{ CK_BUTTON, &openFileHelp },
	{ CK_TEXT9, &pathTitle },
	{ CK_TEXT9, &filenameExtTitle },
	{ CK_TEXT9, &fileDateTitle },
	{ CK_TEXT9, &fileTimeTitle },
	{ CK_TEXT9, &fileSizeTitle }
};

#ifdef BC30
static char addItemWindowTitle[] = " Add to Project List ";
#else
static char addItemWindowTitle[] = " Add Item to Project List ";
#endif
dialog addItemDialog = { DIALOG_SHAPE(addItemWindowTitle, 47, 17),
	&addItemAdd, 12, addItemControls, leaveAddItem };
