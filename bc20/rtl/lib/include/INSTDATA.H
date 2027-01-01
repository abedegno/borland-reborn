/* INSTDATA.H: a table that gives each program (task) that uses a DLL its own block of data */
#ifndef __INSTDATA_H
#define __INSTDATA_H

#include <windows.h>

const int DEFAULTINSTANCEDATATABLESIZE = 10;
const unsigned long INSTANCEDATASIGNATURE = 0x4E494246L;        /* "FBIN" */

class TInstanceDataBase;

/* an entry of the table; one that is free has the task 0 */
struct TInstanceDataEntry {
    HANDLE hTask;
    TInstanceDataBase far *pInstanceData;

    TInstanceDataEntry() { hTask = 0; pInstanceData = 0; }
};

/* What the blocks have in common: a signature at the beginning. Windows gives the number of a task that
   has ended to a new one, and the block of the old one may then be gone: the signature is how
   GetClientData() knows.
   match: the functions are on the lines where Borland had them (INSTDATA.CPP says more) */








class TInstanceDataBase {
public:
    unsigned long Signature;

    TInstanceDataBase() { Signature = INSTANCEDATASIGNATURE; }

    int Verify() { return Signature == INSTANCEDATASIGNATURE; }         /* is this a block? */
};

class TInstanceDataTable {
public:
    int NumEntries;
    TInstanceDataEntry far *Table;

    TInstanceDataTable(int InitialCount = DEFAULTINSTANCEDATATABLESIZE);
    static TInstanceDataEntry far *AllocTable(int Count);
    static void FreeTable(TInstanceDataEntry far *pTable);
    virtual TInstanceDataBase far *NewEntry() = 0;      /* makes a block */
    int AddEntry(HANDLE hTask, TInstanceDataBase far *pClientData);
    int DeleteEntry(HANDLE hTask, TInstanceDataBase far *pClientData);
    TInstanceDataBase far *GetClientData(HANDLE hTask);
    TInstanceDataEntry far *GrowTable(int Increment);
};

#endif
