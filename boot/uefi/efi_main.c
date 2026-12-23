#include <efi.h>
#include <efilib.h>

#include "bootloader.h"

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

#ifdef __32BIT
    ST->ConOut->OutputString(ST->ConOut, L"Running 32-bit UEFI!\r\n");
#else
    ST->ConOut->OutputString(ST->ConOut, L"Running 64-bit UEFI!\r\n");
#endif

    /**
     * The first part in the UEFI entrypoint is to identify the block device that was used to boot the image
     * and get the block size which both need to be passed into the bootloader_main function.
     */

    // Load the image protocol/interface for the loaded image
    EFI_GUID LoadedImageGuid = EFI_LOADED_IMAGE_PROTOCOL_GUID;
    EFI_LOADED_IMAGE_PROTOCOL *LoadedImage = NULL;
    Status = BS->HandleProtocol(ImageHandle, &LoadedImageGuid, (void **)&LoadedImage);
    if (EFI_ERROR(Status))
    {
        ST->ConOut->OutputString(ST->ConOut, L"Could not load the image protocol!\r\n");
        return Status;
    }

    // Now find the block I/O protocol
    EFI_GUID BlockIOGuid = EFI_BLOCK_IO_PROTOCOL_GUID;
    EFI_BLOCK_IO_PROTOCOL *BlockIO = NULL;
    Status = BS->HandleProtocol(LoadedImage->DeviceHandle, &BlockIOGuid, (void **)&BlockIO);
    if (EFI_ERROR(Status))
    {
        ST->ConOut->OutputString(ST->ConOut, L"Could not load the block I/O protocol!\r\n");
        return Status;
    }

    UINT32 BlockSize = BlockIO->Media->BlockSize;
    if (BlockSize == 2048)
    {
        ST->ConOut->OutputString(ST->ConOut, L"Running from a CD\r\n");
    }
    else if (BlockSize == 512)
    {
        ST->ConOut->OutputString(ST->ConOut, L"Running from a HDD\r\n");
    }
    else
    {
        ST->ConOut->OutputString(ST->ConOut, L"Can't tell what disk is being used...\r\n");
    }

    UEFIBootloaderArgs uefi_args;
    uefi_args.ImageHandle = ImageHandle;
    uefi_args.SystemTable = SystemTable;
    uefi_args.BlockIOProtocol = BlockIO;
    
    BootloaderArgs args;
    args.boot_drive = 0;
    args.bytes_per_sector = BlockSize;
    args.uefi = &uefi_args;

    // Call the main bootloader
    bootloader_main(&args, NULL);

    ST->ConOut->OutputString(ST->ConOut, L"Exited from bootloader_main\r\n");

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