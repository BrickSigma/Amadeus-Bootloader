#ifndef __BOOTLOADER_H
#define __BOOTLOADER_H

#include <stdint.h>

/**
 * Parameters passed by UEFI to the bootloader
 */
typedef struct __attribute__((packed)) UEFIBootloaderArgs
{
    void *ImageHandle;     // The `EFI_HANDLE` of the ImageHandle passed into `efi_main`
    void *SystemTable;     // The `EFI_SYSTEM_TABLE` of the SystemTable passed into `efi_main`
    void *BlockIOProtocol; // The block I/O protocol pointer for the current block device
} UEFIBootloaderArgs;

/**
 * Parameters passed into the bootloader entrypoint from both BIOS and UEFI
 */
typedef struct __attribute__((packed)) BootloaderArgs
{
    uint8_t boot_drive;        // The driver number passed by the BIOS
    uint32_t bytes_per_sector; // Bytes per sector count (used for disk access)
    UEFIBootloaderArgs *uefi;  // UEFI specific arguments passed into the bootloader
} BootloaderArgs;

/**
 * Entrypoint to the bootloader C code
 */
void bootloader_main(BootloaderArgs *args, void *ret);

/**
 * Used to initialize the CPU to a stable state.
 *
 * This is primarily needed on BIOS for setting up the interrupts
 * as it isn't done in the second stage. Any specific stuff for UEFI
 * can also be enabled here, though it's unlikely.
 */
void Bootloader_InitSystem();

#endif // __BOOTLOADER_H