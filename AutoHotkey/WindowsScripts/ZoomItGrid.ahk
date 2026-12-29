#Requires AutoHotkey v2.0
#SingleInstance Off

; Grid starts this with one argument. ZoomIt must already be installed.
; Capture actions save a PNG under the OneDrive Screenshots folder so the user is not
; left in ZoomIt's Save As dialog. Draw, record, copy, and launch use ZoomIt.

CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"

action := A_Args.Length ? A_Args[1] : ""
if action = ""
    ExitApp

if action = "launch" {
    EnsureZoomIt()
    StartRecordingSaveWatch()
}
else if action = "annotate"
    OpenLastCapture()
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
else if action = "highlight" || action = "highlight-yellow"
    SelectTool("{Shift down}y{Shift up}")
else if action = "highlight-red"
    SelectTool("{Shift down}r{Shift up}")
else if action = "highlight-green"
    SelectTool("{Shift down}g{Shift up}")
else if action = "highlight-blue"
    SelectTool("{Shift down}b{Shift up}")
else if action = "highlight-orange"
    SelectTool("{Shift down}o{Shift up}")
else if action = "highlight-pink"
    SelectTool("{Shift down}p{Shift up}")
else if action = "blur"
    SelectTool("x")
else if action = "record"
    ToggleRecord()
else if action = "watchsave"
    WatchRecordingSave()
else if action = "save"
    SaveAnnotation()
else if action = "openlast"
    OpenLastCapture()
else if action = "minimize"
    CloseCaptureView()

ExitApp

EnsureZoomIt() {
    if ZoomItWindow()
        return true
    exe := FindZoomIt()
    if exe = ""
        return false
    Run '"' exe '"'
    return WaitForZoomIt(8000)
}

ZoomItRunning() {
    return ZoomItWindow() != 0
}

ZoomItWindow() {
    previous := DetectHiddenWindows(true)
    hwnd := WinExist("ahk_class ZoomitClass")
    DetectHiddenWindows previous
    return hwnd
}

WaitForZoomIt(timeoutMs) {
    deadline := A_TickCount + timeoutMs
    while A_TickCount < deadline {
        if ZoomItWindow()
            return true
        Sleep 100
    }
    return ZoomItWindow() != 0
}

