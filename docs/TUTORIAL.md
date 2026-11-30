# Your first Harbour-GUI program, from zero

This guide assumes nothing: no Harbour, no compiler, no experience. At the end you will have
four small programs, each one built twice from the same source: as a console program and as a
GUI program.

The programs are in [docs/tutorial](tutorial): `hello.prg`, `buttons.prg`, `form.prg`, `menu.prg`.

---

## 1. What you need (Windows)

You install three things once: a C compiler, Harbour, and the two libraries.

### 1.1 The C compiler (MinGW, 32-bit)

Harbour turns your `.prg` into C, and a C compiler makes the `.exe` from it.

1. Download and install **MSYS2** from <https://www.msys2.org> (the default folder `C:\msys64`).
2. Open **"MSYS2 MINGW32"** from the Start menu and type:
   ```
   pacman -S mingw-w64-i686-gcc make git
   ```
   Answer `Y`. The compiler is now in `C:\msys64\mingw32\bin`.

Harbour-GUI is built with the 32-bit MinGW (`i686`); use the same one.

### 1.2 Put the tools on the PATH

So that `hbmk2` and `gcc` work in any command window:

1. Start menu, type **"environment variables"**, open *Edit the system environment variables*,
   then *Environment Variables...*
2. Under *User variables* select **Path**, *Edit*, *New*, and add these two lines:
   ```
   D:\tools\harbour-core\bin\win\mingw
   C:\msys64\mingw32\bin
   ```
3. OK, OK. From now on open a **new** command window (`cmd`) after any PATH change.

### 1.3 Harbour

Get the sources, in the "MSYS2 MINGW32" window:

```
mkdir -p /d/tools && cd /d/tools
git clone https://github.com/harbour/core harbour-core
```

Build them, in a new command window (`cmd`):

```
cd /d D:\tools\harbour-core
win-make
```

This takes a few minutes. Harbour is now in `D:\tools\harbour-core`, its tools in
`D:\tools\harbour-core\bin\win\mingw` (among them `hbmk2.exe`, the one you will use all the
time). Check in a new command window:

```
hbmk2 --version
gcc --version
```

Both should print a version.

### 1.4 Harbour-CUI and Harbour-GUI

They must sit **next to each other** in the same folder. Which folder (its name, the drive)
does not matter: every path in this guide is relative to it.

```
Harbour-CUI\      the library of windows, fields, buttons, menus ...
Harbour-GUI\      draws them as a GUI
first\            your programs (you make this folder)
```

Open a command window in that folder, then:

```
git clone https://github.com/digikv/Harbour-CUI
```

Put Harbour-GUI next to it (`git clone` of this repository, or unpack the zip there as
`Harbour-GUI`). A GitHub zip unpacks as `Harbour-GUI-main` (and `Harbour-CUI-main`):
that works too (Harbour-GUI finds `Harbour-CUI` or `Harbour-CUI-main` next to it), only write
`..\Harbour-GUI-main\hbimgui.hbc` in the commands below, or rename the folders.

Build Harbour-CUI once:

```
cd Harbour-CUI
hbmk2 hbtui.hbp
cd ..
```

Harbour-GUI needs no building: its library is already in `lib\`.

---

## 2. The first program: a window

Make the folder `first` next to them and in it a file `hello.prg` (any text editor, Notepad
too) with:

```harbour
#include "hbtui.ch"
#include "inkey.ch"

PROCEDURE Main()

    LOCAL app, win, lbl

    app := HTApplication():new()           // the application: one per program

    win := HTMainWindow():new()            // the main window
    win:setWindowTitle( "My first program" )

    lbl := HTLabel():new( "Hello, World!", win )   // a text inside the window
    lbl:move( 4, 2 )                                // column 4, row 2

    win:onKey( K_ESC, {|| app:quit() } )   // Esc ends the program

    win:show()
    app:exec()                             // runs until app:quit()

