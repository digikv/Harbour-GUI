# Harbour-GUI

**Your [Harbour-CUI](https://github.com/digikv/Harbour-CUI) program as a real GUI program,
without changing a line of its code.**

Build the program with `hbimgui.hbc` instead of `hbcui.hbc`. The result is one .exe drawn on
the GPU (SDL3 + Dear ImGui) in a Windows 11 style: real buttons, fields, tables, menus, dialogs,
proportional fonts, the mouse, light and dark themes in the system's accent color.

```
hbmk2 myprog.prg ..\Harbour-CUI\hbcui.hbc       →  text mode (console), as before
hbmk2 myprog.prg ..\Harbour-GUI\hbimgui.hbc     →  the same program as a GUI
```

The keys, focus, `VALID`, `WHEN`, `PICTURE`, TBrowse, `onKey`, menus and dialogs work as they
did: the program does not know it is no longer in a console.

## Where is the source?

Harbour-GUI is only a drawing layer. All the classes your program uses (windows, dialogs,
HTGet, HTBrowse, menus, the event loop...) are in **Harbour-CUI**, with full source:
<https://github.com/digikv/Harbour-CUI>. Harbour-GUI hooks into it and draws the same widgets
with SDL3 + Dear ImGui instead of characters. It is shipped here as a ready-built library
(`lib/`), the same for every program.

The samples and the applications in the screenshots (CNC, CEdit, CBro, CuiBuilder) are also
Harbour-CUI's: their sources are in Harbour-CUI's `samples/` folder. `samples/build.sh` and
`apps/build.sh` here build those very sources as GUI programs.

## Before and after

The applications that come with Harbour-CUI, built twice from the same sources.

| Harbour-CUI (console) | Harbour-GUI |
|---|---|
| ![CNC console](docs/images/cui-cnc.png) | ![CNC GUI](docs/images/cnc.png) |
| **CNC**, a two-panel file manager | |
| ![CEdit console](docs/images/cui-cedit.png) | ![CEdit GUI](docs/images/cedit.png) |
| **CEdit**, a text editor with syntax colors | |
| ![CBro console](docs/images/cui-cbro.png) | ![CBro GUI](docs/images/cbro.png) |
| **CBro**, a DBF / SQL / LetoDB browser | |
| ![CuiBuilder console](docs/images/cui-cuibuilder.png) | ![CuiBuilder GUI](docs/images/cuibuilder.png) |
| **CuiBuilder**, builds Harbour projects | |
| ![Windows console](docs/images/cui-windows.png) | ![Windows GUI](docs/images/windows.png) |
| Floating windows with HTBrowse grids | |

More samples:

![Showcase](docs/images/showcase.png)
![Business widgets](docs/images/business.png)
![Charts, Fluent Light](docs/images/charts.png)

## Start here

New to Harbour? **[docs/TUTORIAL.md](docs/TUTORIAL.md)** takes you from installing the compiler to
your first window, buttons, a data entry form and a menu, step by step.

In short, on Windows:

1. Harbour (`hbmk2` on the PATH) built with any compiler of the table below: MSVC 32 / 64-bit,
   MinGW 32 / 64-bit.
2. Harbour-CUI and Harbour-GUI next to each other, in one folder (any name, any drive):
   ```
   Harbour-CUI\     git clone https://github.com/digikv/Harbour-CUI
   Harbour-GUI\     this repository
   myprog\          your program (or any other folder at that level)
   ```
   Every path is relative to that: nothing is tied to a drive or a folder name above them.
   The GitHub zips (Code - Download ZIP) unpack as `Harbour-CUI-main` and `Harbour-GUI-main`:
   that works as it is (`hbimgui.hbc` finds `Harbour-CUI` or `Harbour-CUI-main` next to it);
   name your own folder in the commands, e.g. `..\Harbour-GUI-main\hbimgui.hbc`.
3. Build Harbour-CUI once: `cd Harbour-CUI` then `hbmk2 hbcui.hbp`.
4. Build your program, in its folder: `hbmk2 myprog.prg ..\Harbour-GUI\hbimgui.hbc`.

The library comes ready built, SDL3 is linked in statically: the program is a single .exe,
nothing to install next to it.

Do not run `hbmk2 hbimgui.hbp`: it builds the library itself, from sources that are not in this
repository. Steps 3 and 4 are all a program needs.

## Compilers

| Platform | Compiler (hbmk2 `-comp=`) | Ready built library | SDL3 |
|---|---|---|---|
| Windows 32-bit | MinGW (`mingw`) | `lib/win/mingw` | `third_party/sdl3` |
| Windows 64-bit | MinGW-w64 UCRT (`mingw64`) | `lib/win/mingw64` | `third_party/sdl3-mingw64` |
| Windows 32-bit | MSVC (`msvc`), Visual Studio 2019 or newer | `lib/win/msvc` | `third_party/sdl3-msvc` |
| Windows 64-bit | MSVC (`msvc64`), Visual Studio 2019 or newer | `lib/win/msvc64` | `third_party/sdl3-msvc64` |
| Linux 64-bit | gcc | `lib/linux/gcc` | `third_party/sdl3-linux` |
| Linux 32-bit | gcc | `lib/linux/gcc-x86` | `third_party/sdl3-linux-x86` |
| Android arm64 | NDK clang | `lib/android/clang` | `third_party/sdl3-android` |

`hbimgui.hbc` picks the right folders by itself; the commands are the same for every compiler.
Harbour-CUI is built once with the same compiler as the program (step 3), it takes a minute.

**MSVC.** The libraries are built with the Visual Studio 2019 toolset (MSVC 14.29) and the static
C runtime (`/MT`, as hbmk2 uses), so they link with Visual Studio 2019, 2022 and 2026; the free
"Build Tools for Visual Studio" (C++ build tools) are enough. From an "x64 Native Tools Command
Prompt" (or after `vcvarsall.bat x64`), with a Harbour built by MSVC:

```bat
cd Harbour-CUI
hbmk2 hbcui.hbp                                   rem -> lib\win\msvc64\hbcui.lib
cd ..\myprog
hbmk2 myprog.prg ..\Harbour-GUI\hbimgui.hbc      rem -> myprog.exe (64-bit)
```

The same from the "x86 Native Tools Command Prompt" gives the 32-bit program (`lib\win\msvc`).
When several compilers are installed, name it: `hbmk2 -comp=msvc64 ...`.

**MinGW 64-bit.** Built with gcc 16 (MinGW-w64, UCRT runtime: MSYS2 UCRT64 or WinLibs UCRT):
`hbmk2 -comp=mingw64 myprog.prg ..\Harbour-GUI\hbimgui.hbc`.

**Linux 32-bit.** hbmk2 does not tell a 32-bit gcc from a 64-bit one, so `hbimgui.hbc` lists both
folders and the linker takes the one of the right bitness. With a 32-bit Harbour on a 64-bit
system: `hbmk2 myprog.prg ../Harbour-GUI/hbimgui.hbc -cflag=-m32 -ldflag=-m32` (needs
`gcc-multilib` and the `:i386` X11 libraries).

## Harbour-CUI's samples and applications

```sh
sh samples/build.sh showcase/showcase window/window_01 browse/browse    # samples/<dir>/<name>.exe
sh apps/build.sh cnc cedit cuibuilder cbro                              # apps/<app>/<app>.exe
```

Both build from Harbour-CUI's sources, untouched, and write nothing into Harbour-CUI.

Without `sh`, from a plain `cmd` window: Harbour-CUI has a `build-gui.bat` that builds them next
to the text mode programs, with a `g` in front of the name (Harbour-GUI next to the Harbour-CUI
folder, or `set HBGUI=<folder>`):

```bat
cd Harbour-CUI\samples
build-gui                           rem every sample: showcase\gshowcase.exe, window\gwindow_01.exe, ...
build-gui hello menu\menu_01        rem only these

cd cbro       && build-gui          rem gbro.exe
cd cnc        && build-gui          rem gnc.exe
cd cedit      && build-gui          rem gdit.exe
cd cuibuilder && build-gui          rem guibuilder.exe
```

With hbmk2 alone, add `hbimgui.hbc -gtnul` and an own `-o` to the usual command:
`hbmk2 cbro.hbp ..\..\..\Harbour-GUI\hbimgui.hbc -gtnul -ogbro`.

On Linux the same with `build-gui.sh` (`cd ~/Harbour-CUI/samples && ./build-gui.sh`,
`cbro/build-gui.sh`, ...): `./gshowcase`, `./gbro`, ...

## Themes

Two themes are added: **Fluent Light** and **Fluent Dark** (Windows 11 colors, the system's
accent color). A program that kept Harbour-CUI's default theme starts in the one matching the
system's light / dark setting; a theme the program loads itself wins over it. The environment
variable `HG_THEME` chooses at start: `HG_THEME=Classic`, `HG_THEME="Fluent Light"`, or any theme
name.

Other settings: `HG_WINDOWED=1` starts in a window instead of full screen (a double click on the
title bar switches), `HG_SYSFONTS=1` uses the system's fonts instead of the built-in Inter /
JetBrains Mono.

## Testing without touching the keyboard

```
HG_SCRIPT="20:key=tab;25:text=abc;30:click=120,80;40:shot=a.bmp;45:quit" myprog.exe
```

Steps by frame number; the events go into the program's own queue (the window does not take the
keyboard or the mouse), `shot=` saves the screen as BMP. `HG_LOG=file` writes a trace, with the
widgets still drawn as cells.

