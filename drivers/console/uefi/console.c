/**
 * Console driver source code for UEFI using the SystemTable->ConOut interface
 */
#include "console.h"

#include <efi.h>

#include <stdint.h>
#include <stddef.h>
#include <stdarg.h>

// static const int SCREEN_WIDTH = 80;
static const int SCREEN_HEIGHT = 25;

// Current color attribute used when printing to the screen
static uint8_t CURRENT_COLOR_ATTRIBUTE = 0x0f;

// Pointer to the `ConOut` interface from UEFI's system table
static SIMPLE_TEXT_OUTPUT_INTERFACE *ConOut = NULL;

void Console_Init(BootloaderArgs *args)
{
    EFI_SYSTEM_TABLE *st = args->uefi->SystemTable;
    ConOut = st->ConOut;
    ConOut->SetMode(ConOut, 0);                      // Set the console mode to 0 (80x25 text mode)
    Console_SetColorAttributes(BRIGHT_WHITE, BLACK); // Set the color attributes as well
    Console_ClearScreen();
}

void Console_SetCursor(Console_Cursor cursor)
{
    ConOut->SetCursorPosition(ConOut, cursor.col, cursor.row);
}

Console_Cursor Console_GetCursor(void)
{
    Console_Cursor cursor;
    cursor.col = ConOut->Mode->CursorColumn;
    cursor.row = ConOut->Mode->CursorRow;
    return cursor;
}

void Console_SetColorAttributes(Console_ColorAttribute fg, Console_ColorAttribute bg)
{
    CURRENT_COLOR_ATTRIBUTE = (((uint8_t)bg) << 4) | (uint8_t)fg;
    ConOut->SetAttribute(ConOut, CURRENT_COLOR_ATTRIBUTE);
}

uint8_t Console_GetColorAttributes(void)
{
    return CURRENT_COLOR_ATTRIBUTE;
}

void Console_ClearScreen(void)
{
    ConOut->ClearScreen(ConOut);
    ConOut->SetCursorPosition(ConOut, 0, 0);
}

void Console_ScrollScreen(void)
{
    Console_Cursor current_cursor = Console_GetCursor();
    Console_SetCursor((Console_Cursor){.row = SCREEN_HEIGHT - 1, .col = 0});
    ConOut->OutputString(ConOut, L"\r\n");
    current_cursor.row--;
    if (current_cursor.row < 0)
        current_cursor.row = 0;
    Console_SetCursor(current_cursor);
}

void Console_PutChar(const char c)
{
    // Move the cursor to the next line if a newline is read
    if (c == '\n')
    {
        ConOut->OutputString(ConOut, L"\r\n");
        return;
    }

    CHAR16 buffer[2] = {0, 0};
    buffer[0] = (CHAR16)(uint8_t)c;
    ConOut->OutputString(ConOut, buffer);
}

void Console_Print(const char *s)
{
    size_t i = 0;
    while (s[i])
    {
        Console_PutChar(s[i]);
        i++;
    }
}

void Console_PrintInt(int value)
{
    if (value == 0)
    {
        Console_PutChar('0');
        return;
    }

    if (value < 0)
    {
        Console_PutChar('-');
        return;
    }

    // Buffer to store each character to print, designed for 32-bit integers
    char buffer[10];

    int buffer_len = 0;
    while (value != 0 && buffer_len < 10)
    {
        int digit = value % 10;
        value /= 10;
        buffer[buffer_len] = digit + '0';
        buffer_len++;
    }

    // Print each digit from the buffer in reverse order
    for (int i = buffer_len - 1; i >= 0; i--)
    {
        Console_PutChar(buffer[i]);
    }
}

static const char HEX_CHARS[] = {
    '0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F'};

void Console_PrintPointer(void *ptr)
{
    Console_Print("0x");
    for (int8_t i = 7; i >= 0; i--)
    {
        uintptr_t value = (uintptr_t)ptr;
        value >>= i * 4;
        value &= 0xf;
        Console_PutChar(HEX_CHARS[value]);
    }
}

void Console_Printf(const char *restrict fmt, ...)
{
    va_list ap;
    va_start(ap, fmt);

    size_t i = 0;
    while (fmt[i])
    {
        switch (fmt[i])
        {
        case '%':
            i++;
            switch (fmt[i])
            {
            case 'c':
                char char_arg = (char)va_arg(ap, int);
                Console_PutChar(char_arg);
                break;
            case 'd':
                int int_arg = va_arg(ap, int);
                Console_PrintInt(int_arg);
                break;
            case 'p':
                void *ptr_arg = va_arg(ap, void *);
                Console_PrintPointer(ptr_arg);
                break;
            case 's':
                char *string_arg = va_arg(ap, char *);
                Console_Print(string_arg);
                break;
            }
            break;

        default:
            Console_PutChar(fmt[i]);
            break;
        }
        i++;
    }

    va_end(ap);
}