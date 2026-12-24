# ShareX + Grid 3: eye-gaze computer control handoff

**Snapshot: 2026-12-24 · Git revision `6566d17` plus the local working copy**  
**Target:** Smartbox Grid 3, Windows Surface tablet (2736 × 1824 landscape), AutoHotkey v2, ShareX 22.5.0 Portable x64.

The user needs to capture a window or part of the screen, record without aiming at a region picker, and mark up saved pictures using eye gaze. The primary outcome is a **local file**. Uploading, emailing, and editing every capture are not part of the default workflow.

This handoff describes the repository and the editor laptop. **The Surface is now the test machine.** Its installed Grid set, synced scripts and ShareX settings can all differ from these files. The user has rearranged cells and made changes directly on the tablet. Get a fresh export before making another build.

## Start here: the outstanding Place problem

**Last reported symptom:** after placing a text annotation, looking elsewhere still causes clicks. The last script change did not, by itself, resolve this on the Surface.

Two independent mechanisms currently request a click:

1. In both repository versions of `Computer Control_for user.gridset`, `ShareX Text` → **Place** runs `ShareXTextLabel.ahk place`, jumps to `ShareX Annotate`, then runs `ComputerControl.MouseClickOnDwell` with `action=On`, `button=Left`. This enables a persistent Grid mode, even if the label was empty or the script failed.
2. [ShareXTextLabel.ahk](AutoHotkey/WindowsScripts/ShareXTextLabel.ahk) at `6566d17` already issues a single `Click` when the mouse pointer settles. It does not turn off Grid's mode. Ending AutoHotkey or restarting Computer Control is not a reliable way to reset that mode.

**Next supervised test on the Surface** (not applied to any gridset by this document):

1. Export the actual working set first. Inspect the **Place** cell in that set, not just the file in the sync folder. Check that the tablet's script contains `WaitUntilStill()` and `SendText label`, not the earlier `KeyWait "LButton"` implementation.
2. In a test copy, keep **Start program** → `ShareXTextLabel.ahk`, arguments `place`, **Start new**. Remove **Mouse click on dwell → On**. Do not substitute Toggle, a second click, or a Grid keyboard `t`. Keep the jump back to Annotate for the first test so only one variable changes. Staying on Text is a separate UX choice.
3. Turn off any already-active Grid dwell-click and drag modes using their own controls. Open one disposable image in the editor. Use a harmless label such as `Test` and move gaze promptly from Place to the picture. Have a helper ready to stop the test.
4. Verify that the actual Windows pointer follows gaze with Grid dwell-click **off**. The script samples the mouse, not eye-tracker data. If the pointer stays over Place, or focus lands on the wrong window, stop testing on real content. The current script can click there and send the label to the wrong target.
5. Success means one label at the intended spot, no second click when looking elsewhere, the Grid dwell-click indicator still off, and no manual mode change needed. Repeat with a second label, Back, and an empty label. Save and reopen the result.

If the indicator stays on, inspect the tablet's actual cell commands, any on-entry commands, and the initial Grid mode. If the indicator is off but a stray click occurs, investigate the script's pointer/focus checks and any independent eye-tracker mouse emulation. These are different failures. Do not assume a persistent dwell mode means Windows is holding the physical mouse button down.

## What lives where

There are three separate deployments. Updating one does not update the others.

- **Grid layout and actions** live inside the installed Grid set. `Computer Control_for user.gridset` is the user-path export in this repository. The local `Computer Control.gridset` is the editor-path version. Neither is proof of what Grid is running on the Surface. Adding a set creates a new tile; pulling Git does not update an installed tile.
- **Automation** lives in [AutoHotkey/WindowsScripts](AutoHotkey/WindowsScripts/). Grid starts scripts by path; they are not embedded in a `.gridset`. The tablet uses the same path convention as the existing Pictures Folder cell. [update_all.ahk](AutoHotkey/update_all.ahk) pulls `origin/main` in the checkout above `AutoHotkey`. Only published changes can arrive through that pull. Verify the tablet's revision and actual files, not just an “up to date” popup. An already-running label bar or placement process continues running its loaded code.
- **ShareX settings** live outside the checkout, in `C:\ShareX-22.5.0-portable-x64\ShareX\ApplicationConfig.json` and `HotkeysConfig.json`. Configure these on the Surface separately. The ShareX executable is `C:\ShareX-22.5.0-portable-x64\ShareX.exe` in both environments. The old network drive `S:` is not needed.

Use these path conventions literally in the right place:

