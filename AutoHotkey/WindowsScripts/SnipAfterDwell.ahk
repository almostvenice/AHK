#Requires AutoHotkey v2.0
#SingleInstance Off

; ShareX freezes the screen while the dwell circle is still showing, so the
; circle is baked into the snip. This waits until both dwells finish and the
; circle has gone, then copies that rectangle.

CoordMode "Mouse", "Screen"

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

folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots\" FormatTime(, "yyyy-MM")
DirCreate folder
path := folder "\Snip " FormatTime(, "yyyy-MM-dd HHmmss") ".png"
SaveScreenRect(x, y, w, h, path)

Run '"C:\ShareX-22.5.0-portable-x64\ShareX.exe" -ImageEditor "' path '"'
ExitApp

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
