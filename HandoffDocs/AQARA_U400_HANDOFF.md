# Aqara U400 locks, Home Assistant, and Google Home

Handoff date: 2026-12-24. Based on the December 7–9 setup, the December 21 back-door outage, and the December 24 Thread change reported by the owner. This is a record of what was observed and decided. It is not an export of the live home, and it does not contain pairing codes, admin PINs, or account credentials.

**Goal:** Keep three Aqara Smart Lock U400 deadbolts usable from the keypad, the Aqara Home app, Home Assistant, and Google Home. Local lock and unlock from Home Assistant and Google Home go over Matter on Thread. Fingerprints, Aqara PINs, and door-open state stay in Aqara Home.

**Where to resume:** On 2026-12-24 the owner reported that the back door lock had dropped off Thread again, and that the repair was to disable the eero Thread network and make the Google Thread network the preferred network in Home Assistant. Before changing anything else, confirm that all three locks are online in both Home Assistant and Google Home, that each lock’s Matter info shows network name `Google-97F3`, and that eero Thread is still off. Then run the acceptance checks at the end of this note.

## Current state to verify

Record the live names. The screenshots used these labels; do not assume a third lock’s name.

| Lock | Home Assistant name seen | Area seen | Serial | Matter node | Thread network | Firmware | Last confirmed |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Front door | Front Door Lock (Aqara) | Family Room | 54EF4410018BE21C | 13 | Google-97F3 | 3.1.1.4 | 2026-12-21, online, battery 97% |
| Back door | Back Door Lock (Aqara) | — | 54EF4410016BE51C | 9 | Google-97F3 | 3.1.1.4 | 2026-12-24, owner reported a drop and a Thread repair; online state not rechecked in this note |
| Third lock | — | — | — | — | — | — | 2026-12-21, owner said the other two locks were available; page not captured |

Hardware version on both captured locks was `1.0.0.0`. Both were Thread sleepy end devices, which is the normal Matter role for a battery lock. MAC addresses seen on 2026-12-21:

- Front door: `e6:ff:55:92:51:d2:03:4b`
- Back door: `e6:08:56:d6:6e:62:05:0b`

Home Assistant runs on a Raspberry Pi. Google Home is used on the household tablet. The Thread border routers seen on 2026-12-08 were:

- Google network `Google-97F3`: two Nest Hub Max units (`#8C31`, `fuchsia-b02a-4378-5388.local`; `#1FAE`, `fuchsia-ac67-848b-3362.local`) and a device labeled `Google Home Speaker #E925` (`Nest.local`).
- eero network `eero-thread-0cf9`: three eero border routers (`#56D0` `eero-admd.local`, `#DD96` `eero-6gnc.local`, `#E515` `eero-ff19.local`).

On that date Home Assistant showed **You don't have a preferred network yet.** The owner later reported disabling eero Thread and setting the Google network as preferred. Recheck **Settings → Devices & services → Thread** before trusting that as the live state.

## How the pieces fit

1. **The lock itself** stores fingerprints, Aqara PINs, and the admin credential. The keypad, fingerprint reader, and speaker are on the exterior panel. The battery, **Set** button, **Reset** button, Aqara MagicPair code, and Matter code are on the interior panel. Those two halves are joined by a green plug and a smaller antenna lead. Until both are seated, the lock can be partly alive and still silent.
2. **Aqara Home** talks to the lock over Bluetooth when the phone is nearby. That path is what shows door open/closed, enrolls fingerprints, and manages Aqara users. Without a nearby Bluetooth session the Aqara app can show the lock as disconnected even while Matter still works.
3. **Matter over Thread** is the path Home Assistant and Google Home use. The lock joins one Thread network. A Thread border router on that same network carries the lock onto the home LAN over IPv6. Home Assistant and Google Home are separate Matter controllers. Each needs its own commissioning or share. Sharing does not move the lock onto a second Thread network.
4. **Google Home** needs a Google Thread border router on the network the lock actually joined. In this house that is the Nest Hub Max pair on `Google-97F3`. Linking the Aqara account inside Google Home is a different path and did not give lock or unlock control in the research done during setup. The working path was Matter.
5. **Home Assistant** has no Yale-style Aqara account integration for the U400. The lock appears through the Matter integration. Commissioning and sharing are done from the Home Assistant app on the tablet, because that step uses the tablet’s Bluetooth. The Pi browser cannot finish it.

