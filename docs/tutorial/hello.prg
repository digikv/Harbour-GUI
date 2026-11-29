/* Step 1: a window with a line of text. Esc closes it. */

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
