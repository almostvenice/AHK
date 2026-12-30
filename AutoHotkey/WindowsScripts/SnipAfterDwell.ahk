#Requires AutoHotkey v2.0
#SingleInstance Off

; ShareX freezes the screen while the dwell circle is still showing, so the
; circle is baked into the snip. This waits until the Snip dwell finishes,
; freezes the area above Grid, and lets the two corner dwells land on that
; picture. A live dwell-drag would otherwise reach Explorer and resize a column.

CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"

KeyWait "LButton"
Sleep 400

GridEditArea(&fx, &fy, &fw, &fh)
freeze := A_Temp "\ShareX-snip-freeze.png"
try FileDelete freeze
SaveScreenRect(fx, fy, fw, fh, freeze)
if !FileExist(freeze)
    ExitApp

overlay := Gui("-Caption +AlwaysOnTop -DPIScale +ToolWindow", "SnipFreeze")
overlay.BackColor := "000000"
overlay.Add("Picture", "x0 y0 w" fw " h" fh, freeze)
overlay.Show("x" fx " y" fy " w" fw " h" fh " NoActivate")

if !KeyWait("LButton", "D T60") {
    overlay.Destroy()
    ExitApp
}
MouseGetPos &x1, &y1
if !KeyWait("LButton", "T60") {
    overlay.Destroy()
    ExitApp
}
MouseGetPos &x2, &y2
overlay.Destroy()

x := Min(x1, x2)
y := Min(y1, y2)
w := Abs(x2 - x1)
h := Abs(y2 - y1)
left := Max(x, fx)
top := Max(y, fy)
right := Min(x + w, fx + fw)
bottom := Min(y + h, fy + fh)
cropW := right - left
cropH := bottom - top
if (cropW < 8 || cropH < 8) {
    try FileDelete freeze
    ExitApp
}

folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots"
DirCreate folder
path := folder "\Snip " FormatTime(, "yyyy-MM-dd HHmmss") ".png"
if !CropPng(freeze, path, left - fx, top - fy, cropW, cropH) {
    try FileDelete freeze
    ExitApp
}
try FileDelete freeze

Run '"C:\ShareX-22.5.0-portable-x64\ShareX.exe" -ImageEditor "' path '"'
ExitApp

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

PngEncoder() {
    static clsid := 0
    if IsObject(clsid)
        return clsid
    clsid := Buffer(16)
    DllCall("ole32\CLSIDFromString", "Str", "{557CF406-1A04-11D3-9A73-0000F81EF32E}", "Ptr", clsid)
    return clsid
}