The old Yale locks were different. Those went into Home Assistant through the Yale app, and Google Home saw them through Home Assistant. Copying that order onto the U400 would have meant exposing a Home Assistant lock entity to Google over the cloud. The path that was actually used keeps both apps as local Matter controllers.

## Thought process

The first failure looked like a Bluetooth pairing bug. Aqara Home returned **device not found, code 10024**. The lock had connected briefly, the app then asked for an admin password and rejected it, and the lock never spoke. The paper insert did not say, in words, that the two halves must be cabled together. The speaker is on the front panel, so silence meant the front was not connected. Seating the two plugs fixed discovery, the voice prompt, and the admin-password step.

After that, the design question was how to match the old Yale arrangement. Research on 2026-12-08 showed the U400 is certified for Home Assistant through Matter, not through an Aqara cloud login. Users, PINs, and fingerprints cannot be copied from one lock to another. Aqara’s own notes said door status is shown only while the phone is connected over Bluetooth. A December 2026 forum request still asked Aqara to expose the Matter door-position attribute. Matter reports bolt state: locked, unlocked, or jammed. A locked bolt does not prove the door is shut.

The first recommended order was Google Home first, then share into Home Assistant, because the Nest hubs were already the Google Thread border routers. The owner had already added the locks to Home Assistant, so the order became: keep the lock in Home Assistant, then share it to Google Home.

That share failed in a specific way. Google Home found the lock and then failed while searching and adding. The Thread page explained why the house was a bad place for that. There were two Thread networks, eero and Google, and Home Assistant had credentials for neither. A lock can join only one of them. Home Assistant’s preferred-network setting also does not fully control commissioning from the Android app. The tablet’s own stored Thread credentials decide which network the add screen uses. That is why, after eero was set preferred, the tablet still said it was connecting to a Google Thread network, and the add still succeeded.

The share itself has two stages that are easy to confuse. Home Assistant already has a Matter session, so it can open a sharing window and show a code without anyone pressing **Set**. Google Home then has to discover the lock. “Can’t find” means that discovery missed, not that Home Assistant failed to make the code. The first share expired. A later run of the share succeeded, and Google Home had the lock.

On 2026-12-21 the back door lock went unavailable in Home Assistant at 11:18:52 while the other two locks stayed online. Both captured locks were on `Google-97F3` with the same firmware. A system-wide Matter or IPv6 failure was therefore unlikely. The lock still worked in Aqara Home over Bluetooth. After a ping succeeded, control returned, with a 1–2 second delay that is normal for a sleepy Thread lock. No reset or re-pair was done.

On 2026-12-24 the owner reported another back door drop, and said the fix was to disable eero Thread and make the Google Thread network preferred in Home Assistant. That matches the earlier diagnosis: two Thread networks in one house give the tablet and the border routers two places to put a battery lock, and the back door is the lock that has already fallen off. The preferred network in Home Assistant is still only part of the fix. The tablet must also hold the Google Thread credentials, and eero must stop advertising a second Thread network.

## What the two codes and the buttons do

The U400 has two codes on the interior panel.

- **Aqara MagicPair code:** binds the lock to Aqara Home over Bluetooth.
- **Matter code:** binds the lock to the first Matter controller. After that first Matter bind, the printed Matter code is spent. Later controllers get a newly generated code from the controller that already has the lock.

