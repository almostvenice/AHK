# Alpha Core and the Communication Book

Handoff date: 2026-12-24. The integration work was done on 2026-12-14. This records the design, the decisions, and the state of `Alpha Core.gridset` in this repository. Editing that zip does not change the copy already open in Grid 3. The user has to re-import the file.

**Goal:** Bring John's caregiver Communication Book into Alpha Core without replacing the gridset he already uses. Where a book topic and an existing topic cover the same need, the book wording leads. The original control pages stay reachable for anything the book does not say.

**Current file:** `Alpha Core.gridset`, 8,523,003 bytes, SHA-256 `90459bd8952719ebbd1a220d3103562235b26406e0e7849f0d94eb1daf8e9b22`. It contains 85 Communication Book grids. The start grid is still `Keyboard 4 - QWERTY Large Cell`.

**Source document:** `C:\Users\Anatoliy\Downloads\Communication Book .pdf`, 13 pages. Page 1 is the index. Pages 2–3 are Quick. Pages 4–5 are Body. Pages 6–7 are Health. Page 8 is Chair. Page 9 is Media. Pages 10–11 are Other. Page 12 is the alphabet and numbers card. Page 13 is the partner-scan instructions.

## What to do first

1. Re-import `Alpha Core.gridset` from this repository. Grid 3 keeps its own copy. The last save seen under `C:\Users\Anatoliy\AppData\Local\Temp\Grid 3\Grid Sets\Alpha Core.gridset` is not this file.
2. Open Topics, then Communication Book. Confirm the page is not white, the message window and the bottom controls stay put, and a phrase lands in the message window instead of being spoken immediately.
3. From the main keyboard, confirm Dimmer sits on the top row between the message window and Rest, and that it still starts `%PROFILE%\Downloads\dimmer_v2.0.0.b9\Dimmer.exe`.
4. Open Screen Adjustment, Bed Adjustments, VOCSN, and Wheelchair. The book page should show the book wording. The original control page should still open from the link on that book page.

## How the integration is laid out

Alpha Core was left as the user's own gridset. The book was added beside it.

The Communication Book button is on Topics - Main Page, Topics - Main Page 2, and 2 Hit - Topics Main Page. The label is **Communication Book**, in Booster, cream `#EDE6BF`, size 24.

Existing topic buttons that matched a book subject now open the book page first:

| Existing button | Opens |
| --- | --- |
| Screen Adjustment | Communication Book - Quick - Computer |
| TV | Communication Book - Media |
| Wheelchair | Communication Book - Chair |
| VOCSN | Communication Book - Health - Trach |
| Personal Needs | Communication Book - Other - Scratch or rub |
| Bed Adjustments | Communication Book - Quick - Temperature |
| Body Adjustments | Communication Book - Body |
| Needs - General | Communication Book - Quick |
| Needs - Medical | Communication Book - Health - Medical |
| Emergency | Communication Book - Quick - Urgent |
| Comfort & Positioning | Communication Book - Body |
| Entertainment | Communication Book - Media |
| Personal Care | Communication Book - Health |
| Scheduling | Communication Book - Quick - Calendar time |

The original pages were not rewritten. Each overlapping book page has a link back to the original controls, so the older sentences and the extra controls are still one tap away. Examples: Screen Adjustment Controls, Bed Remote & Adjustments, Bedding & Pillows, VOCSN Original Controls, Original Wheelchair Controls.

Book pages use the same frame as a Topics content page such as Topics - Bed Adjustments. The top row holds the clock, Clear, the message window, Rest, and Speak. A thin spacer row sits under that. The choices are in the middle. The bottom row holds Back, the keyboard, Topics, settings, Speak, Rest, Clear, the date, add-to-word-list, and delete-word. Dimmer was added on that bottom row, in the open pair of cells between Speak and Rest.

Phrase pages have four content rows, six boxes per row. The alphabet card and the numbers card have five content rows so the partner-scan rows stay intact: vowels down the first column, and numbers starting 1, 4, 7.

