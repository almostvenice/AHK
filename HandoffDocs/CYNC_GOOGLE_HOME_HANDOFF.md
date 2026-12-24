# Cync wireless switches, Google Home lights, and Pixel tablet

Handoff date: 2026-12-24. Based on the November 24–25 setup and December 21 tablet discussion. This is a record of the design and reported tests, not an export of the live home.

**Goal:** Give each wireless wall switch independent control of one light without rewiring the house. Keep the lights available for voice, tablet, and accessibility controls. The first targets were Govee lights, but the design should also work with other lights that Google Home can control.

**Where to resume:** Two switch/plug pairs were configured in Cync. Before buying hardware, resetting devices, or changing code, verify that Google Home sees each plug change when its physical switch is pressed. Then check the four household automations and test each light separately.

## What was confirmed

- The first Cync wire-free switch operated a Cync plug after placement in the same Cync "room". The plug also responded in the Cync app and eventually in Home Assistant (HA).
- The second pair was configured in the Cync app. The linked Cync service in Google Home offered **Reconnect account** and **Unlink account**. Import of the second plug and independent operation of both lights were not explicitly confirmed.
- Google Home offered a color picker for a light. Some colors worked; others produced a color-temperature-related error. An HA control examined during troubleshooting showed only on/off. It was not established that these were the same underlying entity.
- The tablet is a 2023 Pixel Tablet running Android 17. A caregiver page was discussed, not confirmed installed. A Google speaker was reported to support Thread; its exact model was not verified.

### Record the live assignments

Use the actual names shown in each app. A and B below are placeholders. Do not assume the original *Family Room* and *Bedroom* screenshots reflect the final pairings. They predate the second pair.

- **A:** switch location ___; Cync room/group ___; plug name in Google Home ___; target light ___; linked via ___; ON/OFF automation names ___; tested on ___.
- **B:** switch location ___; Cync room/group ___; plug name in Google Home ___; target light ___; linked via ___; ON/OFF automation names ___; tested on ___.

Record which service supplies each light in Google Home device settings. If the same fixture appears through both Govee Home and Home Assistant Cloud by Nabu Casa, test each tile individually and record which one the automation uses. Do not assume either route supports all the same controls.

## How it works and why

1. **Cync** handles the physical press. The battery switch is a remote for compatible Cync devices. It does not supply mains power, and a missing on/off tile for the remote is not evidence of a failed pairing.
2. **The plug** provides a state Google Home can observe. Keep it powered, with nothing plugged into its outlet. Its relay can click on and off without cutting power to the smart light.
3. **Google Home** watches that specific plug. A change to on runs an explicit *turn on* action for its light. A change to off runs *turn off*. The light remains connected to its own service throughout.
4. **The light's provider** executes the action. A direct Govee Home link does not need HA for this route. A light exposed by Nabu Casa still depends on HA and that cloud connection, even though the automation lives in Google Home.

The key distinction is **plug state versus button press**. The plug reports on/off, not which remote pressed a button. Two remotes controlling the same plug can operate the same light from two locations, but Google Home cannot use that single state to distinguish two intended lights. This workaround needs one independently observable plug per independently controlled target, not necessarily one per bulb.

### Alternatives considered

- **Direct Cync-to-Govee pairing:** Both products having Bluetooth does not make them compatible. The Cync remote controls Cync devices in its assigned room/group. Google Home provides the cross-brand link.
- **HA as the button receiver:** The custom integration offered the plug and room controls, not a separate press event for this remote. A device named “Cync Smart Switch” with a room entity did not establish that it could receive button presses. A custom integration rewrite was not justified by those observations.
- **Wired wall switch:** The TP-Link KS200 requires wiring and a neutral. Cutting power to a smart bulb would also prevent app control while off.
- **Brand-specific or Matter buttons:** A Govee remote would narrow the choice of targets. A compatible Matter button could eventually replace a signal plug if Google Home exposes its presses as starters. See the upgrade check below.

## Reproduce or repair a pair

### 1. Isolate the pair in Cync

