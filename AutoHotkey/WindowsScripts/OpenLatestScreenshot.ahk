#Requires AutoHotkey v2.0
#SingleInstance Off

folder := "C:\Users\pyjoh\OneDrive\Pictures\Screenshots"
if !DirExist(folder)
    ExitApp

latest := ""
latestTime := 0
loop files folder "\*.*", "R" {
    if A_LoopFileExt ~= "i)^(png|jpe?g|gif|bmp|webp)$" && (Number(A_LoopFileTimeModified) > latestTime) {
        latestTime := Number(A_LoopFileTimeModified)
        latest := A_LoopFileFullPath
    }
}
if latest = ""
    ExitApp

; A snip has already opened this file. Launching the editor again stacks a second copy.
SplitPath latest, &name
if ActivateOpenEditor(name)
    ExitApp

Run '"c:\ShareX-22.5.0-portable-x64\ShareX.exe" -ImageEditor "' latest '"'

ActivateOpenEditor(name) {
    for hwnd in WinGetList() {
        try exe := WinGetProcessName(hwnd)
        catch
            continue
        if exe != "ShareX.exe"
            continue
        title := WinGetTitle(hwnd)
        if !InStr(title, "Image Editor") || !InStr(title, name)
            continue
        WinActivate "ahk_id " hwnd
        return true
    }
    return false
}