## Linux

The same programs build on Linux (X11; tested on Ubuntu 24.04):

```sh
hbmk2 myprog.prg ../Harbour-GUI/hbimgui.hbc
sh tools/linux_apps.sh cnc cedit cuibuilder cbro        # the applications, run on a hidden display
```

Light or dark and the accent color follow GNOME (`gsettings` color-scheme, accent-color) or
`GTK_THEME=...:dark`.

## Android (first steps)

A program builds as an Android app (`.apk`, arm64-v8a, Android 7+) with `tools/hbapk.hb`:

```sh
hbrun ../Harbour-GUI/tools/hbapk.hb -setup                  # once: Harbour + Harbour-CUI for Android
hbrun ../Harbour-GUI/tools/hbapk.hb hello.prg -name=Hello   # hello.apk, signed with the debug key
adb install -r hello.apk
```

Needs the Android SDK (`ANDROID_HOME`: build-tools, a platform, the NDK), a JDK and Harbour
built from source (`-setup` builds its libraries for Android with the NDK's clang). Options:
`-o<app.apk> -name= -id=<package> -icon=<png> -version= -build=`, `-landscape` / `-portrait`,
`-fontdp=10` (the smallest font), `-theme=`, `-env=NAME=value`, `-log` (trace to logcat),
`-storage` (see below), `-keystore= -storepass= -alias= -keypass=` for a release key; the rest
goes to hbmk2.

Files: the program starts in the app's own folder. `HG_FILES`, `HG_STORAGE` and `HG_DOWNLOAD`
hold that folder, the shared storage and its Download folder (HTFileDialog shows them at the top
of its tree). With `-storage` the app asks once, at its first start, for "All files access"
(Android 11+; older: the storage permission) and then reads and writes the shared storage:
tables in Download. Harbour must be built for Android with `-DHB_USE_BSDLOCKS_OFF` (`-setup`
does it): the shared storage has no `flock()`, so shared / exclusive USE failed there with
error 32; POSIX locks work. A Harbour built for Android before: delete `lib/android/clang/libhbrtl.a`
and `src/rtl/obj/android`, then `-setup` again.

<p>
<img src="docs/images/android-get.png" width="240" alt="samples/get on Android: the keyboard for a field">
<img src="docs/images/android-browse.png" width="560" alt="samples/browse on Android, landscape: a long press opens the context menu">
</p>

*Harbour-CUI's `get` sample (the keyboard appears for a field) and `browse` built with
`-landscape` (a long press opens the context menu), on Android 15.*

On the phone the program runs as it is:

| Touch | Becomes |
|-------|---------|
| tap / two quick taps | a click / a double click |
| hold still (0.5 s) | a right click: context menus |
| swipe up or down | the mouse wheel, a notch per cell row |
| move sideways | a drag with the left button (splitters, sliders, windows) |
| two-finger tap | shows / hides the keyboard |
| Back | Esc |

The keyboard appears by itself while a field has the focus (HTGet, HTLineEdit, the editors,
HTAmountEdit, HTDatePicker, HTSearchBox, ...), and Android keeps the field above it.
The grid follows the screen: the font that fits the program's grid, never under 10 dp, then
as many cells as fit (landscape: wider than 80 columns). A program laid out for 80 columns is
best built with `-landscape`. What it prints (OutStd / OutErr, Harbour's runtime errors) goes
to the system log: `adb logcat -s Harbour`. Chinese, Japanese and Korean text has no font yet
(Android's NotoSansCJK cannot be read by ImGui's font loader).

## What is drawn natively

Windows and dialogs, menus, labels, buttons, check boxes and radio buttons, fields (HTGet,
HTLineEdit, HTAmountEdit, HTDatePicker, HTSearchBox), combo and list boxes, HTBrowse (as a
table), tabs, status bar, progress, frames, tool bar, spinners, scroll bars, text editors,
tree view, splitter, property grid, tag input, Markdown view, file dialog, log and hex views,
charts, message boxes and toasts, and the applications' own widgets (CNC panels, CEdit's
editor). A program's own widget class that paints itself in cells still works: it is drawn as
cells. A subclass of a library widget is drawn as its parent.

How it is done: [docs/HOW_IT_WORKS.md](docs/HOW_IT_WORKS.md).

## Licenses

Harbour-GUI is distributed as a library. It contains SDL3 (zlib license) and Dear ImGui /
cimgui (MIT); the fonts Inter and JetBrains Mono are under the SIL Open Font License. Their
texts are in [licenses/](licenses) and [assets/fonts](assets/fonts).

## Support

This project is developed in my spare time. If it helps you in your work, a voluntary donation to support further development is warmly appreciated:

- **PayPal:** `digikv@yahoo.com` ([donate](https://www.paypal.com/donate/?business=digikv%40yahoo.com&currency_code=EUR))
