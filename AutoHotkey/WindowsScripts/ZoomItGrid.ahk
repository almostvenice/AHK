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
    SelectTool("y", true)
else if action = "highlight-red"
    SelectTool("r", true)
else if action = "highlight-green"
    SelectTool("g", true)
else if action = "highlight-blue"
    SelectTool("b", true)
else if action = "highlight-orange"
    SelectTool("o", true)
else if action = "highlight-pink"
    SelectTool("p", true)
else if action = "blur"
    SelectTool("x")
else if action = "size-small"
    SetPenSize("small")
else if action = "size-medium"
    SetPenSize("medium")
else if action = "size-large"
    SetPenSize("large")
else if action = "record"
    ToggleRecord()
else if action = "watchsave"
    WatchRecordingSave()
else if action = "save"
    SaveAnnotation()
else if action = "openlast"
    OpenLastCapture()
else if action = "minimize" || action = "close"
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

SendZoomItCommand(hotkeyId) {
    ; Same message ZoomIt's tray menu posts for Record. SendMessage waits until
    ; ZoomIt has handled it. The command window is hidden, so target the HWND.
    previous := DetectHiddenWindows(true)
    hwnd := WinExist("ahk_class ZoomitClass")
    sent := false
    if hwnd {
        try {
            SendMessage 0x0312, hotkeyId, 1, , hwnd, , , , 8000
            sent := true
        } catch TimeoutError {
            ; The command reached ZoomIt. A second toggle would stop a recording
            ; that already started.
            sent := true
        }
    }
    DetectHiddenWindows previous
    return sent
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
    ; Leave a leftover zoom, then enter draw without zoom. The draw shortcut is
    ; ignored while ZoomIt is already zoomed, which left the last capture magnified.
    SendEvent "{Ctrl up}{Shift up}{Alt up}"
    if ZoomItVisible() {
        SendEvent "{Esc}"
        Sleep 250
    }
    ; Send the draw toggle saved in ZoomIt options. This tablet uses Alt+3
    ; because Ctrl+2 is already registered by another program.
    SendConfiguredZoomItHotkey("DrawToggleKey", 0x0433)
    deadline := A_TickCount + 2000
    while A_TickCount < deadline && !ZoomItVisible()
        Sleep 50
    ; Draw without zoom still enters ZoomIt's zoom window first. If that zoom
    ; has not settled, the capture stays magnified and the pointer is clipped
    ; to the zoom box until a click lands.
    Sleep 450
    if CursorClippedToBox() {
        SendEvent "{Esc}"
        Sleep 300
        SendConfiguredZoomItHotkey("DrawToggleKey", 0x0433)
        deadline := A_TickCount + 2000
        while A_TickCount < deadline && !ZoomItVisible()
            Sleep 50
        Sleep 450
    }
    if CursorClippedToBox()
        ReleaseCursorClip()
    ; ZoomIt keeps the last pen, including a highlighter. Annotate starts on
    ; the ordinary pen so a later drag is a mark, not a leftover highlight.
    UseDrawingPen()
    ; Pen-width keys are arrows. If Ctrl is not seen, those arrows zoom and
    ; ZoomIt clips the pointer to the crop, which can sit off the Grid.
    if RecoverIfClipped()
        UseDrawingPen()
}

CursorClippedToBox() {
    rc := Buffer(16, 0)
    if !DllCall("GetClipCursor", "Ptr", rc)
        return false
    left := NumGet(rc, 0, "Int")
    top := NumGet(rc, 4, "Int")
    right := NumGet(rc, 8, "Int")
    bottom := NumGet(rc, 12, "Int")
    return (right - left) < A_ScreenWidth - 16 || (bottom - top) < A_ScreenHeight - 16
}

ReleaseCursorClip() {
    DllCall("ClipCursor", "Ptr", 0)
}

