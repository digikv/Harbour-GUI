/*
 * hbapk - a Harbour-CUI program as an Android app (.apk), drawn by Harbour-GUI
 *
 *   hbrun hbapk.hb <prog.prg | prog.hbp> [options] [hbmk2 options]
 *   hbrun hbapk.hb -setup                Harbour and Harbour-CUI for Android (once)
 *
 * options:
 *   -o<file.apk>          the app (default: <name>.apk next to the program)
 *   -name=<label>         its name on the phone (default: the program's name)
 *   -id=<package>         the package (default: org.harbour.<name>)
 *   -icon=<file.png>      the launcher icon, a square PNG (default: Harbour-GUI's)
 *   -version=<1.0>        versionName; -build=<n> versionCode (default 1)
 *   -landscape | -portrait   the orientation (default: follows the device)
 *   -fontdp=<10>          the smallest font, in dp (the grid follows the screen)
 *   -theme=<name>         the start theme (HG_THEME), e.g. "Fluent Dark"
 *   -env=<NAME=value>     an environment variable for the program (more: repeat)
 *   -log                  Harbour-GUI's trace to logcat (adb logcat -s SDL/APP)
 *   -storage              the shared storage (Download, ...): "All files access", asked at
 *                         the first start (Android 11+; older: the storage permission)
 *                         (a debug build - the debug key - is debuggable: adb shell run-as
 *                         <package> cat files/error.log)
 *   -keystore=<file> -storepass=<pw> -alias=<name> -keypass=<pw>   the signing key
 *                         (default: the debug key ~/.android/debug.keystore, made when missing)
 *   -abi=arm64-v8a        the only one so far (phones and tablets of the last years)
 *
 * The program is linked as lib/arm64-v8a/libmain.so; SDL's Java activity
 * (android/java) loads it and calls SDL_main() -> the program's Main().
 * Files the program opens by a plain name are in the app's private folder.
 *
 * Needs: the Android SDK (ANDROID_HOME; build-tools, a platform, the NDK -
 * Android Studio's SDK Manager, or sdkmanager), a JDK (JAVA_HOME or javac in
 * the PATH), Harbour's own source tree (hbmk2 from it: -setup builds its
 * libraries for Android).
 */

#include "directry.ch"
#include "hbver.ch"

#define API_MIN     "24"
#define API_TARGET  "35"
#define TRIPLE      "aarch64-linux-android" + API_MIN

STATIC s_aEnv := {}
STATIC s_lStorage := .F.
STATIC s_cHbBin, s_cGui, s_cCui, s_cHb, s_cSdk, s_cNdk, s_cBt, s_cJar, s_cJdk, s_cTmpBin

