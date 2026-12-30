#Requires AutoHotkey v2.0
#SingleInstance Off

; Grid leaves the pointer on the Capture Window cell, and ShareX -ActiveWindow
; would capture Grid itself. Wait until gaze moves onto another window, save
; that window, and open it in the ShareX editor.

CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"

KeyWait "LButton"
hwnd := WaitForGazeWindow(30000)
if !hwnd
    ExitApp
root := DllCall("GetAncestor", "Ptr", hwnd, "UInt", 2, "Ptr")
if root
    hwnd := root
try WinGetPos &x, &y, &w, &h, "ahk_id " hwnd
catch
    ExitApp
if (w < 8 || h < 8)
    ExitApp

folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots"
DirCreate folder
path := folder "\Window " FormatTime(, "yyyy-MM-dd HHmmss") ".png"
SaveScreenRect(x, y, w, h, path)
if FileExist(path)
    Run '"C:\ShareX-22.5.0-portable-x64\ShareX.exe" -ImageEditor "' path '"'
ExitApp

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
    if title = "Program Manager"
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