1. Leave a working pair alone. For a new pair, add the plug to the existing home in the **Cync app** using 2.4 GHz Wi-Fi. The [indoor plug considered for this setup](https://www.walmart.com/ip/14709802454) also supports Matter. Use Cync setup for this design; do not reset it for direct Matter pairing.
2. Add the wire-free switch if it is not already listed. Follow its app prompts to wake it for configuration. No persistent toggle is required for the remote itself.
3. Give the pair its own Cync room, for example `Lamp A Controls`. Put only switch A and plug A there. Repeat with `Lamp B Controls` for B. Separate rooms are a simple way to avoid overlapping controls, even if both lights are physically in the same room.
4. Press A and watch the plug states in Cync. Only A should change. Repeat for B, testing both directions. Fix any cross-control here before editing Google Home.

### 2. Check Google Home discovery

1. In **Home → All devices**, look for both plugs by name, including unassigned devices. If both are there, skip reconnection.
2. For first setup, use **Add device → Link apps or services → Cync** and authorize the account that owns the pairs. If already linked and a plug is missing, use **Reconnect account**. Do not unlink as a refresh: that removes the service's devices from Google Home and can disrupt existing routines.
3. Assign each plug to the same Google Home household as its target light. Google Home room names organize the UI; the separate Cync rooms determine which physical switch controls which plug.
4. With the Google Home plug tiles visible, press each physical switch. Confirm the correct tile changes without tapping it in Google Home. Being able to operate a plug from the app alone does not prove that physical changes will start automations.

### 3. Create or inspect the household automations

In Google Home, review **Automations** for existing rules first. For a missing rule, use **+ → Automation** and choose **Household** if prompted. Under **Starters**, add the individual plug and select *turns on* or *turns off*. Leave conditions empty. Under **Actions**, select the individual light and the matching power action. Save and check that the automation is **Active**.

- `A on`: plug A turns on → turn light A on.
- `A off`: plug A turns off → turn light A off.
- `B on`: plug B turns on → turn light B on.
- `B off`: plug B turns off → turn light B off.

Use explicit power actions, not *toggle*, room-wide actions, or a second action targeting the starter plug. Repeating an explicit on command leaves an already-on light on. Keep color and brightness out of the first test. If the plug is absent from the starter list, check the household and device support before proceeding. A controllable tile is not necessarily an eligible starter.

## Caregiver controls on the Pixel Tablet

For a dedicated page on the unlocked tablet, long-press an empty part of the Android home screen, select **Widgets → Google Home → Favorites**, and drag it to a separate page. Choose **Choose Custom**. Select only the needed lights and other approved controls. Resize the widget and put the most-used controls first. This does not replace the owner's Google Home Favorites.

For a charging or docked tablet:

1. Swipe down, tap **Home**, scroll to **Edit**, and accept the prompt for unique Pixel Tablet favorites. Select devices or automations, save, and use **Reorder**. These tablet favorites no longer track changes to the regular Favorites list.
2. Under **Settings → Display & touch → Screen saver**, enable the screen saver, choose **Home Controls**, and select **While charging** or **While docked and charging**.
3. Only if appropriate, enable **Use device controls** under **Display & touch → Lock screen**. Test while locked with the caregiver. Anyone with physical access may be able to operate those controls. A curated page is not an access restriction. Leave sensitive controls off it.

Use plain labels and avoid showing both a plug and its light as two apparently identical controls. For power that follows the physical switch, use the plug tile as the command and verify that the light follows. For brightness or color, open the **actual light** in Google Home by pressing and holding its tile. A caregiver can use that light directly if a routine fails.

**State can drift:** If someone turns the light off directly while its plug remains on, Google Home sees no new plug event. The next press may only turn the plug off, leaving the light off. Check both states, then deliberately change the plug to the desired state. Wait for each change before pressing again. Avoid adding reverse automations without testing for loops.

## Acceptance test and fault isolation

Start with both plugs and lights off. Use the physical switches, not the automation editor's Run button. Wait for each step to settle.

- [ ] A on: plug A and light A turn on; B stays off.
- [ ] B on: plug B and light B turn on; A stays on.
- [ ] A off: only A turns off.
- [ ] B off: both pairs are now off.
- [ ] Change one light from the tablet, then restore matching plug/light states. Confirm the caregiver knows which tile controls which fixture.
- [ ] Verify any required brightness or color preset on each individual light. Record any failing shade, exact error, model, and provider.

If a test fails, stop at the first point where the observed state differs from the expected one:

- **Wrong plug clicks or neither clicks:** Check Cync room/group membership, plug power, switch battery, and range. Do not factory-reset a connected remote just because it lacks a toggle.
- **Cync changes but Google Home does not:** Check the linked account and plug tile. Reconnect only if needed. Test physical state reporting again.
- **Google Home sees the plug change but the light does not follow:** Check automation activity, starter direction, active status, and the individual target. Run the action manually to distinguish a starter problem from a light-control problem. Disable only the affected pair's two rules while testing; leave the other pair working.
- **Only some colors work:** Try a saturated color and a white-temperature preset separately in Google Home, then compare with Govee Home. In HA use **Developer tools → States** and inspect the light's `supported_color_modes` and any Kelvin limits. `onoff` alone cannot provide a color picker. A failed shade does not prove that all colors are unsupported.
- **Dimmer or repeated presses do nothing:** This plug cannot report brightness, hold, or multi-press events. Rapid changes may also arrive late. Use the light's own controls for dimming.

## HA diagnostic history and repository boundaries

The original experiment used [Cync Lights](https://github.com/nikshriv/cync_lights) v1.0.1 via HACS, distinct from [HA's built-in Cync integration](https://www.home-assistant.io/integrations/cync/). If restoring that experiment, add the custom repository as **Integration**, then **Download** it in HACS *before* restarting HA. Reopen the browser, add **Cync Lights** under **Settings → Devices & services**, and use the primary Cync account. Select the individual plug, not just its room.

The HA toggle initially reverted after a few seconds, but the plug subsequently worked. That does **not** establish a retired server, a broken command format, or a need to patch the integration. If it recurs, compare the physical relay, Cync state, HA activity timestamps, and **Settings → System → Logs** filtered for `cync_lights`. Do not change a working Google Home setup to troubleshoot an optional HA control.

The pairings, Google Home automations, and tablet layout live outside this repository. No AutoHotkey process needs to run for the physical switch routine. The Windows accessibility controls are a separate path:

- [SendCommands.ahk](Commands/SendCommands.ahk) reads the clipboard for Grid 3 commands. It maps the old `Light Strip B` name to `Headboard Strip Light` and routes recognized power/color commands through [call_webhook.ps1](WebHooks/call_webhook.ps1). A bare strip command defaults to white. Other commands can fall through to [send_text_command.ps1](Commands/send_text_command.ps1). Verify those names before renaming a light.
- [Family Room Chandelier toggle](Entities/FamilyRoomChandelier/Toggle.ahk) targets `light.front_foyer_chandelier` directly in HA. This is not evidence that the chandelier belongs to either Cync pair.
- **Credential follow-up:** The tracked chandelier script contains a hard-coded HA bearer token. Coordinate replacement and revocation with the owner before sharing the repository. Keep credentials, webhook URLs, pairing codes, and unredacted logs out of handoff notes.

## Upgrade check and references

If replacing the plugs, pilot **one** battery-powered Matter button first. Verify the speaker's exact model against [Google's hub list](https://support.google.com/googlehome/answer/12391458?hl=en). A Thread button needs a Thread border router and a Matter hub; Pixel Tablet Hub Mode alone does not provide them. Confirm that Google Home offers the required press events under Starters and that they reliably operate a target light before retiring either pair.

- [GE: wire-free switch installation and room assignment](https://www.gelighting.com/sites/default/files/products/a28e0b1e-1c3d-417d-b07d-3ea9476c677c.pdf)
- [GE: link Cync to Google Home](https://www.gelighting.com/user-guides/google-assistant-guide)
- [Google: reconnect linked services](https://support.google.com/googlehome/answer/9159862?hl=en) and [supported automation starters and actions](https://support.google.com/googlehome/answer/15684394?hl=en)
- [Google: custom Favorites widget](https://support.google.com/googlehome/answer/14887882?co=GENIE.Platform%3DAndroid&hl=en) and [Pixel Tablet home panel and screen saver](https://support.google.com/googlepixeltablet/answer/13555147?hl=en)