PROCEDURE Main( ... )

    LOCAL aArg := hb_AParams(), cIn := "", aHbmk := {}, c, cName, cOut := "", cLabel := "", cId := ""
    LOCAL cIcon := "", cVer := "1.0", cBuild := "1", cOrient := "", cKs := "", cKsPass := "", cAlias := "", cKeyPass := ""
    LOCAL lSetup := .F., cWork, cSo

    FOR EACH c IN aArg
        DO CASE
        CASE c == "-setup"             ; lSetup := .T.
        CASE Left( c, 2 ) == "-o" .AND. Lower( Right( c, 4 ) ) == ".apk" ; cOut := SubStr( c, 3 )
        CASE Left( c, 6 ) == "-name="  ; cLabel := SubStr( c, 7 )
        CASE Left( c, 4 ) == "-id="    ; cId := SubStr( c, 5 )
        CASE Left( c, 6 ) == "-icon="  ; cIcon := SubStr( c, 7 )
        CASE Left( c, 9 ) == "-version=" ; cVer := SubStr( c, 10 )
        CASE Left( c, 7 ) == "-build=" ; cBuild := SubStr( c, 8 )
        CASE c == "-landscape"         ; cOrient := "sensorLandscape"
            AAdd( s_aEnv, { "SDL_ORIENTATIONS", "LandscapeLeft LandscapeRight" } )
        CASE c == "-portrait"          ; cOrient := "sensorPortrait"
            AAdd( s_aEnv, { "SDL_ORIENTATIONS", "Portrait PortraitUpsideDown" } )
        CASE Left( c, 8 ) == "-fontdp=" ; AAdd( s_aEnv, { "HG_FONTDP", SubStr( c, 9 ) } )
        CASE Left( c, 7 ) == "-theme=" ; AAdd( s_aEnv, { "HG_THEME", SubStr( c, 8 ) } )
        CASE c == "-log"               ; AAdd( s_aEnv, { "HG_LOG", "logcat" } )
        CASE c == "-storage"           ; s_lStorage := .T.
        CASE Left( c, 5 ) == "-env=" .AND. "=" $ SubStr( c, 6 )
            AAdd( s_aEnv, { Left( SubStr( c, 6 ), At( "=", SubStr( c, 6 ) ) - 1 ), SubStr( c, 6 + At( "=", SubStr( c, 6 ) ) ) } )
        CASE Left( c, 10 ) == "-keystore=" ; cKs := SubStr( c, 11 )
        CASE Left( c, 11 ) == "-storepass=" ; cKsPass := SubStr( c, 12 )
        CASE Left( c, 7 ) == "-alias=" ; cAlias := SubStr( c, 8 )
        CASE Left( c, 9 ) == "-keypass=" ; cKeyPass := SubStr( c, 10 )
        CASE Left( c, 5 ) == "-abi="
            IF ! SubStr( c, 6 ) == "arm64-v8a"
                Fail( "only -abi=arm64-v8a so far" )
            ENDIF
        CASE Empty( cIn ) .AND. Lower( hb_FNameExt( c ) ) $ ".prg|.hbp" .AND. ! Left( c, 1 ) == "-"
            cIn := c
        OTHERWISE
            AAdd( aHbmk, c )
        ENDCASE
    NEXT
    IF ! lSetup .AND. Empty( cIn )
        OutStd( "hbapk: a Harbour-CUI program as an Android app (.apk)" + hb_eol() + ;
                "  hbrun hbapk.hb <prog.prg | prog.hbp> [-o<app.apk>] [-name=<label>] [-id=<package>] [-icon=<png>]" + hb_eol() + ;
                "                 [-version=1.0] [-build=1] [-landscape | -portrait] [-fontdp=10] [-theme=<name>]" + hb_eol() + ;
                "                 [-env=NAME=value] [-log] [-storage] [hbmk2 options]" + hb_eol() + ;
                "  hbrun hbapk.hb -setup     Harbour and Harbour-CUI for Android, once" + hb_eol() )
        ErrorLevel( 1 )
        RETURN
    ENDIF

    FindTools()
    IF lSetup
        Setup()
        IF Empty( cIn )
            RETURN
        ENDIF
    ENDIF
    IF ! hb_FileExists( s_cHb + "lib/android/clang/libhbvm.a" ) .OR. ! hb_FileExists( s_cCui + "lib/android/clang/libhbcui.a" )
        Fail( "Harbour or Harbour-CUI is not built for Android yet: hbrun hbapk.hb -setup" )
    ENDIF

    cIn := hb_PathNormalize( hb_PathJoin( hb_cwd(), cIn ) )
    cName := hb_FNameName( cIn )
    hb_default( @cLabel, "" )
    IF Empty( cLabel )
        cLabel := cName
    ENDIF
    IF Empty( cId )
        cId := "org.harbour." + Lower( Ident( cName ) )
    ENDIF
    IF Empty( cOut )
        cOut := hb_FNameDir( cIn ) + cName + ".apk"
    ENDIF
    cOut := hb_PathNormalize( hb_PathJoin( hb_cwd(), cOut ) )
    cWork := hb_FNameDir( cIn ) + ".hbmk" + hb_ps() + "android" + hb_ps() + cName + hb_ps()
    hb_DirBuild( cWork + "obj" )

    /* 1. the program: libmain.so */
    OutStd( "=== " + cName + ": libmain.so" + hb_eol() )
    cSo := cWork + "libmain.so"
    AAdd( aHbmk, "-o" + cSo )
    AAdd( aHbmk, "-workdir=" + cWork + "obj" )
    IF Run( Q( HbBin( "hbmk2" ) ) + " " + Q( cIn ) + " " + Q( s_cGui + "hbimgui.hbc" ) + " " + ;
            "-plat=android -comp=clang -q0 -cflag=--target=" + TRIPLE + " -cflag=-fPIC " + ;
            "-ldflag=--target=" + TRIPLE + " -ldflag=-shared -ldflag=-s " + Q( "-ldflag=-Wl,-u,SDL_main" ) + " " + ;
            Q( "-ldflag=-Wl,--whole-archive " + s_cGui + "third_party/sdl3-android/lib/libSDL3.a -Wl,--no-whole-archive" ) + ;
            " -lc++_static -lc++abi " + ArgList( aHbmk ) ) != 0 .OR. ! hb_FileExists( cSo )
        Fail( cName + ": libmain.so was not built - see the messages above" )
    ENDIF

    /* 2. the package */
    OutStd( "=== " + hb_FNameNameExt( cOut ) + hb_eol() )
    Package( cWork, cSo, cId, cLabel, cIcon, cVer, cBuild, cOrient, cOut, cKs, cKsPass, cAlias, cKeyPass )
    OutStd( "Done: " + cOut + hb_eol() + ;
            "  install:  adb install -r " + Q( cOut ) + hb_eol() )

RETURN

/*------------------------------------------------------------ the tools */

