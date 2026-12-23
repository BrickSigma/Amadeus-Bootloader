#ifndef _DISK_H
#define _DISK_H

#include "bootloader.h"

#include <stdint.h>

/**
 * Block I/O abstraction for reading sectors from the boot drive.
 * 
 * This function wraps around both the BIOS interrupt interface and UEFI
 * block I/O protocols.
 * 
 * - Under BIOS, INT 0x13, AH=0x42 is called to load N sectors from disk by entering
 * real mode to call the BIOS interrupt internally.
 * 
 * - Under UEFI, the block I/O protocol is used to read sectors from the disk.
 * 
 * @return `0` on success, and the error status number on failure, which depends on
 * whether it's run on BIOS or UEFI.
 */
uint64_t load_lba_sectors(
    uint16_t read_sectors, // The number of sectors to read from disk
    void *buffer,          // The buffer to read the data into. This must be equal to `read_sectors * args->bytes_per_sector`
    uint64_t lba,          // Starting LBA to read from disk
    BootloaderArgs *args   // Bootloader arguments for BIOS and UEFI specific information
);

#endif // _DISK_H