RecoverIfClipped() {
    ; ZoomIt clips the pointer while drawing in a zoomed crop. Releasing the
    ; clip is not enough: the next ZoomIt frame clips it again. Leave zoom and
    ; re-enter draw without zoom so the Grid can be reached.
    if !CursorClippedToBox()
        return false
    SendEvent "{Ctrl up}{Shift up}{Alt up}"
    SendEvent "{Esc}"
    Sleep 300
    ReleaseCursorClip()
    if !EnsureZoomIt()
        return true
    SendConfiguredZoomItHotkey("DrawToggleKey", 0x0433)
    deadline := A_TickCount + 2000
    while A_TickCount < deadline && !ZoomItVisible()
        Sleep 50
    Sleep 450
    if CursorClippedToBox() {
        SendEvent "{Esc}"
        Sleep 300
        SendConfiguredZoomItHotkey("DrawToggleKey", 0x0433)
        deadline := A_TickCount + 2000
        while A_TickCount < deadline && !ZoomItVisible()
            Sleep 50
        Sleep 450
    }
    if CursorClippedToBox()
        ReleaseCursorClip()
    return true
}

ToggleRecord() {
    if !EnsureZoomIt() {
        RecordTip("ZoomIt is not running")
        return
    }
    KeyWait "LButton"
    Sleep 200
    if RecordCommandTooSoon()
        return
    RememberRecordCommand()
    ; A leftover save dialog blocks the next record toggle. Finish that save
    ; instead of sending another start command that ZoomIt will ignore.
    saveHwnd := FindRecordingSaveDialog()
    if saveHwnd {
        CompleteRecordingSave(saveHwnd)
        return
    }
    recording := RecordingBorderVisible()
    if !recording {
        ; Annotate leaves ZoomIt in draw mode. Record is unreliable until that
        ; overlay is closed and the pointer clip is released.
        LeaveDrawMode()
    }
    ; Start the save watcher before the toggle, so the dialog that appears
    ; after stop is already being watched.
    StartRecordingSaveWatch()
    ; Send the record toggle saved in ZoomIt options. This tablet uses Alt+5
    ; because Ctrl+5 is already registered by another program.
    SendConfiguredZoomItHotkey("RecordToggleKey", 0x0435)
    if recording
        return
    if WaitForRecordingBorder(1500)
        return
    ; The hotkey can miss if ZoomIt did not see Alt+5. Post the same Record
    ; command ZoomIt's tray menu uses.
    SendZoomItCommand(5)
    if WaitForRecordingBorder(1500)
        return
    RecordTip("Recording did not start")
}

LeaveDrawMode() {
    SendEvent "{Ctrl up}{Shift up}{Alt up}"
    ReleaseCursorClip()
    if ZoomItVisible() {
        SendEvent "{Esc}"
        Sleep 300
    }
    ReleaseCursorClip()
    if WinExist("ZoomItCapture")
        WinClose "ZoomItCapture"
}

RecordingBorderVisible() {
    previous := DetectHiddenWindows(false)
    hwnd := WinExist("ahk_class ZoomitSelectRectangle")
    DetectHiddenWindows previous
    return hwnd != 0
}

WaitForRecordingBorder(timeoutMs) {
    deadline := A_TickCount + timeoutMs
    while A_TickCount < deadline {
        if RecordingBorderVisible()
            return true
        Sleep 50
    }
    return RecordingBorderVisible()
}

RecordCommandTooSoon() {
    stamp := A_Temp "\ZoomItGrid-record.txt"
    if !FileExist(stamp)
        return false
    try last := Integer(Trim(FileRead(stamp)))
    catch
        return false
    return last > 0 && (A_TickCount - last) < 1500
}

RememberRecordCommand() {
    stamp := A_Temp "\ZoomItGrid-record.txt"
    try FileDelete stamp
    FileAppend A_TickCount, stamp
}

SendConfiguredZoomItHotkey(valueName, fallback) {
    ; Use the shortcut saved in ZoomIt options. The fallback matches the
    ; shortcut this tablet could register when the default was already taken.
    value := fallback
    try value := RegRead("HKCU\Software\Sysinternals\ZoomIt", valueName)
    mods := value >> 8
    vk := value & 0xFF
    if vk = 0
        return
    SendEvent "{Ctrl up}{Shift up}{Alt up}"
    Sleep 40
    if mods & 0x02
        SendEvent "{Ctrl down}"
    if mods & 0x01
        SendEvent "{Shift down}"
    if mods & 0x04
        SendEvent "{Alt down}"
    Sleep 40
    SendEvent "{vk" Format("{:02X}", vk) "}"
    Sleep 40
    if mods & 0x04
        SendEvent "{Alt up}"
    if mods & 0x01
        SendEvent "{Shift up}"
    if mods & 0x02
        SendEvent "{Ctrl up}"
}