STATIC PROCEDURE FindTools()

    LOCAL c, a, cHost

    /* Harbour-GUI = the folder above this script; Harbour-CUI next to it */
    s_cGui := hb_PathNormalize( hb_FNameDir( hb_PathJoin( hb_cwd(), __FILE__ ) ) + ".." + hb_ps() )
    IF ! Empty( GetEnv( "HBGUI" ) )
        s_cGui := DirSep( GetEnv( "HBGUI" ) )
    ENDIF
    /* Harbour-CUI next to it (Harbour-CUI-main: GitHub's zip), or HBCUI */
    s_cCui := hb_PathNormalize( s_cGui + ".." + hb_ps() + "Harbour-CUI" + hb_ps() )
    IF ! hb_FileExists( s_cCui + "hbcui.hbc" )
        s_cCui := hb_PathNormalize( s_cGui + ".." + hb_ps() + "Harbour-CUI-main" + hb_ps() )
    ENDIF
    IF ! Empty( GetEnv( "HBCUI" ) )
        s_cCui := DirSep( GetEnv( "HBCUI" ) )
    ENDIF
    IF ! hb_FileExists( s_cGui + "hbimgui.hbc" ) .OR. ! hb_FileExists( s_cCui + "hbcui.hbc" )
        Fail( "Harbour-GUI / Harbour-CUI not found (" + s_cGui + "), set HBGUI / HBCUI" )
    ENDIF
    /* Harbour: the tree of hbmk2 (bin/<plat>/<comp>/): HBMK2 = its path, HB_BIN = its
       folder, else hbmk2 on the PATH */
    DO CASE
    CASE ! Empty( GetEnv( "HBMK2" ) ) .AND. hb_FileExists( GetEnv( "HBMK2" ) )
        s_cHbBin := hb_FNameDir( GetEnv( "HBMK2" ) )
    CASE ! Empty( GetEnv( "HB_BIN" ) )
        s_cHbBin := DirSep( GetEnv( "HB_BIN" ) )
    OTHERWISE
        s_cHbBin := hb_FNameDir( OnPath( Exe( "hbmk2" ) ) )
    ENDCASE
    IF Empty( s_cHbBin ) .OR. ! hb_FileExists( s_cHbBin + Exe( "hbmk2" ) )
        Fail( "hbmk2 was not found: put Harbour's bin folder on the PATH, or set HBMK2=<path of hbmk2>" )
    ENDIF
    s_cHb := hb_PathNormalize( s_cHbBin + ".." + hb_ps() + ".." + hb_ps() + ".." + hb_ps() )

    /* the SDK, its newest build-tools and platform, the NDK */
    s_cSdk := GetEnv( "ANDROID_HOME" )
    IF Empty( s_cSdk )
        s_cSdk := GetEnv( "ANDROID_SDK_ROOT" )
    ENDIF
    IF Empty( s_cSdk )
        s_cSdk := IIF( IsWin(), GetEnv( "LOCALAPPDATA" ) + "\Android\Sdk", GetEnv( "HOME" ) + "/Android/Sdk" )
    ENDIF
    s_cSdk := DirSep( s_cSdk )
    IF ! hb_DirExists( s_cSdk + "platforms" )
        Fail( "the Android SDK was not found (" + s_cSdk + "): set ANDROID_HOME" )
    ENDIF
    s_cBt := Newest( s_cSdk + "build-tools" + hb_ps(), "" )
    c := Newest( s_cSdk + "platforms" + hb_ps(), "android-" )
    IF Empty( s_cBt ) .OR. Empty( c )
        Fail( "the SDK has no build-tools or no platform: sdkmanager " + Chr( 34 ) + "build-tools;36.0.0" + Chr( 34 ) + " " + Chr( 34 ) + "platforms;android-36" + Chr( 34 ) )
    ENDIF
    s_cJar := c + "android.jar"
    s_cNdk := GetEnv( "ANDROID_NDK_HOME" )
    IF Empty( s_cNdk )
        s_cNdk := Newest( s_cSdk + "ndk" + hb_ps(), "" )
    ENDIF
    IF Empty( s_cNdk )
        Fail( "the NDK was not found: sdkmanager " + Chr( 34 ) + "ndk;28.2.13676358" + Chr( 34 ) + " (or set ANDROID_NDK_HOME)" )
    ENDIF
    cHost := IIF( IsWin(), "windows-x86_64", IIF( "DARWIN" $ Upper( hb_Version( HB_VERSION_PLATFORM ) ), "darwin-x86_64", "linux-x86_64" ) )
    s_cNdk := DirSep( s_cNdk ) + "toolchains" + hb_ps() + "llvm" + hb_ps() + "prebuilt" + hb_ps() + cHost + hb_ps() + "bin" + hb_ps()

    /* the JDK: JAVA_HOME, else javac on the PATH, else the newest in Program Files */
    s_cJdk := ""
    IF ! Empty( GetEnv( "JAVA_HOME" ) ) .AND. hb_FileExists( DirSep( GetEnv( "JAVA_HOME" ) ) + "bin" + hb_ps() + Exe( "javac" ) )
        s_cJdk := DirSep( GetEnv( "JAVA_HOME" ) ) + "bin" + hb_ps()
    ELSEIF IsWin()
        /* a 32-bit hbrun sees "Program Files (x86)" as ProgramFiles */
        a := Newest( IIF( Empty( GetEnv( "ProgramW6432" ) ), GetEnv( "ProgramFiles" ), GetEnv( "ProgramW6432" ) ) + "\Java\", "jdk" )
        IF ! Empty( a )
            s_cJdk := a + "bin\"
        ENDIF
    ENDIF
    IF Empty( s_cJdk ) .AND. Empty( OnPath( Exe( "javac" ) ) )
        Fail( "a JDK was not found (javac): set JAVA_HOME" )
    ENDIF

    /* hbmk2 builds a library with "ar": the NDK's llvm-ar under that name */
    s_cTmpBin := DirSep( hb_DirTemp() ) + "hbapk-bin" + hb_ps()
    hb_DirBuild( s_cTmpBin )
    IF ! hb_FileExists( s_cTmpBin + Exe( "ar" ) )
        hb_FCopy( s_cNdk + Exe( "llvm-ar" ), s_cTmpBin + Exe( "ar" ) )
        IF ! IsWin()
            hb_processRun( "chmod +x " + Q( s_cTmpBin + "ar" ) )
        ENDIF
    ENDIF
    hb_SetEnv( "PATH", s_cTmpBin + hb_osPathListSeparator() + s_cNdk + hb_osPathListSeparator() + ;
               s_cHbBin + hb_osPathListSeparator() + IIF( Empty( s_cJdk ), "", s_cJdk + hb_osPathListSeparator() ) + GetEnv( "PATH" ) )
    hb_SetEnv( "HB_COMPILER", "" )
    hb_SetEnv( "HB_PLATFORM", "" )

RETURN

/* Harbour's libraries for Android (from its source tree) and Harbour-CUI's */
STATIC PROCEDURE Setup()

    LOCAL cMake

    IF ! hb_FileExists( s_cHb + "lib/android/clang/libhbvm.a" )
        IF ! hb_DirExists( s_cHb + "src" + hb_ps() + "vm" )
            Fail( "Harbour's source tree was not found (" + s_cHb + "): hbmk2 / hbrun of a Harbour built from source" )
        ENDIF
        OutStd( "=== Harbour for Android (" + s_cHb + "lib/android/clang)" + hb_eol() )
        hb_SetEnv( "HB_PLATFORM", "android" )
        hb_SetEnv( "HB_COMPILER", "clang" )
        hb_SetEnv( "HB_HOST_BIN", s_cHbBin )
        /* the DENY_* emulation (shared / exclusive USE) with POSIX locks: Android's
           shared storage (/storage/emulated: Download, ...) has no flock() (ENOSYS),
           fcntl() locks work there */
        hb_SetEnv( "HB_USER_CFLAGS", "--target=" + TRIPLE + " -fPIC -DHB_USE_BSDLOCKS_OFF" )
        hb_SetEnv( "HB_USER_LDFLAGS", "--target=" + TRIPLE )
        hb_SetEnv( "HB_BUILD_PARTS", "lib" )
        hb_SetEnv( "HB_BUILD_DYN", "no" )
        cMake := IIF( IsWin(), Q( s_cHb + "win-make.exe" ), "make" )
        IF Run( cMake + " -C " + Q( s_cHb + "src" ) + " -j8 AR=" + Q( s_cNdk + Exe( "llvm-ar" ) ) ) != 0 .OR. ;
           ! hb_FileExists( s_cHb + "lib/android/clang/libhbvm.a" )
            Fail( "Harbour was not built for Android - see the messages above" )
        ENDIF
        hb_SetEnv( "HB_PLATFORM", "" )
        hb_SetEnv( "HB_COMPILER", "" )
    ENDIF
    OutStd( "=== Harbour-CUI for Android" + hb_eol() )
    IF Run( Q( HbBin( "hbmk2" ) ) + " " + Q( s_cCui + "hbcui.hbp" ) + " -plat=android -comp=clang -q0 " + ;
            "-cflag=--target=" + TRIPLE + " -cflag=-fPIC" ) != 0
        Fail( "Harbour-CUI was not built for Android - see the messages above" )
    ENDIF

RETURN

/*------------------------------------------------------------ the package */

STATIC PROCEDURE Package( cWork, cSo, cId, cLabel, cIcon, cVer, cBuild, cOrient, cOut, cKs, cKsPass, cAlias, cKeyPass )

    LOCAL cJava := cWork + "java" + hb_ps(), cCls := cWork + "classes" + hb_ps(), cDex := cWork + "dex" + hb_ps()
    LOCAL cPkg := cWork + "pkg" + hb_ps(), cRes := cWork + "res" + hb_ps(), cDir, aFiles := {}, c, cBase, cFlat := ""

    DelTree( cJava ) ; DelTree( cCls ) ; DelTree( cDex ) ; DelTree( cPkg ) ; DelTree( cRes )
    /* SDL's activity and ours, which loads only libmain.so (SDL is linked into it) */
    CopyTree( s_cGui + "android" + hb_ps() + "java" + hb_ps(), cJava )
    cDir := cJava + StrTran( cId, ".", hb_ps() ) + hb_ps()
    hb_DirBuild( cDir )
    hb_MemoWrit( cDir + "HarbourActivity.java", Activity( cId ) )
    JavaFiles( cJava, aFiles )
    hb_DirBuild( cCls )
    hb_MemoWrit( cWork + "javac.txt", ArgList( aFiles ) )
    IF Run( Q( JdkBin( "javac" ) ) + " -nowarn -source 11 -target 11 -encoding UTF-8 -Xlint:-options -classpath " + Q( s_cJar ) + ;
            " -d " + QD( cCls ) + " @" + Q( cWork + "javac.txt" ) ) != 0
        Fail( "javac failed" )
    ENDIF
    aFiles := {}
    ClassFiles( cCls, aFiles )
    hb_DirBuild( cDex )
    hb_MemoWrit( cWork + "d8.txt", ArgLines( aFiles ) )     /* one per line for d8 */
    IF Run( Tool( "d8" ) + " --release --min-api " + API_MIN + " --lib " + Q( s_cJar ) + " --output " + QD( cDex ) + ;
            " @" + Q( cWork + "d8.txt" ) ) != 0
        Fail( "d8 failed" )
    ENDIF

    /* the icon */
    IF Empty( cIcon )
        cIcon := s_cGui + "android" + hb_ps() + "ic_launcher.png"
    ENDIF
    IF hb_FileExists( cIcon )
        hb_DirBuild( cRes + "mipmap" )
        hb_FCopy( cIcon, cRes + "mipmap" + hb_ps() + "ic_launcher.png" )
        cFlat := cWork + "res.zip"
        FErase( cFlat )
        IF Run( Q( s_cBt + Exe( "aapt2" ) ) + " compile --dir " + QD( cRes ) + " -o " + Q( cFlat ) ) != 0
            Fail( "aapt2 compile failed" )
        ENDIF
    ENDIF

    hb_MemoWrit( cWork + "AndroidManifest.xml", Manifest( cId, cLabel, cVer, cBuild, cOrient, ! Empty( cFlat ), Empty( cKs ) ) )
    cBase := cWork + "base.apk"
    FErase( cBase )
    IF Run( Q( s_cBt + Exe( "aapt2" ) ) + " link -o " + Q( cBase ) + " -I " + Q( s_cJar ) + ;
            " --manifest " + Q( cWork + "AndroidManifest.xml" ) + " --min-sdk-version " + API_MIN + ;
            " --target-sdk-version " + API_TARGET + IIF( Empty( cFlat ), "", " " + Q( cFlat ) ) ) != 0
        Fail( "aapt2 link failed" )
    ENDIF
    /* classes.dex and the library into it (aapt add keeps the paths as given) */
    hb_DirBuild( cPkg + "lib" + hb_ps() + "arm64-v8a" )
    hb_FCopy( cDex + "classes.dex", cPkg + "classes.dex" )
    hb_FCopy( cSo, cPkg + "lib" + hb_ps() + "arm64-v8a" + hb_ps() + "libmain.so" )
    c := hb_cwd( cPkg )
    IF Run( Q( s_cBt + Exe( "aapt" ) ) + " add " + Q( cBase ) + " classes.dex lib/arm64-v8a/libmain.so" ) != 0
        hb_cwd( c )
        Fail( "aapt add failed" )
    ENDIF
    hb_cwd( c )
    FErase( cWork + "aligned.apk" )
    IF Run( Q( s_cBt + Exe( "zipalign" ) ) + " -f -p 4 " + Q( cBase ) + " " + Q( cWork + "aligned.apk" ) ) != 0
        Fail( "zipalign failed" )
    ENDIF

    /* signed: the given key, else the debug key */
    IF Empty( cKs )
        cKs := DirSep( IIF( IsWin(), GetEnv( "USERPROFILE" ), GetEnv( "HOME" ) ) ) + ".android" + hb_ps() + "debug.keystore"
        cKsPass := "android"
        cKeyPass := "android"
        cAlias := "androiddebugkey"
        IF ! hb_FileExists( cKs )
            hb_DirBuild( hb_FNameDir( cKs ) )
            IF Run( Q( JdkBin( "keytool" ) ) + " -genkeypair -keystore " + Q( cKs ) + " -storepass android -keypass android" + ;
                    " -alias androiddebugkey -keyalg RSA -keysize 2048 -validity 10000 -dname " + Q( "CN=Android Debug,O=Android,C=US" ) ) != 0
                Fail( "keytool failed (the debug key)" )
            ENDIF
        ENDIF
    ENDIF
    FErase( cOut )
    IF Run( Tool( "apksigner" ) + " sign --ks " + Q( cKs ) + " --ks-pass pass:" + cKsPass + ;
            IIF( Empty( cAlias ), "", " --ks-key-alias " + cAlias ) + ;
            IIF( Empty( cKeyPass ), "", " --key-pass pass:" + cKeyPass ) + ;
            " --out " + Q( cOut ) + " " + Q( cWork + "aligned.apk" ) ) != 0 .OR. ! hb_FileExists( cOut )
        Fail( "apksigner failed" )
    ENDIF

RETURN

/* SDL's activity loading only libmain.so (SDL is linked into it). Before the
   program starts: where the shared storage is (HG_STORAGE, HG_DOWNLOAD) and the app's
   own folder (HG_FILES) as environment variables; with -storage the access is
   asked once (the user may refuse; Settings - Apps grants it later) */
STATIC FUNCTION Activity( cId )

    LOCAL e := hb_eol()

RETURN "package " + cId + ";" + e + e + ;
    "import android.content.Intent;" + e + ;
    "import android.content.SharedPreferences;" + e + ;
    "import android.content.pm.PackageManager;" + e + ;
    "import android.net.Uri;" + e + ;
    "import android.os.Build;" + e + ;
    "import android.os.Bundle;" + e + ;
    "import android.os.Environment;" + e + ;
    "import android.provider.Settings;" + e + ;
    "import org.libsdl.app.SDLActivity;" + e + e + ;
    "public class HarbourActivity extends SDLActivity {" + e + ;
    "    private static final boolean STORAGE = " + IIF( s_lStorage, "true", "false" ) + ";" + e + e + ;
    "    @Override" + e + ;
    "    protected String[] getLibraries() {" + e + ;
    '        return new String[] { "main" };' + e + ;
    "    }" + e + e + ;
    "    @Override" + e + ;
    "    protected void onCreate( Bundle state ) {" + e + ;
    "        super.onCreate( state );         /* loads libmain.so; main() starts later */" + e + ;
    '        setEnv( "HG_FILES", path( getFilesDir() ) );' + e + ;
    '        setEnv( "HG_STORAGE", path( Environment.getExternalStorageDirectory() ) );' + e + ;
    '        setEnv( "HG_DOWNLOAD", path( Environment.getExternalStoragePublicDirectory( Environment.DIRECTORY_DOWNLOADS ) ) );' + e + ;
    "        if( STORAGE )" + e + ;
    "            askStorage();" + e + ;
    "    }" + e + e + ;
    "    /* through SDL (native code), not android.system.Os: where arm64 code is" + e + ;
    "       translated (x86_64 emulators) it has a C library of its own */" + e + ;
    "    /* /data/data/<id>/files as the program's current folder (not /data/user/0/...) */" + e + ;
    "    private static String path( java.io.File f ) {" + e + ;
    "        try { return f.getCanonicalPath(); } catch( Exception ex ) { return f.getAbsolutePath(); }" + e + ;
    "    }" + e + e + ;
    "    private static void setEnv( String name, String value ) {" + e + ;
    "        try { nativeSetenv( name, value ); } catch( Throwable t ) { }" + e + ;
    "    }" + e + e + ;
    "    private void askStorage() {" + e + ;
    '        SharedPreferences pref = getSharedPreferences( "harbour", MODE_PRIVATE );' + e + ;
    '        if( pref.getBoolean( "storageAsked", false ) )' + e + ;
    "            return;" + e + ;
    "        if( Build.VERSION.SDK_INT >= 30 ) {" + e + ;
    "            if( Environment.isExternalStorageManager() )" + e + ;
    "                return;" + e + ;
    "            try {" + e + ;
    "                startActivity( new Intent( Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION," + e + ;
    '                                           Uri.parse( "package:" + getPackageName() ) ) );' + e + ;
    "            } catch( Exception ex ) {" + e + ;
    "                try { startActivity( new Intent( Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION ) ); }" + e + ;
    "                catch( Exception ex2 ) { }" + e + ;
    "            }" + e + ;
    "        } else if( Build.VERSION.SDK_INT >= 23 ) {" + e + ;
    "            if( checkSelfPermission( android.Manifest.permission.WRITE_EXTERNAL_STORAGE ) == PackageManager.PERMISSION_GRANTED )" + e + ;
    "                return;" + e + ;
    "            requestPermissions( new String[] { android.Manifest.permission.READ_EXTERNAL_STORAGE," + e + ;
    "                                               android.Manifest.permission.WRITE_EXTERNAL_STORAGE }, 7301 );" + e + ;
    "        }" + e + ;
    '        pref.edit().putBoolean( "storageAsked", true ).apply();' + e + ;
    "    }" + e + ;
    "}" + e

STATIC FUNCTION Manifest( cId, cLabel, cVer, cBuild, cOrient, lIcon, lDebug )

    LOCAL e := hb_eol(), cEnv := "", a

    /* SDLActivity sets SDL_ENV.<name> meta-data as environment variables */
    FOR EACH a IN s_aEnv
        cEnv += '        <meta-data android:name="SDL_ENV.' + Xml( a[ 1 ] ) + '" android:value="' + Xml( a[ 2 ] ) + '"/>' + e
    NEXT

RETURN '<?xml version="1.0" encoding="utf-8"?>' + e + ;
    '<manifest xmlns:android="http://schemas.android.com/apk/res/android"' + e + ;
    '    package="' + cId + '" android:versionCode="' + cBuild + '" android:versionName="' + Xml( cVer ) + '">' + e + ;
    '    <uses-feature android:glEsVersion="0x00030000" />' + e + ;
    '    <uses-feature android:name="android.hardware.touchscreen" android:required="false" />' + e + ;
    '    <uses-permission android:name="android.permission.INTERNET" />' + e + ;
    IIF( s_lStorage, ;
    '    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />' + e + ;
    '    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="29" />' + e + ;
    '    <uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE" />' + e, "" ) + ;
    '    <application android:label="' + Xml( cLabel ) + '" android:allowBackup="true"' + ;
    IIF( lIcon, ' android:icon="@mipmap/ic_launcher"', '' ) + ;
    IIF( lDebug, ' android:debuggable="true"', '' ) + e + ;
    '        android:theme="@android:style/Theme.NoTitleBar.Fullscreen"' + e + ;
    '        android:hardwareAccelerated="true" android:extractNativeLibs="true"' + ;
    IIF( s_lStorage, ' android:requestLegacyExternalStorage="true"', "" ) + '>' + e + ;
    cEnv + ;
    '        <activity android:name="' + cId + '.HarbourActivity" android:label="' + Xml( cLabel ) + '"' + e + ;
    '            android:alwaysRetainTaskState="true" android:launchMode="singleInstance"' + ;
    IIF( Empty( cOrient ), '', ' android:screenOrientation="' + cOrient + '"' ) + e + ;
    '            android:configChanges="layoutDirection|locale|orientation|uiMode|screenLayout|screenSize|smallestScreenSize|keyboard|keyboardHidden|navigation"' + e + ;
    '            android:windowSoftInputMode="adjustPan"' + e + ;
    '            android:preferMinimalPostProcessing="true" android:exported="true">' + e + ;
    '            <intent-filter>' + e + ;
    '                <action android:name="android.intent.action.MAIN" />' + e + ;
    '                <category android:name="android.intent.category.LAUNCHER" />' + e + ;
    '            </intent-filter>' + e + ;
    '        </activity>' + e + ;
    '    </application>' + e + ;
    '</manifest>' + e

/*------------------------------------------------------------ helpers */

STATIC FUNCTION Run( cCmd )

    LOCAL n

    IF IsWin()
        cCmd := "cmd /s /c " + Chr( 34 ) + cCmd + Chr( 34 )     /* .bat tools (d8, apksigner) need cmd */
    ENDIF
    n := hb_processRun( cCmd )

RETURN n

STATIC PROCEDURE Fail( c )
    OutErr( "hbapk: " + c + hb_eol() )
    ErrorLevel( 1 )
    QUIT
RETURN

STATIC FUNCTION IsWin()
RETURN hb_ps() == Chr( 92 )

/* a folder in quotes: without its last separator (\" escapes the quote on Windows) */
STATIC FUNCTION QD( c )
RETURN Q( IIF( Right( c, 1 ) $ "/\", hb_StrShrink( c, 1 ), c ) )

STATIC FUNCTION Q( c )
RETURN Chr( 34 ) + c + Chr( 34 )

STATIC FUNCTION ArgList( a )

    LOCAL c := "", x

    FOR EACH x IN a
        c += IIF( Empty( c ), "", " " ) + IIF( " " $ x .AND. ! Left( x, 1 ) == Chr( 34 ), Q( x ), x )
    NEXT

RETURN c

STATIC FUNCTION ArgLines( a )

    LOCAL c := "", x

    FOR EACH x IN a
        c += x + hb_eol()
    NEXT

RETURN c

STATIC FUNCTION Exe( c )
RETURN c + IIF( IsWin(), ".exe", "" )

/* d8 / apksigner: their jar run by java (d8.bat garbles some arguments) */
STATIC FUNCTION Tool( c )
RETURN Q( JdkBin( "java" ) ) + IIF( c == "d8", " -Xmx1024M -cp " + Q( s_cBt + "lib" + hb_ps() + "d8.jar" ) + " com.android.tools.r8.D8", ;
                                   " -jar " + Q( s_cBt + "lib" + hb_ps() + c + ".jar" ) )

STATIC FUNCTION HbBin( c )
RETURN s_cHbBin + Exe( c )

STATIC FUNCTION JdkBin( c )
RETURN IIF( Empty( s_cJdk ), Exe( c ), s_cJdk + Exe( c ) )

STATIC FUNCTION DirSep( c )
RETURN IIF( Right( c, 1 ) $ "/\", c, c + hb_ps() )

/* the newest sub folder (by version) whose name starts with cPrefix, "" = none */
STATIC FUNCTION Newest( cDir, cPrefix )

    LOCAL a, x, cBest := "", cKey, cBestKey := ""

    a := hb_vfDirectory( cDir + "*", "D" )
    FOR EACH x IN a
        IF "D" $ x[ F_ATTR ] .AND. !( x[ F_NAME ] == "." .OR. x[ F_NAME ] == ".." ) .AND. Left( x[ F_NAME ], Len( cPrefix ) ) == cPrefix
            cKey := VerKey( SubStr( x[ F_NAME ], Len( cPrefix ) + 1 ) )
            IF Empty( cBest ) .OR. cKey > cBestKey
                cBestKey := cKey
                cBest := cDir + x[ F_NAME ] + hb_ps()
            ENDIF
        ENDIF
    NEXT

RETURN cBest

STATIC FUNCTION VerKey( c )

    LOCAL k := "", x

    FOR EACH x IN hb_ATokens( c, "." )
        k += StrZero( Val( x ), 10 )
    NEXT

RETURN k

STATIC FUNCTION OnPath( c )

    LOCAL x

    FOR EACH x IN hb_ATokens( GetEnv( "PATH" ), hb_osPathListSeparator() )
        IF ! Empty( x ) .AND. hb_FileExists( DirSep( x ) + c )
            RETURN DirSep( x ) + c
        ENDIF
    NEXT

RETURN ""

STATIC FUNCTION Ident( c )

    LOCAL r := "", x

    FOR EACH x IN c
        IF IsAlpha( x ) .OR. IsDigit( x ) .OR. x == "_"
            r += x
        ENDIF
    NEXT
    IF Empty( r ) .OR. IsDigit( Left( r, 1 ) )
        r := "app" + r
    ENDIF

RETURN r

STATIC FUNCTION Xml( c )
RETURN StrTran( StrTran( StrTran( StrTran( c, "&", "&amp;" ), "<", "&lt;" ), ">", "&gt;" ), Chr( 34 ), "&quot;" )

STATIC PROCEDURE JavaFiles( cDir, a )

    LOCAL x

    FOR EACH x IN hb_vfDirectory( cDir + "*", "D" )
        IF "D" $ x[ F_ATTR ]
            IF !( x[ F_NAME ] == "." .OR. x[ F_NAME ] == ".." )
                JavaFiles( cDir + x[ F_NAME ] + hb_ps(), a )
            ENDIF
        ELSEIF Lower( hb_FNameExt( x[ F_NAME ] ) ) == ".java"
            AAdd( a, cDir + x[ F_NAME ] )
        ENDIF
    NEXT

RETURN

STATIC PROCEDURE ClassFiles( cDir, a )

    LOCAL x

    FOR EACH x IN hb_vfDirectory( cDir + "*", "D" )
        IF "D" $ x[ F_ATTR ]
            IF !( x[ F_NAME ] == "." .OR. x[ F_NAME ] == ".." )
                ClassFiles( cDir + x[ F_NAME ] + hb_ps(), a )
            ENDIF
        ELSEIF Lower( hb_FNameExt( x[ F_NAME ] ) ) == ".class"
            AAdd( a, cDir + x[ F_NAME ] )
        ENDIF
    NEXT

RETURN

STATIC PROCEDURE CopyTree( cFrom, cTo )

    LOCAL x

    hb_DirBuild( cTo )
    FOR EACH x IN hb_vfDirectory( cFrom + "*", "D" )
        IF "D" $ x[ F_ATTR ]
            IF !( x[ F_NAME ] == "." .OR. x[ F_NAME ] == ".." )
                CopyTree( cFrom + x[ F_NAME ] + hb_ps(), cTo + x[ F_NAME ] + hb_ps() )
            ENDIF
        ELSE
            hb_FCopy( cFrom + x[ F_NAME ], cTo + x[ F_NAME ] )
        ENDIF
    NEXT

RETURN

STATIC PROCEDURE DelTree( cDir )

    LOCAL x

    IF ! hb_DirExists( cDir )
        RETURN
    ENDIF
    FOR EACH x IN hb_vfDirectory( cDir + "*", "D" )
        IF "D" $ x[ F_ATTR ]
            IF !( x[ F_NAME ] == "." .OR. x[ F_NAME ] == ".." )
                DelTree( cDir + x[ F_NAME ] + hb_ps() )
            ENDIF
        ELSE
            FErase( cDir + x[ F_NAME ] )
        ENDIF
    NEXT
    hb_DirDelete( cDir )

RETURN
