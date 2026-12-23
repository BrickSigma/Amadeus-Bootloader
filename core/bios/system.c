#include "bootloader.h"

#include "interrupts.h"
#include "pic.h"

void Bootloader_InitSystem()
{
    // Initialize the IDT before anything else
    disable_interrupts();
    PIC_remap(0x20, 0x28);
    PIC_disable(); // Disable all PIC interrupts for now
    idt_init();
    enable_interrupts();
}