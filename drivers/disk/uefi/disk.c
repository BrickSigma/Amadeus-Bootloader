#include "disk.h"

uint8_t load_lba_sector(
    uint16_t read_sectors,
    uint16_t offset,
    uint16_t segment,
    uint32_t lba_high,
    uint32_t lba_low,
    uint8_t drive_number)
{
    // TODO: implement disk driver for UEFI
    (void)read_sectors;
    (void)offset;
    (void)segment;
    (void)lba_high;
    (void)lba_low;
    (void)drive_number;
    return 0;
}