/* Step 2: buttons. A click (or Enter on the focused button) runs a block. */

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
