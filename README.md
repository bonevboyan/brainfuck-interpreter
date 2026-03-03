# Brainfuck

This repository hold an interpreter for the Brainfuck language written in Assembly.

File structure:

 - main.s:
    This file contains the main function.
    It reads a file from a command line argument and passes it to the brainfuck implementation.

 - read_file.s:
    Holds a subroutine for reading the contents of a file.
    This subroutine is used by the main function in main.s.

 - brainfuck.s:
    A `brainfuck` subroutine that takes
    a single argument: a string holding the code to execute.

 - Makefile:
    A file containing compilation information.  If you have a working make,
    you can compile the code in this directory by simply running the command `make`.

