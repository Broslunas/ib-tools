# nuevo, genmake, run, estilo and synch

## nuevo: folder + genmake in one step

```bash
nuevo square       # creates ./square and runs genmake inside (then: cd square)
nuevo square -y    # accept every default
```

## genmake: create an exercise

```bash
mkdir square && cd square
genmake            # or: genmake square
```

Questions, one at a time (Enter = value in brackets; `[y/N]` means the capital letter is the default):

1. Exercise name (also the executable's name; defaults to the folder name).
2. Main program file name (default `<name>_main`).
3. Create a functions file? If yes: its name (default `<name>`), and whether to add the default functions `PrintProgramPurpose` and `CheckCorrectParameters`.
4. If you add them: the argument-count condition (for example, `3` for exactly three, `>= 2`, or `>= 2; < 5`), the name of each required argument (used in the usage message), and a one-line description. Do not count the program name.
5. A summary; nothing is written until you confirm.

It creates `Makefile`, `<name>_main.cc` and, optionally, `<name>.cc` + `<name>.h` (one header only). Existing `.cc`/`.h` files are **never** touched; the `Makefile` is rewritten. `genmake -y` accepts every default without asking.

File headers use your profile (university, school, degree, subject + year, `@author`); empty fields are skipped. If `~/.vim/skeleton.cc` exists it is used as the base for the main file (`FILENAME` and `DATE` get replaced; it needs a literal `int main() {` line for the default functions to be inserted).

The default functions include Doxygen comments in the `.h` and above their definitions in the `.cc`. System includes come before the local `.h` include:

```cpp
#include <cstdlib>
#include <iostream>

#include "square.h"
```

For example, `CheckCorrectParameters` documents its parameters as follows:

```cpp
/**
 * @brief CheckCorrectParameters
 * @param argc Number of arguments received, including the program name.
 * @param argv Vector containing the received arguments.
 * @param kCorrectNumber Required argument-count condition, excluding the program name.
 */
```

The Makefile compiles **all** `.cc` files with `g++ -Wall -Wextra -std=c++17`, so keep one `main()` per folder. `make clean` removes `.o` files, the executable and Vim swap files (`.*.swp`).

## run: build and run

```bash
run            # or: run 7 3 hello   (arguments are passed on)
```

Reads `PROGRAMA` from the Makefile, runs `make clean`, shows style warnings (`estilo -q`, never blocks), runs `make` (stops on errors) and runs the program between two dashed lines, showing the exit code.

## estilo: check and fix style

```bash
estilo               # all .cc and .h in the folder
estilo square.cc     # one file
estilo -f            # fix formatting with clang-format, then check
```

Runs cpplint (Google style) and the compiler with `-Wall -Wextra`. Each warning shows the file, line, reason and the offending source line. Colors: disable with `estilo --sin-color` or `NO_COLOR=1` (also affects `run`). Exit code is `0` with no warnings, `1` otherwise. With `-f`, an existing `.clang-format` replaces the Google style. Copyright, include-path and header-guard-path checks are disabled as noise in labs.

More screenshots: [Spanish docs](../genmake.md).

## synch: update a header from a source file

```bash
synch square.cc
```

Updates the managed section of `square.h` from declarations recognized in `square.cc`, preserving the rest of the header. It copies Doxygen comments associated with declarations exactly as written in the `.cc`; it does not create comments when none exist. If the header does not exist, it creates one with the profile header. This initial parser targets common lab code and reports constructs it cannot recognize. The managed section uses `#pragma region SYNCH GENERATED DECLARATIONS` and `#pragma endregion SYNCH GENERATED DECLARATIONS`.

## syncc: generate source definitions from a header

```bash
syncc square.h
```

Generates definitions for free functions and public class methods in `square.cc`; if there is exactly one `.h` in the folder, the argument can be omitted. A changed signature updates the matching definition rather than adding a duplicate. Existing definitions follow header order; reordering moves each complete block while preserving its comments and function body. Definitions are never deleted when declarations are removed. Before changing an existing `.cc`, `syncc` saves a snapshot under `.syncc-backups/` and keeps the five most recent. Run `unsyncc square.cc` to restore the previous snapshot; repeat it to step further back. New definitions get Doxygen TODO templates with `@brief`, `@param` and, for non-void functions, `@return`; existing Doxygen comments that lack `@brief` receive an additive `@brief TODO` line. A missing `.cc` is created and includes its matching header.
