/* opts: -v -Vs -WDE -2 -O1 -U_BUILDRTLDLL */
/* library: BC30RTL */
/* INSTDATA.CPP: the table of the blocks of data, one for each task that uses the DLL.

   match: the DLL has debugging information for this file, INSTDATA.H, RTLDATA.CPP and RTLMAIN.C, and with it the number of
   every line that makes code. Each statement is on the line where Borland had it, and the #include lines are in Borland's
   order, which the list of the types shows. That is why there are more blank lines than elsewhere. */
#include <windows.h>
#include <dos.h>
#include <mem.h>
#include <stdlib.h>
#include "instdata.h"

/* makes a table with room for InitialCount tasks */









TInstanceDataTable::TInstanceDataTable(int InitialCount)
{
    if (InitialCount != 0)
        Table = AllocTable(InitialCount);

    if (Table != 0)
        NumEntries = InitialCount;
    else
        NumEntries = 0;
}









/* Puts a task's block in the table: in its own entry if it has one, or the first that is free, or
   a larger table. 1, or 0 if there is no memory */
int TInstanceDataTable::AddEntry(HANDLE hTask, TInstanceDataBase far *pClientData)
{

    TInstanceDataEntry far *pFreeEntry = 0;
    TInstanceDataEntry far *pEntry;


    for (pEntry = Table; pEntry < Table + NumEntries;
         pEntry++) {

        if (pEntry->hTask == hTask) {
found:
            pEntry->pInstanceData = pClientData;
            return 1;
        }

        /* the first free entry, in case there is none for the task */
        if (pFreeEntry == 0 && pEntry->hTask == 0)
            pFreeEntry = pEntry;
    }

    /* AddEntry() goes back into the loop with the entry it takes: see
       GrowTable() for what is wrong with that of a larger table */


    if ((pEntry = pFreeEntry != 0 ? pFreeEntry : GrowTable(DEFAULTINSTANCEDATATABLESIZE)) != 0) {

        pEntry->hTask = hTask; goto found;

    }


    return 0;
}
/* frees the entry of a task's block; 0 if there is none */
int TInstanceDataTable::DeleteEntry(HANDLE hTask, TInstanceDataBase far *pClientData)
{
    TInstanceDataEntry far *pEntry;
    for (pEntry = Table; pEntry < Table + NumEntries;
         pEntry++)

        if (pEntry->hTask == hTask && pEntry->pInstanceData == pClientData) {

            pEntry->hTask = 0;
            pEntry->pInstanceData = 0;
            return 1;
        }

    return 0;
}
/* makes the table larger by Increment entries; gives the larger table. bug: below */
TInstanceDataEntry far *TInstanceDataTable::GrowTable(int Increment)
{
    int OldNumEntries = NumEntries;
    TInstanceDataEntry far *OldInstanceDataTable = Table;

    NumEntries = NumEntries + Increment;

    Table = AllocTable(NumEntries);


    _fmemcpy(Table, OldInstanceDataTable,
             OldNumEntries * sizeof(TInstanceDataEntry));

    FreeTable(OldInstanceDataTable);
    /* bug: AddEntry() takes this for a free entry, and it is the one that the first
       task has: that task gets a new block of data the next time it asks */
    return Table;
}
/* the block of a task; makes one if it has none, or if Windows freed it with the task that had the number before */
TInstanceDataBase far *TInstanceDataTable::GetClientData(HANDLE hTask)
{
    TInstanceDataBase far *InstanceDataPtr;
    unsigned Temp;
    TInstanceDataEntry far *pEntry;
    for (pEntry = Table; pEntry < Table + NumEntries;
         pEntry++)

        if (pEntry->hTask == hTask) {

            InstanceDataPtr = pEntry->pInstanceData;
            Temp = FP_SEG(InstanceDataPtr);

            asm lar ax, Temp                    /* is it a segment, and of data? */
            asm jnz gone

            asm and ax, 800h
            asm jnz gone

            if (InstanceDataPtr->Verify())
                return InstanceDataPtr;

            /* the block has gone */
gone:
            return pEntry->pInstanceData = NewEntry();
        }


    InstanceDataPtr = NewEntry();
    AddEntry(hTask, InstanceDataPtr);
    return InstanceDataPtr;
}
/* makes a table of Count entries, all free, on the DLL's own heap */
TInstanceDataEntry far *TInstanceDataTable::AllocTable(int Count)
{
    TInstanceDataEntry far *pTable;
    pTable = (TInstanceDataEntry far *)
        LocalLock(
            LocalAlloc(LMEM_ZEROINIT, Count * sizeof(TInstanceDataEntry)));
    return pTable;
}
/* bug: LocalUnlock() gives 0 when nothing holds the block any more, so that it is never freed */
void TInstanceDataTable::FreeTable(TInstanceDataEntry far *pTable)
{
    HANDLE hMem = LocalHandle((WORD)pTable);
    if (LocalUnlock(hMem))
        LocalFree(hMem);
}