- Grid **Start program**, user: `%PROFILE%\Documents\Espanso-AHK\AutoHotkey\WindowsScripts\` followed by the script name.
- Grid **Start program**, editor laptop: `C:\GITRespositories\AHK\AutoHotkey\WindowsScripts\` followed by the script name. The unusual spelling is intentional. Do not deploy it to the tablet.
- ShareX screenshots setting: `%USERPROFILE%\Pictures\Screenshots`. In AHK v2 use `EnvGet("USERPROFILE") "\Pictures\Screenshots"`. Grid's `%PROFILE%` token and the Windows environment variable are not interchangeable. There is no `A_UserProfile` in AHK v2.

The two exports differ at **38 script references in four grids**: Keyboard (2), Annotate (1), Text (34), Confirm Screenshots Folder (1). Preserve unrelated grids and paths. The optional minimize script is separate from those 38 references.

### Archive status and preservation

- At `6566d17` the tracked user archive has 515 files at the correct root. The **modified local user archive** has those same 515 files plus a byte-identical second tree under `Computer Control_for user/` and 122 directory entries (1,152 ZIP entries total). This is an archive packaging difference, not 515 new user edits. Its ZIP integrity check passed; that does not establish Grid compatibility. Do not distribute that working copy as a clean release.
- `Computer Control_for user.gridset` is tracked even though its name appears in the local `.gitignore`. Ignore rules do not untrack existing files. Do not accidentally include the modified binary in a documentation or script commit.
- The December 10 comparison against `Computer Control_121026.gridset` found no unrelated user changes **at that time**. The 502-file export had 496 identical files, six changed files and no user-only files. The integration added 13 files. Changes concerned ShareX paths, the Windows Scripts entry cell and icon, the file map and Grid metadata. That comparison does not cover subsequent tablet edits. Historical exports such as `ShareXGridSet_old.gridset` are not current baselines.
- Never replace the entire live AAC set from a stale snapshot. Do not delete `Computer Control`, `Computer Control (1)` or the working ShareX set. Keep a dated, untouched export outside the build directory and retain a known-good tile until the user validates the replacement.

## Interaction design and tradeoffs

The starting point was the **Chrome Keyboard - Bottom** grid. Familiar Dock, Back, Navigation, dwell, rest-gaze, ABC and clock controls reduce relearning. The user rearranged the two 10-column rows; preserve the latest layout and icon positions. The old `ShareX` page is still present for compatibility. The intended entry is **Windows Scripts → SHARE X → ShareX Keyboard - Bottom**, not a detour through the old page.

- **Use Grid for navigation, ShareX for native operations, and AHK for gaps.** A separate script per hotkey would add deployment and focus problems. ShareX normally runs as one tray process; another launch forwards the action. For arguments, use Grid **Start new** (`AllowSwitchTo=0`), not **Switch to existing** (`1`), which can just focus the window. Put the executable in File and the argument on a single line in Arguments.
- **Avoid precision work when a prepared action is enough.** Window and preconfigured-region captures need one selection. Stills have a short delay so gaze can move away. Recording, quitting and opening the folder use a second page with a large Back target and an explicit action. A Yes/No command in the same cell does not reliably gate later commands. A deliberate second dwell is preferable to an accidental recording or exit.
- **Use dwell-drag where position really matters.** The user already has a two-point gesture. Do not replace it with cycling through preset sizes/positions. Keep the drawing bar small; freehand, scrolling capture and upload targets were deliberately left out.
- **Annotate still images, not video.** ShareX's image editor handles saved screenshots. This flow does not add annotations to a saved MP4. A live overlay such as ZoomIt would solve a different problem. Marks visible during recording can become part of the recording itself.

## Grid command reference

The following is the root XML in the repository user export. Compare with a fresh Surface export before assuming a button is missing or adding another one.

### ShareX Keyboard - Bottom

- **Screenshots Folder** → `Confirm Screenshots Folder` → [OpenScreenshotsFolder.ahk](AutoHotkey/WindowsScripts/OpenScreenshotsFolder.ahk). This no-argument cell uses `AllowSwitchTo=1`. The script requests elevation if needed, then opens the signed-in profile's screenshot root. It does not create a missing folder. Keep the existing Windows security prompts.
- **Snip** → [SnipAfterDwell.ahk](AutoHotkey/WindowsScripts/SnipAfterDwell.ahk), then `ComputerControl.MouseDragPointerOnDwell`. Dwell at two opposite corners. The script saves a PNG and opens it in the editor. See capture details below.
- **Capture Window** → `-ActiveWindow`. **Above Keyboard** → `-CustomRegion`. The latter name describes the intended crop, not dynamic detection of Grid's position.
- **Last snip** → `-LastRegion`. This repeats **ShareX's** last known region. The AHK snip bypasses ShareX's region picker and does not update that state. Do not promise it repeats an AHK snip. Reopening a saved picture is a different action.
- **Annotate** → [OpenLatestScreenshot.ahk](AutoHotkey/WindowsScripts/OpenLatestScreenshot.ahk), then `Jump.To` → `ShareX Annotate`. It searches subfolders by modification time for PNG, JPG/JPEG, GIF, BMP or WebP, ignores videos, and either activates a matching ShareX Image Editor title or launches `-ImageEditor "full path"`. No image means the script exits quietly; Grid can still navigate. A name match is not a full-path identity check. A newly modified older image can become “latest.”
- **Record** → `Confirm Screen Recorder` → `-ScreenRecorderCustomRegion`. Confirm once to start, and invoke the same action again to stop and save. Grid does not know whether a recording is active. Do not use Shift+Print Screen to stop; it can start region selection. There is **no Abort button** in this export. If later requested, `-AbortScreenRecording` discards work and needs its own confirmation.
- **LAUNCH SHAREX** → `-OpenMainWindow`. **Close ShareX** → `Confirm Close ShareX` → `-ExitShareX`, which quits the process. This is different from clicking the main window's X with tray behavior enabled.
- Other controls include Alt+Tab, Ctrl+Alt+Tab, Esc, ABC → `Alpha keyboard - Large`, and the clock → `Control Board - Bottom`. The legacy `Confirm Screen Capture` runs `-PrintScreen`; it is not the Above Keyboard cell.

**Optional tablet actions discussed, not wired into this export:** to hide the main window, run [MinimizeShareX.ahk](AutoHotkey/WindowsScripts/MinimizeShareX.ahk) with **Start new**, no arguments. It sends `WM_CLOSE` to visible ShareX windows whose title contains `Portable`; check title matching and tray behavior after upgrades. There is no documented `-MinimizeMainWindow`; `-silent` is for startup. To add **Reopen latest** on Annotate, run `OpenLatestScreenshot.ahk` with **Start new**, no arguments or jump. It restores the last saved image, not unsaved changes or an editable history.

### ShareX Annotate

Grid sends `ComputerControl.Keyboard` key strings to the target application. **Use lowercase**: uppercase letters caused Grid to hold Shift, so tools failed while Undo worked.

- Highlight `h`, Arrow `a`, Box `r`, Blur `b`: each sends its tool key and then the same `ComputerControl.MouseDragPointerOnDwell` command as the dedicated drag button. Select a tool, dwell at the start, then at the end. These operations draw on an existing bitmap, not a fresh photo of the gaze overlay.
- Several cells may light together because they display the same drag state (`indicatorenabled=1`). That does not select several ShareX tools. The mode itself is functional: switching tools can also change drag state. Check the dedicated drag control before the next gesture. Dwell-click is a different mode.
- Undo `{LEFTCONTROL}z`, Delete `{DELETE}`, Save `{LEFTCONTROL}s`, Esc `{ESC}`. Save before closing. Esc outside a text box may cancel the editor task. Enter outside a text box can continue after-capture tasks; do not use it as Save.
- **Copy in this export is `{LEFTCONTROL}c`**, which can copy only a selected annotation. For the entire rendered image, test `{LEFTCONTROL}{LEFTSHIFT}c`. Earlier work used this combination, but the inspected export does not. If pasting into a mail draft fails, check ShareX's alternative clipboard image setting and test without sending mail.
- **Text** runs `ShareXTextLabel.ahk clear` and jumps to `ShareX Text`. It does not send `t` yet. The older **Step** tool (`n`, single stamp) is absent from the inspected layout. Do not restore old cells over the user's arrangement.

### ShareX Text: why compose before placing

An empty ShareX text box is removed when it loses focus. During testing, jumping to ABC or using the existing Alpha keyboard interrupted editing. That keyboard uses Grid `Action.Letter`, Fast Typing and normal target-app input. Sending individual letters while the canvas has focus can also change tools. The dedicated 10 × 4 page therefore builds a label first, shows a non-activating black preview bar, and injects the completed text once.

All text cells run the same script with **Start new**. `#SingleInstance Off` prevents a replacement prompt on every letter; a named mutex limits the long-lived `serve` display to one instance. `#NoTrayIcon` explains why there may be no AutoHotkey tray item.

