# How Harbour-GUI works

- `src/hbimgui.c` — the C bridge `hb_ig*()` over cimgui: window, frame, fonts, style,
  widgets, tables, menus, drawing, `hb_igDrawCells()` (GT cells as pixels);
  SDL keys ImGui does not take go to Harbour's keyboard buffer (`hb_inkeyPut`).
- `src/hgbackend.prg` — `HTBackend` / `HTBackendCUI` / `HTBackendImGui`. An INIT PROCEDURE
  replaces `HTEventLoop:poll()`: every poll (the main loop, a dialog's `exec()`, modal lists)
  draws one ImGui frame of all top-level windows and returns the keys ImGui left, so focus,
  VALID, `onKey` and shortcuts run as in the terminal. GT = `gtnul` (an invisible screen).
- Native renderers: main window (+ menu bar), dialogs (modal, dimmed back), label, push button,
  check box, radio button, line edit, combo, list box, progress, frame, separator, status bar,
  tab widget. Every other widget paints CUI style into the GT screen and is drawn as cells
  (it gets the mouse as `mouseEvent()` and the keys through the CUI focus) — HTBrowse, HTGet,
  spinner, editors, ... work at once.
- Callbacks run after the frame (`hg_Defer()`): a button may open a dialog.
- Cell size from the font (Consolas / DejaVu Sans Mono), the largest font whose grid fits
  the screen; theme colors and palette -> ImGuiStyle (FrameRounding 4).

## Testing without touching the keyboard

`HG_SCRIPT="20:key=tab;25:text= ;30:click=120,80;40:shot=a.bmp;45:quit"` — steps by frame
number, events pushed into the program's own SDL queue (the window does not take the focus),
`shot=` writes the back buffer as BMP. `HG_LOG=file` traces the backend.

The main window takes the whole screen, as gtwvt does in Harbour-CUI: the cells are stretched
to fill it, the font is the largest whose cells fit. There is no system frame: the main window's
title row is the program's title bar (title, minimize, fullscreen / window, close); SDL's hit
test lets the system drag the window by it and resize it by its edges. A resize or another
display scale (SDL_EVENT_WINDOW_DISPLAY_SCALE_CHANGED) lays the grid out again; fonts are drawn
at any size. `HG_WINDOWED=1` starts in a window (double click on the title bar or its button
switches).

Fonts: on Windows the text is in Segoe UI Variable (Windows 11) or Segoe UI, as the system's
own programs; Inter and JetBrains Mono (OFL, `assets/fonts`) are built into the library
(`tools/embed_fonts.py` writes `src/hg_fonts.c`): Inter where Segoe UI is missing (Linux), JetBrains
Mono for the cells and fields everywhere. Chinese, Japanese, Korean, Indic and symbol fonts of the
system are merged in. `HG_SYSFONTS=1`: no built-in fonts (Consolas, DejaVu). On the cell grid the
monospace font is drawn at the size whose advance fills a cell.

Floating windows have Windows 11 caption buttons ─ □ × (those the window has, see
`setTitleButtons()`), hover backgrounds, close in red. □ / a double click on the title maximizes
inside the program (under its title bar) and restores, ─ minimizes to a title strip on the bottom
row (Harbour-CUI's `maximizeEvent()` / `hideEvent()` geometry); a window with a resize grip is
resized by dragging its edges and corners, the cells follow when the button is released.

Windows 11 look: two themes are added to HTTheme, "Fluent Light" and "Fluent Dark" (the roles of
Light / Dark on a palette of Windows 11's colors, #F3F3F3 / #202020, buttons and selection in the
system's accent color, read from the registry). A program still on Harbour-CUI's default theme
starts in the one that matches the system's light / dark apps; a theme the program loads wins.
`HG_THEME=Classic` (or any theme name, `Fluent` = as the system) chooses at start. In the Fluent themes the windows are cards over a darker canvas, tables have lines between the rows only, the selected row a light accent tint with an accent mark, browse text in the UI font (numbers still to the right); OK / Yes / Save buttons in the accent color, the others neutral (a focus ring). HTToolBar (flat buttons, a hover background), HTCheckList (real check boxes), HTSpinner (a number box with up / down), HTScrollBar (a thin thumb) and HTTextEdit (the UI font, the caret and selection by the text widths) are drawn by ImGui too; their clicks and keys stay the widgets' own. HTFrame is a card in the Fluent themes. Also drawn by ImGui: HTAmountEdit (and its calculator HTCalcPad), HTDatePicker, HTStepper, HTSplitter (its panes as widgets, the bars draggable), HTTreeView, HTPropertyGrid, HTTagInput, HTMarkdownView (wrapped to the pixel width), HTFileList, HTBreadcrumb, HTLogView (mono, colored by kind), HTHexView, HTSparkline (an area), HTBarChart (rounded bars). HG_LOG names the widgets still drawn as cells. HTGet text is in the UI font too (the cell grid only for wide CJK text), HTSearchBox is a text box with its list in the UI font (label left, details right), combo boxes have a chevron, selected radio buttons an accent circle, the status bar is flat with a line above it. Rounded windows
(8 px) and frames (4 px), 1 px borders. Not done: Mica / Acrylic (the window is fullscreen and drawn
with OpenGL), toggle switches instead of check boxes (HTCheckBox stays a check box).

An idle program does not draw like a game: it waits for events (SDL_WaitEventTimeout) and draws
after an event, a wake-up, or at most 10 frames a second (a blinking caret, a task's change).

## Drawn by ImGui

Main window, dialogs (modal, dimmed behind), menus, label, buttons, check / radio, line edit,
combo, list, progress, frame, separator, status bar, tabs; HTGet (an ImGui frame over the
TGet's editing: PICTURE, selection, caret, a red border when VALID refuses); HTBrowse (an
ImGui table from the TBrowse's row buffers, click / double click / wheel, inline edit in the
cell); HTMessageBox (centered over a dimmed screen, keys as in the CUI) and HTToast (rounded
panels at their place). Every other widget is painted CUI style and drawn as cells.

Popups a widget opens as a CT window of its own (combo list with keys, search box list, date
picker calendar, context menu, a menu opened with Alt / F10) are drawn as cells over
everything, where the window they belong to shows that place; their cells are kept from the
widgets painted below. gtnul has no mouse: the GT's mouse functions report the cell under the
SDL mouse, and a popup's loop gets the clicks as HTMouseEvents. Box drawing characters are
drawn as lines (a glyph narrower than a stretched cell left gaps).

A subclass that does not paint itself (a program's CBCombo FROM HTComboBox) is drawn as its
drawn parent; a widget that only holds others (it keeps HTWidget's paintEvent) is drawn as a
container. A dropdown opened with keys (F9, Alt+letter, popup()) is drawn as a Fluent menu
under its title. A menu bar on the window's title row (setBarRow( 0 )) is drawn in the GUI's
title bar, after the title, and the window's rows start under it.

## Applications

    sh apps/build.sh cedit cnc cuibuilder cbro        (Linux: sh tools/linux_apps.sh cnc cedit cuibuilder)

builds Harbour-CUI's applications unchanged, from a copy of each one's .hbp in apps/<app>
(hbimgui.hbc instead of hbcui.hbc; nothing is written into Harbour-CUI). A program's own start
theme (CNC's Norton) gives way to Fluent at the first frame unless HG_THEME names one; its menu
can still pick another. Drawn for them: CNC's panels (an Explorer-like list), its key bar and
command line; CEdit's editor HTCodeEdit (mono at the font's own advance, the program's syntax
colors called by name, selection, caret, mouse) and its file tabs; CuiBuilder's panels and
combos through the inheritance rule. CBro on Linux needs its LetoDB client library built there.

## Next

The date picker calendar popup, the theme editor's swatches, touch / mobile.