RecordTip(text) {
    ToolTip text
    Sleep 2500
    ToolTip
}

SelectTool(key, shift := false) {
    if !EnsureZoomIt()
        return
    ; The Grid dwell that chose the tool is still releasing. Select the tool
    ; before the two placement dwells start.
    KeyWait "LButton"
    if !ZoomItVisible()
        StartAnnotate()
    deadline := A_TickCount + 2000
    while A_TickCount < deadline && !ZoomItVisible()
        Sleep 50
    hwnd := ZoomItVisible()
    if !hwnd
        return
    ; ZoomIt chooses the highlighter from GetKeyState(VK_SHIFT) when the color
    ; key arrives. ControlSend can deliver that color key after Shift is already
    ; up in the other process, which leaves an ordinary pencil.
    try WinActivate "ahk_id " hwnd
    if !WinWaitActive("ahk_id " hwnd, , 1) {
        try WinActivate "ahk_id " hwnd
        WinWaitActive "ahk_id " hwnd, , 1
    }
    Sleep 80
    SendEvent "{Shift up}{Ctrl up}{Alt up}"
    Sleep 40
    if shift {
        SendEvent "{Shift down}"
        Sleep 40
    }
    SendEvent key
    Sleep 40
    if shift
        SendEvent "{Shift up}"
    ; The default pen is a few pixels wide. On this screen that highlighter is
    ; a small box, and covering a line takes several passes. Widen it so one
    ; drag marks the area, the way Snipping Tool's highlighter does.
    SetPenWidth(SelectedPenWidth(shift))
    if RecoverIfClipped() {
        hwnd := ZoomItVisible()
        if !hwnd
            return
        try WinActivate "ahk_id " hwnd
        WinWaitActive "ahk_id " hwnd, , 1
        SendEvent "{Shift up}{Ctrl up}{Alt up}"
        Sleep 40
        if shift {
            SendEvent "{Shift down}"
            Sleep 40
        }
        SendEvent key
        Sleep 40
        if shift
            SendEvent "{Shift up}"
        SetPenWidth(SelectedPenWidth(shift))
    }
}

UseDrawingPen() {
    hwnd := ZoomItVisible()
    if !hwnd
        return
    try WinActivate "ahk_id " hwnd
    WinWaitActive "ahk_id " hwnd, , 1
    SendEvent "{Shift up}{Ctrl up}{Alt up}"
    Sleep 40
    SendEvent "r"
    Sleep 40
    ; Highlight leaves a wide marker. Box, arrow, and a new annotate start
    ; restore the size chosen on the annotate grid.
    SetPenWidth(SelectedPenWidth(false))
}

SetPenSize(name) {
    if !EnsureZoomIt()
        return
    KeyWait "LButton"
    if !ZoomItVisible()
        StartAnnotate()
    deadline := A_TickCount + 2000
    while A_TickCount < deadline && !ZoomItVisible()
        Sleep 50
    if !ZoomItVisible()
        return
    state := A_Temp "\ZoomItGrid-size.txt"
    try FileDelete state
    FileAppend name, state
    hwnd := ZoomItVisible()
    try WinActivate "ahk_id " hwnd
    WinWaitActive "ahk_id " hwnd, , 1
    SetPenWidth(SelectedPenWidth(false))
    RecoverIfClipped()
}

SelectedPenWidth(forHighlight) {
    size := ""
    state := A_Temp "\ZoomItGrid-size.txt"
    if FileExist(state) {
        try size := Trim(FileRead(state))
        catch
            size := ""
    }
    if size = "small"
        return 3
    if size = "medium"
        return 16
    if size = "large"
        return 38
    ; Until a size is chosen, highlight stays wide and drawing stays thin.
    return forHighlight ? 38 : 3
}

SetPenWidth(upCount) {
    ; ZoomIt changes pen width only while Ctrl is down. Each arrow step is one
    ; pixel, from 2 up to 40. Drop to the minimum first so the size is known.
    ; Bare arrows zoom, and Up zooms in, so do not send them unless Ctrl is
    ; actually down.
    SendEvent "{LCtrl down}"
    Sleep 40
    if !GetKeyState("LCtrl", "P") && !GetKeyState("Ctrl", "P") {
        SendEvent "{LCtrl up}"
        return
    }
    loop 40 {
        SendEvent "{Down}"
        Sleep 15
    }
    loop upCount {
        SendEvent "{Up}"
        Sleep 15
    }
    SendEvent "{LCtrl up}"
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
    hwnd := WaitForRecordingSaveDialog(28800)
    if !hwnd {
        watcher.Destroy()
        return
    }
    CompleteRecordingSave(hwnd)
    watcher.Destroy()
}

