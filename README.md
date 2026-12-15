# ASM Hex Editor

## I don't have a cool name for this yet :(

A simple hex editor written entirely in x86-64 NASM assembly for Linux.

## Building and running the project

### This project will only work on Linux, on an x86 system

First, ensure `nasm`, `ld`, and `make` are installed.

To install these on Arch Linux for example, simply run;

```bash
sudo pacman -S nasm binutils make
```

On Ubuntu or Debian, run;

```bash
sudo apt install nasm binutils make
```

All you need to run is `make` in the project directory after cloning, and a binary named `editor` should appear.

## Usage

Using the hex editor (dumper, for now) is simple. Simply run:

`./editor [filename]`

For example, if you run `./editor Makefile`, you should get an output similar to this:

```bash
ASMHexEditor main ? ❯ ./editor Makefile
0000000000000000: 0A 41 53 4D 20 20 20 20 20 20 3A 3D 20 6E 61 73
0000000000000010: 6D 0A 4C 44 20 20 20 20 20 20 20 3A 3D 20 6C 64
0000000000000020: 0A 41 53 4D 46 4C 41 47 53 20 3A 3D 20 2D 66 20
0000000000000030: 65 6C 66 36 34 20 2D 67 20 2D 46 20 64 77 61 72
0000000000000040: 66 0A 4C 44 46 4C 41 47 53 20 20 3A 3D 0A 0A 54
0000000000000050: 41 52 47 45 54 20 3A 3D 20 65 64 69 74 6F 72 0A
0000000000000060: 53 52 43 20 20 20 20 3A 3D 20 65 64 69 74 6F 72
0000000000000070: 2E 61 73 6D 0A 4F 42 4A 20 20 20 20 3A 3D 20 24
0000000000000080: 28 53 52 43 3A 2E 61 73 6D 3D 2E 6F 29 0A 0A 2E
0000000000000090: 50 48 4F 4E 59 3A 20 61 6C 6C 20 72 75 6E 20 64
00000000000000A0: 65 62 75 67 20 63 6C 65 61 6E 0A 0A 61 6C 6C 3A
00000000000000B0: 20 24 28 54 41 52 47 45 54 29 0A 0A 24 28 54 41
00000000000000C0: 52 47 45 54 29 3A 20 24 28 4F 42 4A 29 0A 09 24
00000000000000D0: 28 4C 44 29 20 24 28 4C 44 46 4C 41 47 53 29 20
00000000000000E0: 2D 6F 20 24 40 20 24 5E 0A 0A 25 2E 6F 3A 20 25
00000000000000F0: 2E 61 73 6D 0A 09 24 28 41 53 4D 29 20 24 28 41
0000000000000100: 53 4D 46 4C 41 47 53 29 20 2D 6F 20 24 40 20 24
0000000000000110: 3C 0A 0A 72 75 6E 3A 20 24 28 54 41 52 47 45 54
0000000000000120: 29 0A 09 2E 2F 24 28 54 41 52 47 45 54 29 0A 0A
0000000000000130: 64 65 62 75 67 3A 20 24 28 54 41 52 47 45 54 29
0000000000000140: 0A 09 67 64 62 20 2E 2F 24 28 54 41 52 47 45 54
0000000000000150: 29 0A 0A 63 6C 65 61 6E 3A 0A 09 72 6D 20 2D 66
0000000000000160: 20 24 28 4F 42 4A 29 20 24 28 54 41 52 47 45 54
0000000000000170: 29 0A
```

![Hex editor demo](docs/demo.png)

## What's next?

Adding actual hex editing, and making this a proper TUI with ANSI escape sequences.

## Notes

This project was made without AI (hackatime is weird and documented 3 minutes of AI usage, which is negligble.)

![Hackatime statistics](docs/noai.png)