- `add a` through `add z`, `add .`, `add ,`, `space`, `back` (Del), `clear`, `shift`: edit the draft, not the ShareX picture. `SHIFT` is an indicator, not label text. Shift is consumed by the next added character, including punctuation or space. **Shift lock was requested but is not implemented.**
- `stop` then `Jump.Back` closes the preview. It does not cancel a separate placement already waiting. The bar polls about every 80 ms. Draft and flags are under `%TEMP%\ShareXTextLabel` with `.txt`, `.shift`, `.stop` and `.place` suffixes. The `.place` flag is legacy; the current routine does not set it to arm placement. Draft text can remain on disk after cancellation. Use non-sensitive test labels.
- `place` reads the draft, closes the preview, waits 300 ms, activates the first eligible ShareX window, waits 200 ms, sends `t`, then samples screen mouse coordinates every 40 ms for up to 30 seconds. A rest of 700 ms within 20 pixels on each axis triggers one click. After 500 ms it sends the entire label and clears the draft. It does **not** send Enter or verify the insertion.
- The window filter excludes blank titles, exact `ShareX` and settings, but does not require `Image Editor`. There is no check that the pointer moved away from the Grid cell, is over the canvas, or that the text box has focus. These are the first safeguards to investigate if placement is unreliable. The preview also uses fixed geometry (`x440 y12`, text width 1040); check tablet display scaling.
- While a ShareX text box actually has focus, Enter finishes the text and Ctrl+Enter inserts a line break. Losing focus can also finish it. Test this in the installed build. The draft keyboard does not edit an existing annotation in place. Do not blindly append Enter to the script: if focus is on the canvas instead, it has a different effect.

