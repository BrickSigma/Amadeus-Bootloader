#include "bootloader.h"

#include "console.h"
#include "disk.h"

void bootloader_main(BootloaderArgs *args, void *ret)
{
    (void)ret;

    uint8_t drive_number = args->boot_drive;

    // Initialize the CPU properly
    Bootloader_InitSystem();

    // Initialize the console to enable printing to the screen
    Console_Init(args);

    const char *PM_MSG = "bootloader_main running\n";
    Console_Print(PM_MSG);
    Console_Printf("Boot drive number: %p\nBytes per sector: %d\n", (int)args->boot_drive, (int)args->bytes_per_sector);

    Console_Print("Loading LBA 0 and checking if it works...\n");

    int status = load_lba_sector(1, 0, 0x7d00, 0, 0, drive_number);

    int value = *(int *)(0x7d000 + 508);
    Console_Printf("%p\nStatus: %d\n", value, status);

    return;
}