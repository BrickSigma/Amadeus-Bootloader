#include "disk.h"

#include <efi.h>

uint64_t load_lba_sectors(
    uint16_t read_sectors,
    void *buffer,
    uint64_t lba,
    BootloaderArgs *args)
{
    UINTN buffer_size = read_sectors * args->bytes_per_sector;
    EFI_BLOCK_IO_PROTOCOL *block_io = args->uefi->BlockIOProtocol;
    
    EFI_STATUS status = block_io->ReadBlocks(
        block_io,
        block_io->Media->MediaId,
        lba,
        buffer_size,
        buffer
    );

    return status;
}