**Set** is the small button in the battery compartment, next to **Reset**. A short press wakes pairing or setup. Aqara’s rule is that any voice prompt means the lock is awake for pairing, and that window lasts about 10 minutes. **Reset** is a 5-second hold. If an Aqara admin has been saved, reset asks for that admin first. If no admin was saved, it resets directly. A factory reset clears fingerprints, codes, and every app binding.

Aqara Home admin PINs are 6 to 10 digits. The app rejects obvious patterns such as `123456`, `654321`, `111111`, and `000000`. The PIN is written over Bluetooth, so a dropped session can look like a rejected password.

Account region for Bluetooth binding has to be United States, Canada, Singapore, Australia, or New Zealand. This house is in the United States.

## Setup that was used

Do not repeat a full reset on a lock that is already working. This section is the procedure that matched the successful path, for a lock that has to be added again.

### Before adding a lock

1. Confirm the exterior and interior halves are cabled together and the battery is seated. Touch the keypad. It should light. Press **Set** once. The lock should speak.
2. Add the lock to Aqara Home with the MagicPair code if it is not already there, and finish the admin PIN while standing at the lock.
3. Leave eero Thread off. In Home Assistant, **Google-97F3** should be the preferred Thread network, and Home Assistant should show that it has that network’s credentials.
4. On the tablet, the Home Assistant app needs the full Play Store build, Bluetooth on, and location permission set to allow all the time. The tablet, the Pi, and the Nest Hub Max units need to be on the same home Wi-Fi, with IPv6 working. Turn a VPN off for the add.
5. Keep a Nest Hub Max within a few meters of the lock during commissioning. Aqara’s guidance is about 5 meters, or 3 meters through a wall.

### Add to Home Assistant

1. Press **Set** once.
2. In the Home Assistant app, open **Settings → Connectivity → Matter → Add device**, choose that the device is new, and scan the Matter code. If the printed code was already used, generate a fresh Matter code from the controller that still has the lock.
3. Watch which Thread network the tablet says it is joining. The useful result is the Google network, even if Home Assistant’s preferred network was set to something else. After the add, open the lock’s **Matter info** and confirm **Network name** is `Google-97F3`.
4. Confirm lock, unlock, battery, and recent lock events on the device page.

### Share from Home Assistant to Google Home

1. In the Home Assistant app, open the lock under Matter and tap **Share device**, then **Share device** again. Home Assistant does not need **Set** for this step. It already has a connection.
2. If the app offers **Share with app**, choose Google Home. Otherwise enter the new code in Google Home promptly. The code from a failed attempt is spent.
3. If Google Home says it cannot find the lock, press **Set** once so the lock also advertises, generate a new share, and stay next to the lock and a Nest Hub Max until the add finishes.
4. Confirm the share in Home Assistant: on the lock, open the three dots beside **Share device**, then **Manage fabrics**. **Google LLC** should be listed.
5. Test lock and unlock from Google Home and from Home Assistant. A 1–2 second delay is expected.

### Users

Each lock has its own user list. Enroll fingerprints and Aqara PINs on each lock in Aqara Home, with the phone next to that lock. A PIN created in Google Home or Home Assistant is a separate Matter credential, 4 to 8 digits, and it does not appear as an Aqara user. Fingerprints cannot be copied to the second or third lock.

## Fault isolation

Start with the lock that failed. Leave the working locks alone.

### Lock is silent, or Aqara Home returns device not found

Check the two cable plugs, battery seating, and the keypad light. Press **Set** and listen for a voice prompt. Scan the MagicPair code in Aqara Home, not the Matter code. Stay within about a meter. If the lock already has an admin and the app is asking to create a password, the earlier session may have saved a PIN that was never confirmed. A reset that asks for the admin PIN means that PIN exists. Do not factory-reset a lock that still opens the door unless the owner accepts losing users and every app binding.

### Lock works in Aqara Home, but Home Assistant or Google Home says unavailable

Aqara Home can still reach the lock over Bluetooth after Thread has dropped. Check the other locks first.

