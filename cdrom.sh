#!/bin/bash

# The following shell script is used to create an El-Torito compatible ISO image
# that can be burned onto a CD or USB stick. 

# It takes the output of the BIOS bootloader and UEFI application (both 32 and 64 bit versions)
# and compiles them into a single bootable drive.

# Handle arguments passed in
PREFIX=$1
OUTPUT_IMG=$2

echo $PREFIX $OUTPUT_IMG

# Aliased names for all CMake build files
BOOTLOADER=${PREFIX}/bios/boot/bios/boot/boot.bin
SECOND_STAGE=${PREFIX}/bios/boot/bios/stage2/second_stage.bin

CDROM_DIR=${PREFIX}/isodir

# Create the isodir structure
mkdir -p ${CDROM_DIR}
mkdir -p ${CDROM_DIR}/BOOT

# Copy files to bootloader
cp ${BOOTLOADER} ${CDROM_DIR}/BOOT/BOOT.BIN
cp ${SECOND_STAGE} ${CDROM_DIR}/BOOT/STAGE2.BIN

xorriso -as mkisofs -o ${OUTPUT_IMG} -V AMADEUS -R \
        -b BOOT/BOOT.BIN \
        -no-emul-boot \
        -boot-load-size 4 \
        -isohybrid-mbr ${BOOTLOADER} \
        ${CDROM_DIR}