If a preview is stuck, try Text → Back or run the same script with argument `stop`. For a pending Place, allow its timeout or use Task Manager → Details → select columns → **Command line** and identify only the AutoHotkey process running `ShareXTextLabel.ahk place` or `serve`. Do not terminate unrelated accessibility scripts. A short-lived process may already have exited. A lit Grid dwell control is not an AutoHotkey process.

## Capture setup on the Surface

Inspect the actual device settings. The **editor laptop's** portable config had the following values when this document was written; Git does not distribute them. Prefer the ShareX UI. For a manual edit, finish active work, exit ShareX fully from the tray, back up the config privately, change only the intended fields, then restart and verify. Closing the main window alone may leave ShareX running and able to overwrite the file.

- Default task: `OverrideScreenshotsFolder=false`, `ScreenshotsFolder=""`. Application: `UseCustomScreenshotsPath=true`, `CustomScreenshotsPath="%USERPROFILE%\\Pictures\\Screenshots"` in JSON, `SaveImageSubFolderPattern="%y-%mo"`. A task override pointing at another profile previously caused access denied even after changing the global folder. Inspect hotkey-specific overrides too. Do not restore old portable backups blindly.
- `AfterCaptureJob` was `CopyImageToClipboard, SaveImageToFile`; `UseAlternativeClipboardCopyImage=true` locally. Confirm the destination and that no upload step is enabled on the tablet. AHK Snip saves directly and does not run this normal ShareX capture pipeline.
- `ScreenshotDelay=3.0`, `ScreenRecordStartDelayEnabled=true`, `ScreenRecordStartDelay=3.0`. The latter is a start delay, not a stop delay. Cursor display was enabled for both. System audio was on, microphone and camera off, hardware encoding required. Confirm audio consent and test encoder support on the Surface before a real recording.
- `CaptureCustomRegion`, `AutoCaptureRegion` and `ScreenRecordRegion` each read `0, 0, 2736, 1824` locally. That is the **entire** Surface display, including a bottom-docked Grid bar. The editor laptop was 1920 × 1080. These values are not embedded in the buttons.

**Calibrating Above Keyboard:** dock Grid at the user's normal size, orientation and scaling. Use a disposable full-resolution screenshot to measure the first pixel row of the bar, `Y`, from the top of the display. For a single screen starting at `(0,0)`, try `0, 0, 2736, Y` in the preconfigured capture region, using the measured integer instead of `Y`. Verify the saved image's bottom edge and a short recording. Both Grid commands request a custom region; do not assume the recorder has an independent crop just because a `ScreenRecordRegion` field exists. If the recording must remain full-screen, verify the two requirements separately before changing a shared setting. No cropped height has been established.