WaitForRecordingSaveDialog(timeoutSeconds) {
    deadline := A_TickCount + timeoutSeconds * 1000
    while A_TickCount < deadline {
        hwnd := FindRecordingSaveDialog()
        if hwnd
            return hwnd
        Sleep 200
    }
    return 0
}

FindRecordingSaveDialog() {
    for hwnd in WinGetList() {
        try title := WinGetTitle("ahk_id " hwnd)
        catch
            continue
        if InStr(title, "Save Video As") || InStr(title, "Save recording")
            return hwnd
        ; ZoomIt 6.01 uses the classic Save As dialog. Match that window only
        ; when ZoomIt owns it and the suggested name is the recording file.
        if (title = "Save As" || InStr(title, "Save As")) && IsZoomItRecordingSaveAs(hwnd)
            return hwnd
    }
    return 0
}

IsZoomItRecordingSaveAs(hwnd) {
    try proc := WinGetProcessName("ahk_id " hwnd)
    catch
        return false
    if !InStr(proc, "ZoomIt")
        return false
    title := "ahk_id " hwnd
    try controls := WinGetControls(title)
    catch
        return false
    for ctrl in controls {
        try text := ControlGetText(ctrl, title)
        catch
            continue
        if InStr(text, "Recording") && (InStr(text, ".mp4") || InStr(text, ".gif"))
            return true
    }
    return false
}

CompleteRecordingSave(hwnd) {
    if !WinExist("ahk_id " hwnd)
        return
    try WinActivate "ahk_id " hwnd
    WinWaitActive "ahk_id " hwnd, , 3

    folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots"
    DirCreate folder
    ext := RecordingExtension(hwnd)
    name := "Recording " FormatTime(, "yyyy-MM-dd HHmmss") ext
    full := folder "\" name

    ; ZoomIt's save dialog opens in Videos. Point it at Screenshots, then set
    ; the full path so Save still lands there if the folder box does not move.
    PointSaveDialogAtFolder(hwnd, folder)
    if !SetSaveDialogFileName(hwnd, full) {
        Send "^a"
        SendText full
    }
    Sleep 300
    if !ClickSaveButton(hwnd)
        Send "{Enter}"
    ; The dialog can take a moment to write the file and close.
    WinWaitClose "ahk_id " hwnd, , 8
    if WinExist("ahk_id " hwnd) {
        try WinActivate "ahk_id " hwnd
        Send "{Enter}"
        WinWaitClose "ahk_id " hwnd, , 5
    }
}

RecordingExtension(hwnd) {
    title := "ahk_id " hwnd
    for ctrl in WinGetControls(title) {
        try text := ControlGetText(ctrl, title)
        catch
            continue
        if InStr(text, ".gif")
            return ".gif"
    }
    return ".mp4"
}

PointSaveDialogAtFolder(hwnd, folder) {
    try WinActivate "ahk_id " hwnd
    WinWaitActive "ahk_id " hwnd, , 2
    ; Ctrl+L focuses the address bar in the Windows save dialog.
    Send "^l"
    Sleep 200
    Send "^a"
    SendText folder
    Send "{Enter}"
    Sleep 500
}

SetSaveDialogFileName(hwnd, full) {
    title := "ahk_id " hwnd
    fallback := ""
    for ctrl in WinGetControls(title) {
        if !InStr(ctrl, "Edit")
            continue
        try current := ControlGetText(ctrl, title)
        catch
            current := ""
        ; The filename box already holds the suggested recording name.
        if InStr(current, "Recording") || InStr(current, ".mp4") || InStr(current, ".gif") {
            try {
                ControlSetText full, ctrl, title
                return true
            }
        }
        if fallback = "" && current = ""
            fallback := ctrl
    }
    if fallback = ""
        return false
    try {
        ControlSetText full, fallback, title
        return true
    }
    return false
}

