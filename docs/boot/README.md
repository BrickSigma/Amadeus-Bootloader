# Boot Documentation
The bootloader is designed to support both BIOS and UEFI in mind, allowing it to boot an operating system on both legacy and modern computers. This has a direct impact on the structure of the boot folder, which is discussed further below.

## Contents
- [Folder Structure](#folder-structure)
- [How the Entrypoints Work](#how-the-entrypoints-work)

## Folder Structure
The `boot/` folder contains the following subfolders and files:

```
boot/
├── bios/
└── uefi/
```

- `bios/` - contains the entrypoint code for legacy BIOS systems
- `uefi/` - contains the entrypoint code for modern UEFI systems

## How the Entrypoints Work
Both the BIOS and UEFI folders have a makefile target labeled `entrypoint` defined. The [module.mk](../../boot/module.mk) file includes either one of the folders depending on the firmware (BIOS or UEFI) when building the bootloader, and the entrypoint targets will build:
- A first and second stage bootloader for BIOS systems,
- A UEFI application for UEFI systems.

Both of these are linked to the other modules/folders, like the `core` module which houses the main logic for the bootloader, or `drivers` for shared drivers. At the end of each entrypoint application, a call is made to `bootloader_main` (defined in [core/bootloader.c](../../core/bootloader.c)) which handles the actual bootloader workflow.

In short, the entrypoints have one role: initialize the system to a known state that can run `bootloader_main` when called. For BIOS, it means setting up protected mode, and for UEFI, all it needs to do is jump straight to the main function.