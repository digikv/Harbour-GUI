/* Step 4: a menu bar and a status bar. F10 or Alt+letter opens the menu. */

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