A book phrase writes into the message window, the same way a Topics phrase does. It does not speak on its own. Speak on the frame reads what is in the window. Alphabet, numbers, space, and delete still type the way the keyboard does.

## Thought process

### Keep the existing gridset

The first request was an outline of overlaps, with no edits. A later request asked to reorganize Topics into the book's categories and move the other topics under those headings. That version replaced Topics - Main Page and was rejected. The user wanted the existing Alpha Core setup kept, with the book appended.

The user's own copy, dropped into the repo on December 13, is the baseline. An older backup from before the rejected reorganization is not that baseline. Saved messages, the keyboard, and settings on the user's copy differ from the older backup.

### Book wording leads, original controls remain

Where the book and an old topic overlapped, the old button was pointed at the book page. The old page was left intact and linked from the book page. That way a caregiver sees the book's phrases first, and the detailed controls are still available.

The first merge also copied some old sentences onto the book pages, after the book choices. Those copies used the old wording, such as "please move the computer to my left" and "please turn the fan on." The book page then showed both the book language and the old language, and the link opened the old page as well. That was the overlap the user noticed on Computer and Screen Adjustment.

The same double listing was on Temperature, Feet, Suction, and Trach care. Those copied lines were removed. The book wording stayed: Out of sight, To me, Computer card, Calibrate, Other, Hot?, Cold?, Sheet, Duvet, Fan, Cough assist, Trach care, and the rest. The links to the original pages stayed, so lines the book does not contain are still on those pages. Screen Adjustment, for example, still has away, closer, headboard, feet, push away, and the reboot message.

Two appended lines were left on the book because they were not duplicates of a line still sitting on an original page: Pad Behind Head, and Tilt Before Recline.

### Layout follows Topics, not a new book design

The first book pages had a title row, large tiles, and a short footer. The user asked for the Topics content-page frame, with the controls fixed at the top and bottom. The book pages were rebuilt from Topics - Bed Adjustments. The full-width title was dropped because the message window takes that place. The scan description still names the page.

### Phrases fill the window

After the frame was in place, book phrases were still `Speech.SpeakNow`. Choosing one spoke it and left the message window empty. Topics phrases use `Action.InsertText` and add the words to the window, with a space after each word, so the next choice continues the sentence. The book phrases were changed to that command. The button label stays the book caption.

### Color

The user asked to follow the Night Screen scheme, then to carry the beige through the whole gridset.

Two different beiges were already in the file. Night Screen and the Access style used a black cell, a taupe border `#A38F84`, and a muted font `#75706B`. The core-word keys used cream `#EDE6BF` and several pastels, with a light font. Changing the default font globally would have made either the cream keys or the black cells unreadable. The recolor was done cell by cell:

- Light or pastel fills became cream `#EDE6BF`, with black text.
- Black or transparent cells kept a light font, changed to cream `#EDE6BF` where the old font was a light gray or white.
- Confirmation green `#61BD6D` and red `#D14841`, and their white text, were left alone.

That pass also rewrote every non-transparent border to taupe. The user then asked to keep the original outline scheme. The outlines were restored from the December 13 original: blue `#54ACD2`, yellow `#FAC51C`, teal `#76FFE3`, salmon `#E8A7A6`, light gray `#D3D3D3`, and the other original border colors. Fills and fonts from the beige pass were left as they were.

Book boxes were then given the dark gray fill `#353841` used by the Topics style named Low Contrast - Dark Gray, with the cream Booster text kept. After the outline restore, those book boxes still use the Access border `#A38F84`, which is the border that style already had in the original.

Book boxes all use the same type: Booster, size 20, cream. Some longer captions had been size 16. Those were brought to 20 so the boxes match.

### Dimmer, and what was refused

Night Screen already had a Dimmer cell. The path was left exactly as `%PROFILE%\Downloads\dimmer_v2.0.0.b9\Dimmer.exe`. A running copy at `Downloads\Dimmer.exe` was not substituted, because the user said not to change the path.

