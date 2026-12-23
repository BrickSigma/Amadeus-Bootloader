/**
 * Cosnole driver header
 */

#ifndef __CONSOLE_H
#define __CONSOLE_H

#include "bootloader.h"

#include <stdint.h>

/**
 * Struct representing the console's cursor position
 */
typedef struct __attribute__((packed)) Console_Cursor
{
    int row;
    int col;
} Console_Cursor;

/**
 * Console color attributes
 */
typedef enum Console_ColorAttribute
{
    BLACK,
    BLUE,
    GREEN,
    CYAN,
    RED,
    MAGENTA,
    BROWN,
    WHITE,
    GRAY,
    BRIGHT_BLUE,
    BRIGHT_GREEN,
    BRIGHT_CYAN,
    BRIGHT_RED,
    BRIGHT_MAGENTA,
    YELLOW,
    BRIGHT_WHITE,
} Console_ColorAttribute;

/**
 * Initialize the console so that it is ready to output to the screen and also clears the screen.
 * 
 * This is needed only on UEFI systems as BIOS can rely on the text mode VGA framebuffer.
 * It initializes the GOP on UEFI to output 80x25 grid of characters, similar to BIOS for simplicity.
 */
void Console_Init(BootloaderArgs *args);

// Set the cursor position
void Console_SetCursor(Console_Cursor cursor);

// Get the current cursor position
Console_Cursor Console_GetCursor(void);

// Set the foreground and background color attributes
void Console_SetColorAttributes(Console_ColorAttribute fg, Console_ColorAttribute bg);

/**
 * Get the color attribute byte used for console output.
 * 
 * Bits 0-3 are the foreground color while bits 4-7 are the background color.
 */
uint8_t Console_GetColorAttributes(void);

// Clear the screen and set the cursor to (0, 0)
void Console_ClearScreen(void);

// Scroll the screen up by 1 row
void Console_ScrollScreen(void);

// Print a single character to the screen and advance the cursor
void Console_PutChar(const char c);

// Print a string to the screen and advance the cursor
void Console_Print(const char * s);

// Print a 32-bit integer to the screen
void Console_PrintInt(int value);

// Print a 32-bit pointer to the screen in hexadecimal notation
void Console_PrintPointer(void *ptr);

// Printf implementation for console output
void Console_Printf(const char *restrict fmt, ...);

#endif // __CONSOLE_H