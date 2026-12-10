#Requires AutoHotkey v2.0
#SingleInstance Off

; Hides the ShareX main window. The image editor and the tray app stay open.
for hwnd in WinGetList("ahk_exe ShareX.exe") {
    try title := WinGetTitle(hwnd)
    catch
        continue
    if title = "" || !InStr(title, "ShareX")
        continue
    if InStr(title, "Image Editor") || InStr(title, "Hotkey") || InStr(title, "settings")
        continue
    WinMinimize "ahk_id " hwnd
}
ExitApp