SendZoomItHotkey(hotkeyId) {
    ; ZoomIt's command window is hidden. A plain ahk_id title is ignored while
    ; hidden windows are off, which raises "Target window not found".
    previous := DetectHiddenWindows(true)
    hwnd := WinExist("ahk_class ZoomitClass")
    posted := false
    if hwnd {
        try {
            PostMessage 0x0312, hotkeyId, 1, , hwnd
            posted := true
        }
    }
    DetectHiddenWindows previous
    return posted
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

ZoomItVisible() {
    previous := DetectHiddenWindows(false)
    hwnd := WinExist("ahk_class ZoomitClass")
    DetectHiddenWindows previous
    return hwnd
}

StartAnnotate() {
    if !EnsureZoomIt()
        return
    Sleep 200
    ; Leave a leftover zoom, then enter draw without zoom. Ctrl+2 is ignored
    ; while ZoomIt is already zoomed, which left the last capture magnified.
    SendEvent "{Ctrl up}{Shift up}{Alt up}"
    if ZoomItVisible() {
        SendEvent "{Esc}"
        Sleep 250
    }
    SendEvent "{Ctrl down}2{Ctrl up}"
}

ToggleRecord() {
    if !EnsureZoomIt()
        return
    KeyWait "LButton"
    Sleep 300
    ; A posted record message was accepted and then ignored. Ctrl+5 is the
    ; shortcut that already starts and stops recording on this tablet.
    SendEvent "{Ctrl up}{Shift up}{Alt up}"
    SendEvent "{Ctrl down}5{Ctrl up}"
    StartRecordingSaveWatch()
}

SelectTool(keys) {
    if !EnsureZoomIt()
        return
    ; The Grid dwell that chose the tool is still releasing. Wait, then make
    ; sure draw mode is up before changing the pen.
    KeyWait "LButton"
    Sleep 200
    if !ZoomItVisible()
        StartAnnotate()
    deadline := A_TickCount + 2000
    while A_TickCount < deadline && !ZoomItVisible()
        Sleep 50
    Sleep 200
    SendEvent "{Shift up}{Ctrl up}{Alt up}"
    SendEvent keys
    Sleep 150
    SendEvent keys
}

StartRecordingSaveWatch() {
    previous := DetectHiddenWindows(true)
    watching := WinExist("ZoomItRecordWatch")
    DetectHiddenWindows previous
    if watching
        return
    Run '"' A_AhkPath '" "' A_ScriptFullPath '" watchsave'
}

WatchRecordingSave() {
    watcher := Gui(, "ZoomItRecordWatch")
    watcher.Show("Hide")
    ; Stay up for a long recording. The save dialog appears after stop.
    if !WinWait("ZoomIt: Save Video As", , 28800) {
        watcher.Destroy()
        return
    }
    CompleteRecordingSave()
    watcher.Destroy()
}

CompleteRecordingSave() {
    title := "ZoomIt: Save Video As"
    if !WinExist(title)
        return
    try WinActivate title
    WinWaitActive title, , 3

    folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots\" FormatTime(, "yyyy-MM")
    DirCreate folder
    ext := ".mp4"
    try current := ControlGetText("Edit1", title)
    catch
        current := ""
    if InStr(current, ".gif")
        ext := ".gif"
    full := folder "\Recording " FormatTime(, "yyyy-MM-dd HHmmss") ext

    saved := false
    for ctrl in ["Edit1", "ComboBox1", "ComboBox2"] {
        try {
            ControlSetText full, ctrl, title
            saved := true
            break
        }
    }
    if !saved {
        Send "^a"
        SendText full
    }
    Sleep 200
    if !ClickSaveButton(title)
        Send "{Enter}"
}

ClickSaveButton(title) {
    for ctrl in ["Button2", "Button1", "Button3"] {
        try text := ControlGetText(ctrl, title)
        catch
            continue
        if InStr(text, "Save") {
            try ControlClick ctrl, title
            return true
        }
    }
    return false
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
    ShowCapture(SaveRect(x, y, w, h, "Snip"))
}

CaptureLast() {
    state := A_Temp "\ZoomItGrid-last.txt"
    if !FileExist(state)
        ExitApp
    parts := StrSplit(Trim(FileRead(state)), ",")
    if parts.Length < 4
        ExitApp
    ShowCapture(SaveRect(Integer(parts[1]), Integer(parts[2]), Integer(parts[3]), Integer(parts[4]), "Snip"))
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
    ShowCapture(SaveRect(x, y, w, h, "Window"))
}

CaptureScreen() {
    ShowCapture(SaveRect(0, 0, A_ScreenWidth, A_ScreenHeight, "Screen"))
}

SaveAnnotation() {
    Sleep 300
    GridEditArea(&x, &y, &w, &h)
    SaveRect(x, y, w, h, "Annotate")
    CloseCaptureView()
}

OpenLastCapture() {
    latest := LatestScreenshot()
    if latest = "" {
        StartAnnotate()
        return
    }
    ShowCapture(latest)
}

CloseCaptureView() {
    Send "{Esc}"
    if WinExist("ZoomItCapture")
        WinClose "ZoomItCapture"
}

ShowCapture(path) {
    if path = "" || !FileExist(path)
        return
    if WinExist("ZoomItCapture")
        WinClose "ZoomItCapture"
    ; Pixel coordinates, so a snip is not stretched to the screen and then
    ; captured by ZoomIt as a tight zoom.
    viewer := Gui("-DPIScale", "ZoomItCapture")
    viewer.BackColor := "000000"
    viewer.OnEvent("Close", (*) => ExitApp())
    GetImageSize(path, &imgW, &imgH)
    if (imgW < 1 || imgH < 1) {
        imgW := A_ScreenWidth
        imgH := A_ScreenHeight
    }
    ; Keep the capture in the area above the open Grid so the annotate
    ; buttons stay visible and usable.
    GridEditArea(&editX, &editY, &editW, &editH)
    scale := Min(editW / imgW, editH / imgH, 1)
    drawW := Max(1, Round(imgW * scale))
    drawH := Max(1, Round(imgH * scale))
    drawX := (editW - drawW) // 2
    drawY := (editH - drawH) // 2
    viewer.Add("Picture", "x" drawX " y" drawY " w" drawW " h" drawH, path)
    viewer.Show("x" editX " y" editY " w" editW " h" editH " NoActivate")
    Sleep 400
    StartAnnotate()
    WinWaitClose "ZoomItCapture"
}

GridEditArea(&editX, &editY, &editW, &editH) {
    editX := 0
    editY := 0
    editW := A_ScreenWidth
    editH := A_ScreenHeight
    bestArea := 0
    gridX := 0
    gridY := 0
    gridW := 0
    gridH := 0
    for hwnd in WinGetList("ahk_exe Grid 3.exe") {
        try WinGetPos &x, &y, &w, &h, "ahk_id " hwnd
        catch
            continue
        if (w < 200 || h < 40)
            continue
        area := w * h
        if (area > bestArea) {
            bestArea := area
            gridX := x
            gridY := y
            gridW := w
            gridH := h
        }
    }
    if bestArea = 0
        return
    ; Bottom-docked Grid: use the screen above it.
    if (gridY > 40 && gridY + gridH >= A_ScreenHeight - 8) {
        editH := gridY
        return
    }
    ; Top-docked Grid: use the screen below it.
    if (gridY <= 8 && gridH < A_ScreenHeight - 40) {
        editY := gridY + gridH
        editH := A_ScreenHeight - editY
    }
}

GetImageSize(path, &imgW, &imgH) {
    imgW := 0
    imgH := 0
    token := 0
    startup := Buffer(A_PtrSize = 8 ? 24 : 16, 0)
    NumPut("UInt", 1, startup, 0)
    if DllCall("gdiplus\GdiplusStartup", "Ptr*", &token, "Ptr", startup, "Ptr", 0) != 0
        return
    pBitmap := 0
    if DllCall("gdiplus\GdipCreateBitmapFromFile", "Str", path, "Ptr*", &pBitmap) = 0 {
        DllCall("gdiplus\GdipGetImageWidth", "Ptr", pBitmap, "UInt*", &imgW)
        DllCall("gdiplus\GdipGetImageHeight", "Ptr", pBitmap, "UInt*", &imgH)
        DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
    }
    try DllCall("gdiplus\GdiplusShutdown", "Ptr", token)
}

LatestScreenshot() {
    folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots"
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
    folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots\" FormatTime(, "yyyy-MM")
    DirCreate folder
    path := folder "\" prefix " " FormatTime(, "yyyy-MM-dd HHmmss") ".png"
    SaveScreenRect(x, y, w, h, path)
    state := A_Temp "\ZoomItGrid-last.txt"
    try FileDelete state
    FileAppend x "," y "," w "," h, state
    return path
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
