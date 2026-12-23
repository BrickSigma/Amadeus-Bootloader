#include "bootloader.h"

#include "console.h"
#include "disk.h"

void bootloader_main(BootloaderArgs *args, void *ret)
{
    (void)ret;

    // Initialize the CPU properly
    Bootloader_InitSystem();

    // Initialize the console to enable printing to the screen
    Console_Init(args);

    const char *PM_MSG = "bootloader_main running\n";
    Console_Print(PM_MSG);
    Console_Printf("Bytes per sector: %d\n\n", (int)args->bytes_per_sector);

    Console_Print("Loading LBA 0 and checking if it works...\n");

    // Load the sector into the buffer defined below
    uint8_t disk_buffer[2048];
    int status = load_lba_sectors(1, disk_buffer, 0, args);

    int value = *(int *)(disk_buffer + 508);
    Console_Printf("%p\nStatus: %d\n", value, status);

    return;
}