RETURN
```

Build it as a **GUI** program and run it:

```
cd first
hbmk2 hello.prg ..\Harbour-GUI\hbimgui.hbc
hello
```

A window opens with your text. Esc (or the × in the corner) closes it.

Now the very same file as a **console** program:

```
hbmk2 hello.prg ..\Harbour-CUI\hbtui.hbc
hello
```

Same program, in text mode. That is the whole idea: you write the program once, the `.hbc`
file you build with decides how it looks.

**What the lines mean**

- `#include` brings in the names the program uses (`K_ESC` is the Esc key).
- `PROCEDURE Main()` is where every program starts.
- `LOCAL` declares variables; they must come before any other statement.
- `HTApplication():new()` creates the application, `HTMainWindow():new()` the window.
- Every widget gets its parent as the last parameter (`win`): that puts it into the window.
- `move( x, y )` places it: x is the column, y the row. Positions are in characters, as on a
  console; in the GUI one character cell is simply larger.
- `{|| ... }` is a code block: code to run later, here when Esc is pressed.
- `app:exec()` waits for keys and clicks until `app:quit()`.

---

## 3. Buttons

`buttons.prg`:

```harbour
#include "hbtui.ch"
#include "inkey.ch"

PROCEDURE Main()

    LOCAL app, win, btn, nCount := 0, lbl

    app := HTApplication():new()
    win := HTMainWindow():new()
    win:setWindowTitle( "Buttons" )

    lbl := HTLabel():new( "Clicked 0 times", win )
    lbl:move( 4, 2 )
    lbl:resize( 30, 1 )

    btn := HTPushButton():new( "Click me", win )
    btn:move( 4, 4 )
    btn:onClicked := {|| nCount++, ;
                         lbl:setText( "Clicked " + hb_ntos( nCount ) + " times" ), ;
                         win:repaintChild( lbl ) }

    btn := HTPushButton():new( "Say hello", win )
    btn:move( 18, 4 )
    btn:onClicked := {|| HTMessageBox():information( "Hello", "Hello from Harbour!" ) }

    btn := HTPushButton():new( "Quit", win )
    btn:move( 33, 4 )
    btn:onClicked := {|| app:quit() }

    win:onKey( K_ESC, {|| app:quit() } )
    win:show()
    app:exec()

RETURN
```

```
hbmk2 buttons.prg ..\Harbour-GUI\hbimgui.hbc
buttons
```

- `onClicked` is the block a button runs when it is clicked, or when it has the focus and you
  press Enter or Space. Tab moves the focus from one button to the next.
- `;` at the end of a line continues the statement on the next line.
- After changing a widget, `win:repaintChild( lbl )` shows the change.
- `HTMessageBox():information( cTitle, cText )` shows a message and waits for OK.

---

## 4. A data entry form

`form.prg`: three fields with checks, like the classic `@ SAY ... GET`.

![The form](images/tutorial-form.png)

```harbour
#include "hbtui.ch"
#include "inkey.ch"

PROCEDURE Main()

    LOCAL app, win, oGet, btn
    LOCAL cName := Space( 30 ), nAmount := 0, dDate := Date()

    app := HTApplication():new()
    win := HTMainWindow():new()
    win:setWindowTitle( "Invoice" )

    /* setup( bVar, cLabel, cPicture, bValid, bWhen, cHelp, bChanged, lReadOnly, lPassword, nWidth ) */
    oGet := HTGet():new( win )
    oGet:setup( {| x | IIF( x == NIL, cName, cName := x ) }, "Customer:", "@!", ;
                {| v | ! Empty( v ) }, NIL, "Who buys", NIL, .F., .F., 45 )
    oGet:move( 2, 2 )

    oGet := HTGet():new( win )
    oGet:setup( {| x | IIF( x == NIL, nAmount, nAmount := x ) }, "Amount:", "999,999.99", ;
                {| v | v > 0 }, NIL, "More than zero", NIL, .F., .F., 45 )
    oGet:move( 2, 4 )

    oGet := HTGet():new( win )
    oGet:setup( {| x | IIF( x == NIL, dDate, dDate := x ) }, "Date:", "@D", ;
                NIL, NIL, "Invoice date", NIL, .F., .F., 45 )
    oGet:move( 2, 6 )

    btn := HTPushButton():new( "Save", win )
    btn:move( 2, 9 )
    btn:onClicked := {|| HTMessageBox():information( "Saved", ;
                            AllTrim( cName ) + ", " + LTrim( Transform( nAmount, "999,999.99" ) ) + ", " + DToC( dDate ) ) }

    btn := HTPushButton():new( "Quit", win )
    btn:move( 14, 9 )
    btn:onClicked := {|| app:quit() }

    win:onKey( K_ESC, {|| app:quit() } )
    win:show()
    app:exec()

RETURN
```

