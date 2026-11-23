#Requires AutoHotkey v2.0
#SingleInstance Force

; Grid 3: each run flips light.front_foyer_chandelier (Family Room Chandelier).

DllCall("AllocConsole")
WinHide "ahk_class ConsoleWindowClass"

RunWait "PowerShell.exe -NoProfile -ExecutionPolicy Bypass -Command `"$token='eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiIxZTc4MDNkMzdhM2E0MjA0OTZmNzI3NzhkYjhhMDUyMSIsImlhdCI6MTc1MTc1Mzk3NiwiZXhwIjoyMDY3MTEzOTc2fQ.4QgMaT2KzeOUwK0TFS8e7CEr72Sv6BWQ-c5gAF4ECTk'; $headers=@{Authorization=('Bearer '+$token); 'Content-Type'='application/json'}; Invoke-RestMethod -Uri 'http://192.168.4.219:8123/api/services/light/toggle' -Method Post -Headers $headers -Body (@{entity_id='light.front_foyer_chandelier'} | ConvertTo-Json)`""

ExitApp
