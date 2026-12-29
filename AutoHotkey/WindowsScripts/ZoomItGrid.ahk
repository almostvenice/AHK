#Requires AutoHotkey v2.0
#SingleInstance Off

; Grid starts this with one argument. ZoomIt must already be installed.
; Capture actions save a PNG under Pictures\Screenshots so the user is not
; left in ZoomIt's Save As dialog. Draw, record, copy, and launch use ZoomIt.

CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"

action := A_Args.Length ? A_Args[1] : ""
if action = ""
    ExitApp

if action = "launch"
    EnsureZoomIt()
else if action = "annotate"
    StartAnnotate()
else if action = "snip"
    CaptureSnip()
else if action = "last"
    CaptureLast()
else if action = "window"
    CaptureWindow()
else if action = "screen"
    CaptureScreen()
else if action = "box"
    HoldShape(false)
else if action = "arrow"
    HoldShape(true)
else if action = "record"
    ToggleRecord()
else if action = "save"
    SaveAnnotation()
else if action = "openlast"
    OpenLastCapture()
else if action = "minimize"
    Send "{Esc}"

ExitApp

EnsureZoomIt() {
    if ZoomItRunning()
        return true
    exe := FindZoomIt()
    if exe = ""
        return false
    Run '"' exe '"'
    return WaitForZoomIt(8000)
}

ZoomItRunning() {
    return ProcessExist("ZoomIt64.exe") || ProcessExist("ZoomIt.exe") || ProcessExist("PowerToys.ZoomIt.exe")
}

WaitForZoomIt(timeoutMs) {
    deadline := A_TickCount + timeoutMs
    while A_TickCount < deadline {
        if ZoomItRunning()
            return true
        Sleep 100
    }
    return ZoomItRunning()
}

FindZoomIt() {
    localApp := EnvGet("LOCALAPPDATA")
    programFiles := EnvGet("ProgramFiles")
    programFilesX86 := EnvGet("ProgramFiles(x86)")
    candidates := [
        localApp "\Microsoft\PowerToys\PowerToys.ZoomIt.exe",
        programFiles "\PowerToys\PowerToys.ZoomIt.exe",
        programFilesX86 "\PowerToys\PowerToys.ZoomIt.exe",
        "C:\Sysinternals\ZoomIt64.exe",
        "C:\Sysinternals\ZoomIt.exe",
        programFiles "\Sysinternals\ZoomIt64.exe",
        A_ScriptDir "\ZoomIt64.exe",
        A_ScriptDir "\ZoomIt.exe"
    ]
    for path in candidates {
        if FileExist(path)
            return path
    }
    return ""
}

StartAnnotate() {
    if !EnsureZoomIt()
        return
    Sleep 200
    Send "^2"
}

ToggleRecord() {
    if !EnsureZoomIt()
        return
    Sleep 200
    Send "^5"
}

HoldShape(arrow) {
    if !EnsureZoomIt()
        return
    KeyWait "LButton"
    Send "{Ctrl down}"
    if arrow
        Send "{Shift down}"
    finished := false
    if KeyWait("LButton", "D T60") && KeyWait("LButton", "T60")
        finished := true
    Send "{Ctrl up}"
    if arrow
        Send "{Shift up}"
}

CaptureSnip() {
    KeyWait "LButton"
    if !KeyWait("LButton", "D T60")
        ExitApp
    MouseGetPos &x1, &y1
    if !KeyWait("LButton", "T60")
        ExitApp
    MouseGetPos &x2, &y2
    Sleep 700
    x := Min(x1, x2)
    y := Min(y1, y2)
    w := Abs(x2 - x1)
    h := Abs(y2 - y1)
    if (w < 8 || h < 8)
        ExitApp
    SaveRect(x, y, w, h, "Snip")
}

CaptureLast() {
    state := A_Temp "\ZoomItGrid-last.txt"
    if !FileExist(state)
        ExitApp
    parts := StrSplit(Trim(FileRead(state)), ",")
    if parts.Length < 4
        ExitApp
    SaveRect(Integer(parts[1]), Integer(parts[2]), Integer(parts[3]), Integer(parts[4]), "Snip")
}