- If every lock is unavailable, check the Pi, IPv6, the Nest Hub Max units, and whether Home Assistant’s Matter Server is running.
- If only one lock is unavailable, compare its Matter info with a working lock. Both should say Thread, sleepy end device, and `Google-97F3`. A missing or different network name matters more than a stale IPv6 address on the page.
- Ping the device from the Matter page if that menu is present. A successful ping means the lock is reachable again. Control can return a little later, once the Matter session catches up.
- If it stays down, remove that lock’s battery for 30 seconds, reinstall it, and wait 2–3 minutes. This keeps users and pairings. Do not press **Reset**.
- If a battery pull does not restore it, restart the Nest Hub Max nearest that door and wait again.
- If the lock is online in Google Home and still unavailable in Home Assistant, restart the Matter Server. That briefly drops the other Matter devices and should keep their pairings.

On 2026-12-21 the back door recovered without a reset after it became pingable again. Control worked, with a 1–2 second delay.

### Lock drops again after it was stable

This is the 2026-12-24 case. Check **Settings → Devices & services → Thread**.

1. eero Thread should be off, so `eero-thread-0cf9` is not an active second network.
2. `Google-97F3` should be the preferred network, with credentials known to Home Assistant.
3. Each lock’s Matter info should still say `Google-97F3`.
4. The tablet’s Home Assistant app should have those Google Thread credentials. **Send credentials to Home Assistant** copies the tablet’s preferred network into Home Assistant. **Sync Thread credentials** under the companion app’s troubleshooting page copies Home Assistant’s preferred network back to the tablet. If those two disagree, the next add can join the wrong network even when the Thread page looks right.

Do not change the preferred network, delete a working lock, or reset Matter binding as the first response to one lock going unavailable. Those steps are for a lock that must be commissioned again.

### Google Home cannot find a lock that Home Assistant can share

Home Assistant generating a code only proves Home Assistant can reach the lock. Google Home still has to discover it. Use a fresh share, stand next to the lock and a Nest Hub Max, keep Bluetooth on, and stay on the main Wi-Fi rather than a guest network. Press **Set** if the first discovery fails. If the lock’s Matter info shows a network other than `Google-97F3`, Google Home is looking on the wrong Thread network.

### Door shows locked while it may be open

Trust the bolt state from Matter only as bolt state. Door open and closed is visible in Aqara Home over Bluetooth. As of the December 2026 check, that state was not exposed to Home Assistant or Google Home through Matter. A separate door sensor is the way to automate on door position until Aqara ships that attribute.

## Acceptance checks

Run these after any Thread change or lock recovery. Use the physical lock as well as the apps.

- [ ] Each lock speaks after **Set**, and the keypad lights.
- [ ] Aqara Home can connect over Bluetooth and shows battery and door state while the phone is at the door.
- [ ] Home Assistant shows each lock online, with battery and lock state, and lock/unlock works.
- [ ] Google Home shows each lock, and lock/unlock works.
- [ ] Each lock’s Matter info says network name `Google-97F3`.
- [ ] Home Assistant Thread page shows the Google network as preferred, and eero Thread is off.
- [ ] Manage fabrics on each shared lock lists Google LLC.
- [ ] A fingerprint or PIN enrolled on one lock is tested on that same lock. Do not assume it exists on the others.
- [ ] Front door and back door names in Home Assistant still match the physical doors.

If a check fails, stop at the first mismatch and use the fault isolation above. Record the lock name, the time, the Matter network name, whether Aqara Home still works over Bluetooth, and whether the other locks stayed online.

## Boundaries

The lock pairings, Thread credentials, admin PINs, and Google Home household live outside this repository. No AutoHotkey script in this repository operates these locks. Keep pairing codes, PINs, and unredacted logs out of this note.

Related household note: [Cync wireless switches, Google Home lights, and caregiver tablet](CYNC_GOOGLE_HOME_HANDOFF.md). That note is a separate lighting path. It does not control these locks.