- The first parameter of `setup()` is the variable the field edits, written as a block (the
  field reads it with `x == NIL` and writes it otherwise). The value lands in `cName`,
  `nAmount`, `dDate` while you type.
- `"@!"` makes letters upper case, `"999,999.99"` is a number with thousands and two
  decimals, `"@D"` a date. These are the classic Clipper PICTUREs.
- The VALID block (`{| v | ! Empty( v ) }`) must return `.T.` before the cursor may leave the
  field. Try Enter on an empty Customer: the field turns red and keeps the cursor.

---

## 5. A menu and a status bar

`menu.prg`:

```harbour
#include "hbtui.ch"
#include "inkey.ch"

PROCEDURE Main()

    LOCAL app, win, oBar, oMenu, oAct, oStatus

    app := HTApplication():new()
    win := HTMainWindow():new()
    win:setWindowTitle( "Menu" )

    oStatus := HTStatusBar():new( win )
    oStatus:move( 0, MaxRow() - 2 )
    oStatus:addSection( "Ready" )

    oBar := HTMenuBar():new( win )

    oMenu := oBar:addMenu( "&File" )               // & marks the hot key: Alt+F
    oAct := oMenu:addAction( "&New" )
    oAct:onTriggered := {|| Say( win, oStatus, "File > New" ) }
    oAct := oMenu:addAction( "&Open" )
    oAct:onTriggered := {|| Say( win, oStatus, "File > Open" ) }
    oMenu:addSeparator()
    oAct := oMenu:addAction( "E&xit" )
    oAct:onTriggered := {|| app:quit() }

    oMenu := oBar:addMenu( "&Help" )
    oAct := oMenu:addAction( "&About" )
    oAct:onTriggered := {|| HTMessageBox():information( "About", "My program 1.0" ) }

    win:onKey( K_ESC, {|| app:quit() } )
    win:show()
    app:exec()

RETURN

STATIC PROCEDURE Say( win, oStatus, cText )

    oStatus:setSection( 1, cText )
    win:repaintChild( oStatus )

RETURN
```

- `addMenu()` adds a title to the bar, `addAction()` an item under it; `onTriggered` runs
  when the item is chosen (a click, Enter, or its letter).
- The menu opens with the mouse, with F10, or with Alt + the underlined letter.
- `STATIC PROCEDURE Say()` is a procedure of your own; `STATIC` means only this file sees it.

---

## 6. When something goes wrong

| Message | What to do |
|---|---|
| `'hbmk2' is not recognized` | The PATH (step 1.2) is missing, or the command window was opened before it was set: open a new one. |
| `Cannot find hbtui.hbc` / `hbimgui.hbc` | The folders are not next to each other in one folder: `Harbour-CUI`, `Harbour-GUI`, `first` (or the zips' `Harbour-CUI-main`, `Harbour-GUI-main`). |
| `cannot find -lhbtui` | Harbour-CUI was not built: `cd ..\Harbour-CUI` and `hbmk2 hbtui.hbp`. |
| `Error E0030 Syntax error` | A typo in the `.prg`; the message names the line. |
| `Warning W0032 ... is assigned but not used` | A variable is set but never read: remove it, or use it. |

---

## 7. Next steps

- Harbour-CUI's `samples` folder has a program for almost every widget: `controls` (buttons,
  check boxes, combo, list), `browse` (a table over a DBF), `dialog`, `datepicker`, `amount`,
  `searchbox`, `wizard`, `filedialog`, `showcase` (everything at once). Read one, then build it
  here as a GUI:
  ```
  cd ..\Harbour-GUI
  sh samples/build.sh controls/controls
  samples\controls\controls
  ```
  (`sh` comes with MSYS2 or Git for Windows.)
- The full list of classes: Harbour-CUI's `docs/FEATURES.md`.
- Light or dark: `set HG_THEME=Fluent Light` before running the program.

## Linux (Ubuntu)

```sh
sudo apt install build-essential git
git clone https://github.com/harbour/core harbour-core && cd harbour-core && make && sudo make install
# in a folder of your choice:
git clone https://github.com/digikv/Harbour-CUI && (cd Harbour-CUI && hbmk2 hbtui.hbp)
# Harbour-GUI next to it, then in first/ (also next to them):
hbmk2 hello.prg ../Harbour-GUI/hbimgui.hbc && ./hello
```