CaptureWindow() {
    ; The dwell that started this cell leaves the pointer on Grid. Wait until
    ; gaze moves onto the window to capture.
    Sleep 2000
    MouseGetPos , , &hwnd
    if !hwnd
        return
    try title := WinGetTitle("ahk_id " hwnd)
    catch
        return
    if InStr(title, "Grid 3")
        return
    try WinGetPos &x, &y, &w, &h, "ahk_id " hwnd
    catch
        return
    if (w < 8 || h < 8)
        return
    SaveRect(x, y, w, h, "Window")
}

CaptureScreen() {
    SaveRect(0, 0, A_ScreenWidth, A_ScreenHeight, "Screen")
}

SaveAnnotation() {
    Sleep 300
    SaveRect(0, 0, A_ScreenWidth, A_ScreenHeight, "Annotate")
    Send "{Esc}"
}

OpenLastCapture() {
    latest := LatestScreenshot()
    if latest = ""
        return
    Run '"' latest '"'
}

LatestScreenshot() {
    folder := EnvGet("USERPROFILE") "\Pictures\Screenshots"
    if !DirExist(folder)
        return ""
    latest := ""
    latestTime := 0
    loop files folder "\*.*", "R" {
        if A_LoopFileExt ~= "i)^(png|jpe?g|gif|bmp|webp)$" && (Number(A_LoopFileTimeModified) > latestTime) {
            latestTime := Number(A_LoopFileTimeModified)
            latest := A_LoopFileFullPath
        }
    }
    return latest
}

SaveRect(x, y, w, h, prefix) {
    folder := EnvGet("USERPROFILE") "\Pictures\Screenshots\" FormatTime(, "yyyy-MM")
    DirCreate folder
    path := folder "\" prefix " " FormatTime(, "yyyy-MM-dd HHmmss") ".png"
    SaveScreenRect(x, y, w, h, path)
    state := A_Temp "\ZoomItGrid-last.txt"
    try FileDelete state
    FileAppend x "," y "," w "," h, state
}

SaveScreenRect(x, y, w, h, path) {
    token := 0
    startup := Buffer(A_PtrSize = 8 ? 24 : 16, 0)
    NumPut("UInt", 1, startup, 0)
    if DllCall("gdiplus\GdiplusStartup", "Ptr*", &token, "Ptr", startup, "Ptr", 0) != 0
        return

    hdc := DllCall("GetDC", "Ptr", 0, "Ptr")
    mem := DllCall("CreateCompatibleDC", "Ptr", hdc, "Ptr")
    bmp := DllCall("CreateCompatibleBitmap", "Ptr", hdc, "Int", w, "Int", h, "Ptr")
    old := DllCall("SelectObject", "Ptr", mem, "Ptr", bmp, "Ptr")
    DllCall("BitBlt", "Ptr", mem, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", hdc, "Int", x, "Int", y, "UInt", 0x00CC0020)
    DllCall("SelectObject", "Ptr", mem, "Ptr", old)

    pBitmap := 0
    DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", bmp, "Ptr", 0, "Ptr*", &pBitmap)
    DllCall("gdiplus\GdipSaveImageToFile", "Ptr", pBitmap, "Str", path, "Ptr", PngEncoder(), "Ptr", 0)
    try {
        DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
        DllCall("DeleteObject", "Ptr", bmp)
        DllCall("DeleteDC", "Ptr", mem)
        DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdc)
        DllCall("gdiplus\GdiplusShutdown", "Ptr", token)
    }
}

PngEncoder() {
    static clsid := 0
    if IsObject(clsid)
        return clsid
    clsid := Buffer(16)
    DllCall("ole32\CLSIDFromString", "Str", "{557CF406-1A04-11D3-9A73-0000F81EF32E}", "Ptr", clsid)
    return clsid
}
