#!/bin/bash

# The following shell script is used to create an El-Torito compatible ISO image
# that can be burned onto a CD or USB stick. 

# It takes the output of the BIOS bootloader and UEFI application (both 32 and 64 bit versions)
# and compiles them into a single bootable drive.

# Handle arguments passed in
PREFIX=$1
OUTPUT_IMG=$2

echo $PREFIX $OUTPUT_IMG

# Aliased names for all build files
BOOTLOADER=${PREFIX}/bios/boot/bios/boot/boot.bin
SECOND_STAGE=${PREFIX}/bios/boot/bios/stage2/second_stage.bin

FAT_IMG=${PREFIX}/fat.img
UEFI32_APP=${PREFIX}/uefi32/boot/uefi/BOOTIA32.EFI
UEFI64_APP=${PREFIX}/uefi64/boot/uefi/BOOTx64.EFI

CDROM_DIR=${PREFIX}/isodir

# Create the isodir structure
mkdir -p ${CDROM_DIR}
mkdir -p ${CDROM_DIR}/BOOT

# Copy BIOS files to isodir
cp ${BOOTLOADER} ${CDROM_DIR}/BOOT/BOOT.BIN
cp ${SECOND_STAGE} ${CDROM_DIR}/BOOT/STAGE2.BIN

# Create a FAT 32 disk image for the UEFI application
dd if=/dev/zero of=${FAT_IMG} bs=1M count=35
mkfs.fat -F 32 -s 1 ${FAT_IMG} -n AMADEUS_EFI
mmd -i ${FAT_IMG} ::/EFI
mmd -i ${FAT_IMG} ::/EFI/BOOT
mcopy -i ${FAT_IMG} ${UEFI32_APP} ::/EFI/BOOT
mcopy -i ${FAT_IMG} ${UEFI64_APP} ::/EFI/BOOT
cp ${FAT_IMG} ${CDROM_DIR}

xorriso -as mkisofs -o ${OUTPUT_IMG} -V AMADEUS -R \
        -b BOOT/BOOT.BIN \
        -no-emul-boot \
        -boot-load-size 1 \
        -isohybrid-mbr ${BOOTLOADER} \
        -eltorito-alt-boot \
        -isohybrid-gpt-basdat -part_like_isohybrid \
        -e fat.img  \
        -no-emul-boot \
        ${CDROM_DIR}