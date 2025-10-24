# Reverse Polish Notation (RPN) Calculator

This is an RPN calculator implemented in x86-64 assembly language for Windows. It evaluates integer expressions in Reverse Polish Notation, where operators follow their operands (e.g., `3 4 +` evaluates to `7`). The program supports addition (`+`), subtraction (`-`), multiplication (`*`), division (`/`), exponentiation (`^`), and modulo (`%`).

## Features
- Processes integer expressions in RPN.
- Supports positive and negative integers.
- Handles basic arithmetic operations: `+`, `-`, `*`, `/`, `^`, `%`.
- Displays results or error messages for invalid input or division by zero.
- Exits when the user enters `q`.

## Prerequisites
To build and run this program, you need:
- **NASM** (Netwide Assembler) for assembling the code.
- A linker, such as `ld` from MinGW or a Windows-compatible linker.
- A Windows environment (the program uses Windows API calls like `ExitProcess`).
- A C library for `printf` and `gets` (e.g., MSVCRT for Windows).

## Building the Program
1. Save the assembly code in a file named `rpn_calculator.asm`.
2. Assemble the code using NASM:
   ```bash
   nasm -f win64 rpn_calculator.asm -o rpn_calculator.obj
   ```
3. Link the object file with the C library:
   ```bash
   ld rpn_calculator.obj -o rpn_calculator.exe -lmsvcrt
   ```
   Ensure `msvcrt.dll` is accessible (it’s typically included with Windows).

## Running the Program
1. Run the executable:
   ```bash
   ./rpn_calculator.exe
   ```
2. The program displays a welcome message and instructions.
3. Enter an RPN expression (e.g., `5 3 +` for `5 + 3`) and press Enter.
   - Numbers and operators must be separated by spaces.
   - Supported operators: `+`, `-`, `*`, `/`, `^`, `%`.
   - Enter `q` to quit.
4. The program outputs the result or an error message for invalid input.

## Example Usage
```
This is Reverse Polish Notation calculator app
enter an expression or enter "q" in order to close the app
supported (integer) operations: +,-,*,/,^,mod(use percent sign)
5 3 +       ; Input
Result: 8   ; Output
10 4 -      ; Input
Result: 6   ; Output
6 2 /       ; Input
Result: 3   ; Output
q           ; Input to quit
```

## Notes
- The program assumes valid input with spaces between tokens.
- Division by zero or invalid expressions (e.g., insufficient operands) trigger an error message.
- Exponentiation (`^`) only supports positive integer exponents.
- The stack is implemented using the system stack (`push`/`pop` instructions).

## Limitations
- Only integer operations are supported (no floating-point numbers).
- Input is limited to 100 characters.
- No support for complex expressions requiring parentheses (not needed in RPN).
