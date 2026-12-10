#Requires AutoHotkey v2.0
#SingleInstance Off

; The ShareX X button hides the main window to the tray. This sends that same close.
; The image editor stays open, and Exit ShareX is still the command that quits.
for hwnd in WinGetList("ahk_exe ShareX.exe") {
    try title := WinGetTitle(hwnd)
    catch
        continue
    if !InStr(title, "Portable")
        continue
    PostMessage 0x0010, 0, 0, , "ahk_id " hwnd
}
ExitApp
