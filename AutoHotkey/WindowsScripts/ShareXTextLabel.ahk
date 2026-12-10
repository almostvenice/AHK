#Requires AutoHotkey v2.0
#NoTrayIcon
#SingleInstance Off
SetTitleMatchMode 3

; Builds a ShareX text label before the editor text box exists.
; Grid cells call: add a | space | back | clear | shift | stop | place
; The words stay in a temp file. place clicks once where the pointer rests, then types
; them into the ShareX text box. An empty box is deleted when Grid takes focus, so the
; letters cannot be typed one cell at a time after the box is open.

labelPath := A_Temp "\ShareXTextLabel.txt"
shiftPath := A_Temp "\ShareXTextLabel.shift"
stopPath := A_Temp "\ShareXTextLabel.stop"
placePath := A_Temp "\ShareXTextLabel.place"

cmd := A_Args.Length ? A_Args[1] : ""
if cmd = "serve"
    Serve()
else if cmd = "add"
    AddChar(A_Args.Length > 1 ? A_Args[2] : "")
else if cmd = "space"
    AddChar(" ")
else if cmd = "back"
    Backspace()
else if cmd = "clear"
    ClearLabel()
else if cmd = "shift"
    ToggleShift()
else if cmd = "stop"
    StopDisplay()
else if cmd = "place"
    Place()
ExitApp

ReadLabel() {
    global labelPath
    if !FileExist(labelPath)
        return ""
    return FileRead(labelPath, "UTF-8")
}

WriteLabel(text) {
    global labelPath
    f := FileOpen(labelPath, "w", "UTF-8-RAW")
    if !IsObject(f)
        return
    f.Write(text)
    f.Close()
}

EnsureServer() {
    if WinExist("ShareXTextLabel")
        return
    Run '"' A_AhkPath '" "' A_ScriptFullPath '" serve'
}

AddChar(ch) {
    if ch = ""
        return
    if FileExist(shiftPath) {
        ch := StrUpper(ch)
        try FileDelete shiftPath
    }
    WriteLabel(ReadLabel() . ch)
    EnsureServer()
}

Backspace() {
    text := ReadLabel()
    if text != ""
        WriteLabel(SubStr(text, 1, -1))
    EnsureServer()
}

ClearLabel() {
    global shiftPath, stopPath, placePath
    if FileExist(stopPath)
        try FileDelete stopPath
    if FileExist(shiftPath)
        try FileDelete shiftPath
    if FileExist(placePath)
        try FileDelete placePath
    WriteLabel("")
    EnsureServer()
}

ToggleShift() {
    global shiftPath
    if FileExist(shiftPath) {
        try FileDelete shiftPath
    } else {
        FileAppend("1", shiftPath)
    }
    EnsureServer()
}

StopDisplay() {
    global stopPath
    if WinExist("ShareXTextLabel")
        FileAppend "1", stopPath
}

Place() {
    global placePath
    label := ReadLabel()
    ; Leave the text page, so the line must not stay on screen.
    StopDisplay()
    if FileExist(placePath)
        try FileDelete placePath
    if label = ""
        return
    Sleep 300
    if !ActivateFrontCapture()
        return
    Sleep 200
    ; Text tool on the capture already in front, not a second editor behind it.
    Send "t"
    ; One click when the pointer rests. Grid's dwell-click stays on, so Place must not use it.
    if !WaitUntilStill()
        return
    Click
    Sleep 500
    SendText label
    WriteLabel("")
}

WaitUntilStill() {
    CoordMode "Mouse", "Screen"
    start := A_TickCount
    MouseGetPos &x, &y
    stillSince := A_TickCount
    while (A_TickCount - start < 30000) {
        Sleep 40
        MouseGetPos &nx, &ny
        if (Abs(nx - x) > 20 || Abs(ny - y) > 20) {
            x := nx
            y := ny
            stillSince := A_TickCount
            continue
        }
        if (A_TickCount - stillSince >= 700)
            return true
    }
    return false
}

ActivateFrontCapture() {
    for hwnd in WinGetList() {
        try exe := WinGetProcessName(hwnd)
        catch
            continue
        if exe != "ShareX.exe"
            continue
        title := WinGetTitle(hwnd)
        if title = "" || title = "ShareX" || InStr(title, "settings")
            continue
        WinActivate "ahk_id " hwnd
        return true
    }
    return false
}

Serve() {
    global labelPath, shiftPath, stopPath, placePath
    mutex := DllCall("CreateMutex", "Ptr", 0, "Int", 1, "Str", "Local\ShareXTextLabel", "Ptr")
    if A_LastError = 183
        ExitApp
    if FileExist(stopPath)
        try FileDelete stopPath

    g := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x8000000", "ShareXTextLabel")
    g.BackColor := "111111"
    g.MarginX := 18
    g.MarginY := 6
    g.SetFont("s28 cWhite", "Segoe UI")
    shown := g.Add("Text", "w1040 h46 Center", " ")
    g.Show("x440 y12 NoActivate")
    hwnd := g.Hwnd
    last := ""
    while !FileExist(stopPath) {
        text := ReadLabel()
        prefix := FileExist(shiftPath) ? "SHIFT  " : ""
        if FileExist(placePath)
            prefix .= "look at the picture   "
        line := prefix . text
        if line = ""
            line := " "
        if line != last {
            shown.Text := line
            last := line
        }
        DllCall("SetWindowPos", "Ptr", hwnd, "Ptr", -1, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x0013)
        Sleep 80
    }
    try FileDelete stopPath
    g.Destroy()
    DllCall("CloseHandle", "Ptr", mutex)
}