**Why Snip uses a script:** ShareX's `-RectangleRegion` can freeze the screen while the gaze circle is visible. A delay before opening the picker does not wait for selection to finish. The script waits for the initiating button release, then up to 60 seconds for button down and another 60 for release. It records both corners, waits 700 ms, normalizes the rectangle and rejects widths or heights under 8 pixels. It uses Windows `BitBlt` and GDI+ to write `Pictures\Screenshots\yyyy-MM\Snip yyyy-MM-dd HHmmss.png`, then opens it with `-ImageEditor`. Screen contents can change during that wait.

An earlier test produced a PNG but cleanup raised `0xc0000005` at GDI+ shutdown. The current script wraps cleanup in `try`; it does not check every capture/save result before launching the editor. If this recurs, distinguish “file saved but editor failed” from “no valid file.” Verify repeated saves and editor launches; a PNG header alone is not an end-to-end pass.

## Safe maintenance and rollback

1. **Export first.** Preserve the current Surface set and record the script revision, ShareX version, resolution, scaling and dock position. If the set is open in edit mode, resolve unsaved user edits before working on an external copy. Finishing a stale editor session can overwrite a patched archive.
2. **Compare contents, not ZIP size or date.** A `.gridset` is a ZIP. Compare entry names and hashes of uncompressed data, then inspect changed XML by cell coordinates, commands, arguments and images. Check for duplicate trees, path case and separators. Review unrelated changes with the user; merge the ShareX changes into the latest export rather than discarding newer cells. Grid may rewrite `LocalEditorId`, `VersioningId`, thumbnail tone or grid IDs. Do not treat all other differences as metadata.
3. **Edit only a copy.** Keep `FileMap.xml`, `Grids/` and `Settings0/` at the ZIP root. Use forward slashes in ZIP names, no wrapping folder, no redundant directory entries. Preserve exact grid names for `Jump.To` and unique `GridGuid` values. A relative `<Image>.png</Image>` resolves to `X-Y.png` beside the grid XML (zero-based; omitted X/Y means 0). Update the image and `FileMap.xml` together when moving cells. Internal FileMap paths use backslashes.
4. **Check before adding.** Test ZIP integrity, parse the XML, resolve jump targets and custom images, and compare unmodified entries with the baseline. The inspected keyboard uses `0-0.png`, `1-1.png`, `5-1.png`, `6-0.png`, `6-1.png`; Annotate uses `0-0.png`, `1-0.png`; the Windows Scripts ShareX cell uses `1-1.png`. Do not force those coordinates onto a newer tablet layout. Confirm the four script names and user paths above. A valid ZIP alone does not prove Grid can load it.
5. **Stage side by side.** Use Grid Explorer → **Add grid sets**. Verify the new tile, the Windows Scripts entry point and ordinary non-ShareX AAC controls. Do not modify the installed originals, disable network-file prompts globally, or change unrelated grids. Grid on the editor laptop ran elevated; automated input from a lower-privilege process may not reach it. Test with the real access method on the Surface.
6. **Rollback by layer.** Return to the known-good tile if navigation fails. If the failure follows a script update, restore the previously tested scripts through the normal release process; tiles can share the same script paths. If the failure follows a ShareX setting change, exit ShareX and restore the device's own backup. Switching tiles does not undo script or ShareX changes.

### Acceptance checklist for the next handoff

Use a disposable image and a non-sensitive test window. Record results against the actual Surface export and script revision. These are test criteria, not claims of a pass.

- [ ] Existing communication, Back, Navigation, gaze rest and ABC still work. The user's layout and icons match the pre-change export.
- [ ] Launch shows ShareX. If configured, Hide leaves the tray app and editor running. Back cancels Close; confirmed Close really exits.
- [ ] Window capture and Above Keyboard save in the current user's month folder. Check the crop, delay, cursor and absence of unintended upload. Folder confirmation opens the right location.
- [ ] Snip works in both drag directions without a visible dwell ring, repeated errors or a second editor. Test Last snip separately and note which region it repeats.
- [ ] Annotate activates an already-open snip, opens a closed saved image, and ignores a newer video. Draw, undo, delete, save and reopen. Check the whole-image clipboard result separately from selected-object copy.
- [ ] Run the Place test at the top of this document. Confirm no lingering bar, stuck mode, wrong-window typing or need for a helper to turn off dwell-click after each label.
- [ ] Back cancels Record before start. Confirmed Record starts without a picker; invoking the same action stops and saves a playable recording with the expected framing and audio.
- [ ] Reopen the installed tile after restarting Grid. Retain a dated verified export and document any tablet-only changes before the next sync.

Reference: [ShareX command-line arguments](https://getsharex.com/docs/command-line-arguments.html). Recheck command names, editor shortcuts and title matching when upgrading ShareX.