ClickSaveButton(hwnd) {
    title := "ahk_id " hwnd
    for ctrl in WinGetControls(title) {
        if !InStr(ctrl, "Button")
            continue
        try text := ControlGetText(ctrl, title)
        catch
            continue
        if InStr(text, "Save") && !InStr(text, "Cancel") {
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
    if !ZoomItVisible()
        StartAnnotate()
    ; A rectangle drawn with the highlighter fills with that color. Switch
    ; back to the ordinary pen so the box is an outline, and restore the
    ; chosen pointer size so a previous highlight does not stay wide.
    UseDrawingPen()
    if RecoverIfClipped()
        UseDrawingPen()
    SendEvent "{Ctrl down}"
    if arrow
        SendEvent "{Shift down}"
    deadline := A_TickCount + 60000
    down := false
    while A_TickCount < deadline {
        if CursorClippedToBox()
            break
        if GetKeyState("LButton", "P") {
            down := true
            break
        }
        Sleep 30
    }
    if down {
        while A_TickCount < deadline && GetKeyState("LButton", "P") {
            if CursorClippedToBox()
                break
            Sleep 30
        }
    }
    SendEvent "{Ctrl up}"
    if arrow
        SendEvent "{Shift up}"
    ; If ZoomIt zoomed and clipped the pointer, leave that crop so the Grid
    ; Close and Back cells can be reached again.
    if RecoverIfClipped()
        UseDrawingPen()
}

CaptureSnip() {
    ; Dwell-to-drag is a real mouse drag. On Explorer it can grab a column
    ; divider and resize it. Freeze the area above Grid first, so both snip
    ; dwells land on that picture instead of the live window.
    KeyWait "LButton"
    Sleep 400
    GridEditArea(&fx, &fy, &fw, &fh)
    freeze := A_Temp "\ZoomItGrid-snip-freeze.png"
    try FileDelete freeze
    SaveScreenRect(fx, fy, fw, fh, freeze)
    if !FileExist(freeze)
        ExitApp
    overlay := ShowSnipFreeze(freeze, fx, fy, fw, fh)
    if !KeyWait("LButton", "D T60") {
        CloseSnipFreeze(overlay, freeze)
        ExitApp
    }
    MouseGetPos &x1, &y1
    if !KeyWait("LButton", "T60") {
        CloseSnipFreeze(overlay, freeze)
        ExitApp
    }
    MouseGetPos &x2, &y2
    CloseSnipFreeze(overlay, freeze)
    x := Min(x1, x2)
    y := Min(y1, y2)
    w := Abs(x2 - x1)
    h := Abs(y2 - y1)
    if (w < 8 || h < 8)
        ExitApp
    ShowCapture(SaveFrozenSnip(freeze, fx, fy, fw, fh, x, y, w, h))
}

ShowSnipFreeze(path, x, y, w, h) {
    overlay := Gui("-Caption +AlwaysOnTop -DPIScale +ToolWindow", "SnipFreeze")
    overlay.BackColor := "000000"
    overlay.Add("Picture", "x0 y0 w" w " h" h, path)
    overlay.Show("x" x " y" y " w" w " h" h " NoActivate")
    return overlay
}

CloseSnipFreeze(overlay, freeze) {
    try overlay.Destroy()
}

SaveFrozenSnip(freeze, fx, fy, fw, fh, x, y, w, h) {
    left := Max(x, fx)
    top := Max(y, fy)
    right := Min(x + w, fx + fw)
    bottom := Min(y + h, fy + fh)
    cropW := right - left
    cropH := bottom - top
    if (cropW < 8 || cropH < 8)
        ExitApp
    folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots"
    DirCreate folder
    path := folder "\Snip " FormatTime(, "yyyy-MM-dd HHmmss") ".png"
    if !CropPng(freeze, path, left - fx, top - fy, cropW, cropH)
        ExitApp
    state := A_Temp "\ZoomItGrid-last.txt"
    try FileDelete state
    FileAppend left "," top "," cropW "," cropH, state
    try FileDelete freeze
    return path
}

CropPng(src, dst, cx, cy, cw, ch) {
    token := 0
    startup := Buffer(A_PtrSize = 8 ? 24 : 16, 0)
    NumPut("UInt", 1, startup, 0)
    if DllCall("gdiplus\GdiplusStartup", "Ptr*", &token, "Ptr", startup, "Ptr", 0) != 0
        return false
    pBitmap := 0
    pCrop := 0
    saved := false
    if DllCall("gdiplus\GdipCreateBitmapFromFile", "Str", src, "Ptr*", &pBitmap) = 0 {
        if DllCall("gdiplus\GdipCloneBitmapAreaI", "Int", cx, "Int", cy, "Int", cw, "Int", ch, "Int", 0x26200A, "Ptr", pBitmap, "Ptr*", &pCrop) = 0 {
            DllCall("gdiplus\GdipSaveImageToFile", "Ptr", pCrop, "Str", dst, "Ptr", PngEncoder(), "Ptr", 0)
            saved := FileExist(dst)
        }
    }
    try {
        if pCrop
            DllCall("gdiplus\GdipDisposeImage", "Ptr", pCrop)
        if pBitmap
            DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
        DllCall("gdiplus\GdiplusShutdown", "Ptr", token)
    }
    return saved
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
    ; The dwell leaves the pointer on Grid. Grid also owns a full-screen gaze
    ; window, so the window under the pointer is often Grid itself. Wait until
    ; gaze moves off the docked bar, then capture the window under that point.
    KeyWait "LButton"
    hwnd := WaitForGazeWindow(30000)
    if !hwnd
        return
    root := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
    if root
        hwnd := root
    try WinGetPos &x, &y, &w, &h, "ahk_id " hwnd
    catch
        return
    if (w < 8 || h < 8)
        return
    ShowCapture(SaveRect(x, y, w, h, "Window"))
}

WaitForGazeWindow(timeoutMs) {
    GridDockRect(&dockX, &dockY, &dockW, &dockH)
    deadline := A_TickCount + timeoutMs
    while A_TickCount < deadline {
        MouseGetPos &mx, &my
        if !PointInRect(mx, my, dockX, dockY, dockW, dockH) {
            hwnd := WindowAtPoint(mx, my)
            if hwnd
                return hwnd
        }
        Sleep 100
    }
    return 0
}

GridDockRect(&dockX, &dockY, &dockW, &dockH) {
    dockX := 0
    dockY := 0
    dockW := A_ScreenWidth
    dockH := A_ScreenHeight
    screenW := A_ScreenWidth
    screenH := A_ScreenHeight
    bestArea := 0
    for hwnd in WinGetList("ahk_exe Grid 3.exe") {
        try WinGetPos &x, &y, &w, &h, "ahk_id " hwnd
        catch
            continue
        if (w < screenW * 0.5 || h < 40)
            continue
        if (w >= screenW - 16 && h >= screenH - 16)
            continue
        bottomDocked := (y > 40 && y + h >= screenH - 16)
        topDocked := (y <= 16 && h < screenH - 40)
        if !bottomDocked && !topDocked
            continue
        area := w * h
        if (area > bestArea) {
            bestArea := area
            dockX := x
            dockY := y
            dockW := w
            dockH := h
        }
    }
    ; If the docked bar was not found, do not treat the whole screen as Grid.
    if bestArea = 0 {
        dockW := 0
        dockH := 0
    }
}

PointInRect(px, py, x, y, w, h) {
    return px >= x && py >= y && px < x + w && py < y + h
}

WindowAtPoint(mx, my) {
    ; Prefer the window that would actually receive a click. A rectangle scan
    ; can land on the desktop or another full-screen window behind the target.
    hwnd := WindowRootFromPoint(mx, my)
    if IsCaptureTarget(hwnd)
        return hwnd
    for hwnd in WinGetList() {
        if !IsCaptureTarget(hwnd)
            continue
        try WinGetPos &x, &y, &w, &h, "ahk_id " hwnd
        catch
            continue
        if PointInRect(mx, my, x, y, w, h)
            return hwnd
    }
    return 0
}

WindowRootFromPoint(mx, my) {
    packed := ((my & 0xFFFFFFFF) << 32) | (mx & 0xFFFFFFFF)
    hwnd := DllCall("user32\WindowFromPoint", "Int64", packed, "Ptr")
    if !hwnd
        return 0
    root := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
    return root ? root : hwnd
}

IsCaptureTarget(hwnd) {
    if !hwnd
        return false
    if !DllCall("IsWindowVisible", "Ptr", hwnd)
        return false
    if WindowCloaked(hwnd)
        return false
    try exe := WinGetProcessName("ahk_id " hwnd)
    catch
        return false
    if exe = "Grid 3.exe" || exe = "AutoHotkey64.exe" || exe = "AutoHotkey.exe" || exe = "TextInputHost.exe"
        return false
    try title := WinGetTitle("ahk_id " hwnd)
    catch
        title := ""
    if title = "ZoomItCapture" || title = "ZoomItRecordWatch" || title = "Program Manager"
        return false
    try winClass := WinGetClass("ahk_id " hwnd)
    catch
        winClass := ""
    if winClass = "Progman" || winClass = "WorkerW" || winClass = "Shell_TrayWnd"
        return false
    try WinGetPos &x, &y, &w, &h, "ahk_id " hwnd
    catch
        return false
    return w >= 80 && h >= 80
}

WindowCloaked(hwnd) {
    cloaked := 0
    hr := DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", hwnd, "UInt", 14, "UInt*", &cloaked, "UInt", 4)
    return hr = 0 && cloaked
}

CaptureScreen() {
    ShowCapture(SaveRect(0, 0, A_ScreenWidth, A_ScreenHeight, "Screen"))
}

SaveAnnotation() {
    Sleep 300
    ; Save the picture that was opened for annotation, including the marks
    ; ZoomIt drew on it. The edit window frame is not part of that picture.
    if !AnnotationPictureRect(&x, &y, &w, &h)
        GridEditArea(&x, &y, &w, &h)
    SaveRect(x, y, w, h, "Annotate")
    CloseCaptureView()
}

AnnotationPictureRect(&x, &y, &w, &h) {
    state := A_Temp "\ZoomItGrid-view.txt"
    if !FileExist(state)
        return false
    parts := StrSplit(Trim(FileRead(state)), ",")
    if parts.Length < 4
        return false
    x := Integer(parts[1])
    y := Integer(parts[2])
    w := Integer(parts[3])
    h := Integer(parts[4])
    return w >= 8 && h >= 8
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
    ; Esc leaves ZoomIt. The black capture window is a separate AHK window and
    ; stays open unless it is closed here. Also free the pointer if ZoomIt
    ; clipped it to the zoom box.
    ReleaseCursorClip()
    SendEvent "{Esc}"
    Sleep 150
    ReleaseCursorClip()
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
    ; Borderless, so ZoomIt freezes the original capture rather than a
    ; window with a title bar.
    viewer := Gui("-Caption -DPIScale", "ZoomItCapture")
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
    WinGetPos &viewX, &viewY, , , "ahk_id " viewer.Hwnd
    viewState := A_Temp "\ZoomItGrid-view.txt"
    try FileDelete viewState
    FileAppend (viewX + drawX) "," (viewY + drawY) "," drawW "," drawH, viewState
    Sleep 400
    StartAnnotate()
    WinWaitClose "ZoomItCapture"
}

GridEditArea(&editX, &editY, &editW, &editH) {
    editX := 0
    editY := 0
    editW := A_ScreenWidth
    editH := A_ScreenHeight
    screenW := A_ScreenWidth
    screenH := A_ScreenHeight
    bestArea := 0
    dockY := 0
    dockH := 0
    dockEdge := ""
    for hwnd in WinGetList("ahk_exe Grid 3.exe") {
        try WinGetPos &x, &y, &w, &h, "ahk_id " hwnd
        catch
            continue
        if (w < screenW * 0.5 || h < 40)
            continue
        ; Grid also owns a full-screen gaze window. That window is larger than
        ; the docked bar, and using it leaves the edit window full screen.
        if (w >= screenW - 16 && h >= screenH - 16)
            continue
        bottomDocked := (y > 40 && y + h >= screenH - 16)
        topDocked := (y <= 16 && h < screenH - 40)
        if !bottomDocked && !topDocked
            continue
        area := w * h
        if (area > bestArea) {
            bestArea := area
            dockY := y
            dockH := h
            dockEdge := bottomDocked ? "bottom" : "top"
        }
    }
    if bestArea = 0
        return
    if dockEdge = "bottom" {
        editH := Max(1, dockY)
        return
    }
    editY := dockY + dockH
    editH := Max(1, screenH - editY)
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
    folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots"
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
    DllCall("BitBlt", "Ptr", mem, "Int", 0, "Int", 0, "Int", w, "Int", h, "Ptr", hdc, "Int", x, "Int", y, "UInt", 0x40CC0020)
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