Brightness controls were not copied onto every screen. The user said that did not make sense. Later the user asked for the Night Screen Dimmer box on the fixed bottom controls. It was placed on the Topics-style bottom row, and then on the main keyboard between the message window and Rest. The keyboard message window was narrowed from 12 columns to 10 so the Dimmer could sit beside it. The Night Screen brightness cells were not copied. The Dimmer command on Night Screen was left in place.

### The white Topics screen

After the book was merged, Topics opened as a white screen. Grid 3's log showed `Type 'String needs to have a public default constructor'` while reading `Topics - Main Page`. The cause was a rewrite that turned `<AudioDescription></AudioDescription>` into `<AudioDescription />`. Grid 3's reader rejects that self-closing string. Empty audio tags have to stay explicit. The same rule applies to any later rewrite of these pages. CDATA captions, such as a caption that is a single space, also have to survive a rewrite.

## Book pages

The 85 grids follow the PDF, with a few splits where one book line offered a choice:

- Quick: Urgent, Temperature, Nebulizer, Formula, Tube is pulling or hurts, Hand sanitizer, Whisper valve, Ready, Computer, Bell, Calendar time, Pointing, Phrases, Peace.
- Body: Upper Body, Lower Body, Body Parts & Clothing, and the pages under those.
- Health: Trach, including Adjustments, Suction, Teeth, Trach care, and Other Nebulizer Treatments; Medical, including Medication, Pain, Symptoms, Toileting, and Vitals.
- Chair: Move chair, Positioning, Headrest, Head strap, Chest strap, Seat cushion, Troubleshooting.
- Media: Basics, Audio, Video, Headphones.
- Other: Benny, Going Out, Scratch or rub, Lights, Foot pedal bell, Team Communication, Note taking, Walk.
- Alphabet Card, Numbers Card, Back Options, Abbreviations, Instructions.

Spelling corrections already in the grid: Mucomyst, Ocusoft, Pointing. Slash choices such as Hot/Cold were left as the book wrote them where they were a single choice, and split where the book listed separate actions.

## What is still true on the original pages

The original topic pages still use their own sentences. That is intentional. The book page is the first stop. The original page is the place for the extra controls and the older phrasing.

Mask Positioning still contains three computer lines that match the old Screen Adjustment wording: tilt upwards, tilt downwards, and the white handle. Those were not removed, because they sit on the mask page rather than on the book page.

VOCSN still has Fan Off, which is the same sentence as the old bed line. The book Temperature page no longer repeats Fan On, Fan Off, or Scooch.

## Grid 3 file rules

`Alpha Core.gridset` is a zip of Grid 3 XML. Paths inside the zip use forward slashes, `Grids/<name>/grid.xml`. FileMap uses backslashes.

Do not reserialize an existing grid with a tool that collapses empty elements. `<AudioDescription />` makes the page fail to load. Write `<AudioDescription></AudioDescription>`. Prefer editing the style or cell text in place.

A cell image stored as `<Image>.png</Image>` is the file `Grids/<grid>/<x>-<y>.png`, and that file has to be listed in FileMap. The Dimmer icon was copied from `Grids/Night Screen/9-11.png`.

The installed Grid 3 on this PC is SensorySoftware.Grid3 3.0.104.14. The storage reader was used to check the Topics menus and the book pages after each structural change. That check does not replace opening the gridset in Grid 3.

## Copies kept outside the repo

These are backups from the integration, not files to import unless a step has to be undone:

- The December 13 original the user supplied, hash starting `1af97530`.
- The gridset just before the Topics frame and the beige pass.
- Later backups from before the font unification, the workspace change, the duplicate-line removal, the gray fill, and the outline restore.

The December 13 original is the one to use if the integration has to be rebuilt. The older pre-reorganization backup is a different, earlier file.

## Open checks

The storage reader accepted the Topics menus and the book pages after the last outline restore. The live Grid 3 window was not rechecked here after that restore. After re-import, look at one book category, one phrase page, the alphabet card, the main keyboard, and Night Screen.

If a later edit touches book pages, keep the book wording, keep the links to the original pages, keep Booster 20 cream on the gray boxes, and keep the restored outlines.
