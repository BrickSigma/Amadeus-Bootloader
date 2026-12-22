#include <efi.h>
#include <efilib.h>

EFI_STATUS
EFIAPI
efi_main(EFI_HANDLE ImageHandle, EFI_SYSTEM_TABLE *SystemTable)
{
    (void)ImageHandle;
    EFI_STATUS Status;
    EFI_INPUT_KEY Key;

    /* Store the system table for future use in other functions */
    ST = SystemTable;
    BS = ST->BootServices;

    // Disable the watchdog timer
    BS->SetWatchdogTimer(0, 0, 0, NULL);

    /**
     * Locate the ConOut handle and interface that is linked directly to the GOP.
     * 
     * I had to do this since some firmwares (like my old Acer) map ConOut to the serial
     * interface instead of the GOP. This is only a temporary fix, I'll later migrate to
     * using a bitmap font in the GOP directly.
     */
    EFI_GUID GopGuid = EFI_GRAPHICS_OUTPUT_PROTOCOL_GUID;
    EFI_HANDLE *handles = NULL;
    UINTN count = 0;
    EFI_GUID TextGuid = EFI_SIMPLE_TEXT_OUTPUT_PROTOCOL_GUID;

    if (!EFI_ERROR(BS->LocateHandleBuffer(ByProtocol, &GopGuid, NULL, &count, &handles)))
    {
        for (UINTN i = 0; i < count; i++)
        {
            SIMPLE_TEXT_OUTPUT_INTERFACE *out;
            if (!EFI_ERROR(BS->HandleProtocol(handles[i], &TextGuid, (void **)&out)))
            {
                ST->ConOut = out;
                ST->ConsoleOutHandle = handles[i];
            }
        }
        BS->FreePool(handles);
    }

    /* Say hi */
    Status = ST->ConOut->OutputString(ST->ConOut, L"Hello World\r\n"); // EFI Applications use Unicode and CRLF, a la Windows

#ifdef __32BIT
    ST->ConOut->OutputString(ST->ConOut, L"Running 32-bit UEFI!\r\n");
#else
    ST->ConOut->OutputString(ST->ConOut, L"Running 64-bit UEFI!\r\n");
#endif

    /* Now wait for a keystroke before continuing, otherwise your
       message will flash off the screen before you see it.

        First, we need to empty the console input buffer to flush
        out any keystrokes entered before this point */
    Status = ST->ConIn->Reset(ST->ConIn, FALSE);
    if (EFI_ERROR(Status))
        return Status;

    /* Now wait until a key becomes available.  This is a simple
       polling implementation.  You could try and use the WaitForKey
       event instead if you like */
    while ((Status = ST->ConIn->ReadKeyStroke(ST->ConIn, &Key)) == EFI_NOT_READY)
        ;

    return Status;
}