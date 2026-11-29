/* Step 3: a data entry form. HTGet is the classic GET: PICTURE, VALID. */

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
