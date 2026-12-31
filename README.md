# LIFELINE

**LIFELINE 0.7 - Stratis** adds advanced physiology, trends and stethoscope examinations. See the [field guide](FIELD-GUIDE-07.md). Build with `node tools/pack.cjs 07`.

**LIFELINE 0.6.16 - Stratis** keeps patients down after drag or carry release. See the [field guide](FIELD-GUIDE-0616.md). Build with `node tools/pack.cjs 0616`.

**LIFELINE 0.6.15 - Stratis** adds visible medical equipment that travels with each patient. See the [field guide](FIELD-GUIDE-0615.md). Build with `node tools/pack.cjs 0615`.

**LIFELINE 0.6.14 - Stratis** adds direct loading from drag or carry and protects occupied patient seats. See the [field guide](FIELD-GUIDE-0614.md). Build with `node tools/pack.cjs 0614`.

**LIFELINE 0.6.13 - Stratis** gives SpO2 warnings two short high beeps and a longer low beep. See the [field guide](FIELD-GUIDE-0613.md). Build with `node tools/pack.cjs 0613`.

**LIFELINE 0.6.12 - Stratis** removes text shadows from the monitor and defibrillator displays. See the [field guide](FIELD-GUIDE-0612.md). Build with `node tools/pack.cjs 0612`.

**LIFELINE 0.6.11 - Stratis** lets monitor warnings overlap across measurements and patients. See the [field guide](FIELD-GUIDE-0611.md). Build with `node tools/pack.cjs 0611`.

**LIFELINE 0.6.10 - Stratis** extends monitor warnings and the no-pulse alarm to 72 metres. Routine pulse beeps retain their variable pitch and 36-metre range. The original defibrillator charging sound is unchanged. See the [field guide](FIELD-GUIDE-0610.md). Build with `node tools/pack.cjs 0610`.

**LIFELINE 0.6.9 - Stratis** replaces oxygen and breathing sweeps with fixed-pitch beep patterns. See the [field guide](FIELD-GUIDE-069.md). Build with `node tools/pack.cjs 069`.

**LIFELINE 0.6.8 - Stratis** raises sound effect volumes by 50% and triples their ranges. See the [field guide](FIELD-GUIDE-068.md). Build with `node tools/pack.cjs 068`.

**LIFELINE 0.6.7 - Stratis** adds flashing severity colors to individual vital signs. See the [field guide](FIELD-GUIDE-067.md). Build with `node tools/pack.cjs 067`.

**LIFELINE 0.6.6 - Stratis** adds staggered measurement-specific monitor alerts. See the [field guide](FIELD-GUIDE-066.md). Build with `node tools/pack.cjs 066`.

**LIFELINE 0.6.5 - Stratis** adds automatic pulse audio and deterioration warnings. See the [field guide](FIELD-GUIDE-065.md). Build with `node tools/pack.cjs 065`.

**LIFELINE 0.6.4 - Stratis** adds positional monitor, cuff and recovery audio. See the [field guide](FIELD-GUIDE-064.md). Build with `node tools/pack.cjs 064`.

**LIFELINE 0.6.3 - Stratis** slows dangerous rhythm changes and extends survival after cardiac arrest. See the [field guide](FIELD-GUIDE-063.md). Build with `node tools/pack.cjs 063`.

**LIFELINE 0.6.2 - Stratis** adds a built-in medical guide, responder animations, Velcro effects and a quieter cuff. See the [field guide](FIELD-GUIDE-062.md). Build with `node tools/pack.cjs 062`.

**LIFELINE 0.6.1 - Stratis** adds a procedure progress bar, live dispatch map and cuff audio. See the [updated guide](FIELD-GUIDE-061.md). Build with `node tools/pack.cjs 061`.

**LIFELINE 0.6 - Stratis** adds a Meds panel, five real medication names with simulated effects, shared infusion controls and a continuous no-pulse alarm. See the [v0.6 guide](FIELD-GUIDE-06.md). Build with `node tools/pack.cjs 06` and install `LIFELINE_06.Stratis.pbo` in Arma 3's `MPMissions` folder.

## Earlier versions

**LIFELINE 0.5 - Stratis** adds an interactive body map, live monitor and defibrillator tabs. Start with the [field instruments guide](FIELD-GUIDE-05.md). Build with `node tools/pack.cjs 05` and install `LIFELINE_05.Stratis.pbo` in Arma 3's `MPMissions` folder.

**LIFELINE 0.4 - Stratis** introduces a shared patient chart, hidden injuries, evolving vitals, manual triage and training debriefs. See the [v0.4 field guide](FIELD-GUIDE-04.md). Build with `node tools/pack.cjs 04` and install `LIFELINE_04.Stratis.pbo` in Arma 3's `MPMissions` folder. This is a fictional simulation for gameplay.

Choose **LIFELINE 0.3 - Stratis** for the vanilla MEDEVAC dispatch drill. Open dispatch with **Ctrl + Shift + D** or the scroll menu. Follow the [v0.3 field guide](FIELD-GUIDE-03.md) for transport assignments, bed capacity and testing. Build with `node tools/pack.cjs 03`. Copy `LIFELINE_03.Stratis.pbo` into Arma 3's `MPMissions` folder.

The [v0.2 field guide](FIELD-GUIDE-02.md) covers medical controls and the previous drill. Build v0.2.3 with `node tools/pack.cjs 023`. Earlier builds remain available as `022`, `021`, `02` and `01`. The default is still v0.1.

## Original v0.1 mission

Vanilla Arma 3 multiplayer training mission for one to six BLUFOR players. The mission includes all scripts. No addons, DLC vehicles or external runtime are required. The drill repeats until the host ends the mission.

## Play on Stratis

1. Put `LIFELINE_01.Stratis.pbo` in the game's `MPMissions` directory. Only the host or server needs the file.
2. Start Arma 3 with no mods. Choose **Multiplayer → Server Browser → Host Server**, select LAN for a private test, and choose **Stratis → LIFELINE 0.1 - Stratis**. Look for LIFELINE if the menu shows the file name.
3. Pick **Lead medic** or **Flight medic**. The other four roles are two riflemen, a driver and a pilot. Start the mission and open the map briefing for the short guide.

## First run, one medic

| Step | What to do | Expected result |
| --- | --- | --- |
| 1 | At the orange cones, open the scroll menu and choose **Spawn practice casualty**. | An incapacitated training soldier appears. The clock starts at 150 seconds. |
| 2 | Get within a few metres, aim at the patient, select **Stabilize**, then hold the displayed action key. | One First Aid Kit is spent. The survival window becomes 600 seconds. |
| 3 | Hold **Prepare MEDEVAC**. Aim at the replacement once it settles. | The original case number and deadline stay the same. Tickets go from 12 to 11. |
| 4 | Hold **Load into nearest vehicle** and wait for confirmation. | The nearby HEMTT takes the patient in a cargo seat. |
| 5 | Drive north-northeast along the runway about 410 m to the **square H** between the medical buildings. | The green map circle is the 25 m admission area. |
| 6 | Park, get out, stand with open space on your right and use the scroll menu to **Unload**. | The patient appears on your right. Check that the patient is inside the circle. |
| 7 | As a medic, aim at the patient and hold **Admit to hospital**. | The AI is removed, recovered count increases by one and the ticket balance returns to 12. |

Use **Case board** to see all active patients and the ticket count. **Return to pickup** is a training shortcut for people on foot at base. To repeat with the same truck, drive it back instead. Supply boxes at both sites hold spare First Aid Kits.

For an air run, move the truck away and park the Ghost Hawk near the cones first. The nearest eligible vehicle with free cargo wins. Both the patient and the person loading must be within 12 m of its centre. Bring transports to the patient. There is no drag or carry action in v0.1.

## Test with another player

- Have a rifleman stand near the truck and select **Simulate my wound**. This option only appears with multiple players. A serious hit to a player on foot can also trigger a case. Use the menu for repeatable tests.
- Anyone with a First Aid Kit can stabilize. A medic can then choose **Return to duty** for an on-site recovery at no cost, or **Prepare MEDEVAC** to send the player to base and leave the AI. The latter also works before stabilization. A player at base can use **Return to pickup** while the AI is still in transit.
- For a failure test, convert an untreated casualty and let the original deadline expire. Confirm the loss counter increases and the spent ticket stays spent. No admission is possible in a vehicle or without treatment.
- Check simultaneous medic attempts, joining mid-case, a real player death and respawn, and the final ticket with a second client. The training AI cannot verify those paths.

## What v0.1 simulates

A case has a server deadline, a treated flag and one handoff. A First Aid Kit buys time once. This is a timed survival model. Bleeding does not change hit-point values every second. Further damage can still kill a patient. Hospital admission completes the case immediately.

The AI is an unarmed stand-in with a matching uniform when available. The returning player keeps their equipment and wakes at base after a screen fade. Conversion spends one WEST ticket manually. A successful admission refunds one. Ordinary deaths use Arma's Tickets respawn template. At zero tickets, no new handoff is allowed. Restart the drill if nobody is left to recover a ticket.

Arma can reject a ragdoll when loading cargo. The server seats a fresh AI before incapacitating it and only swaps bodies after confirming the seat. The case retains its ID, deadline, treatment, name, ticket history and aggregate AI damage. Scripts integrating with LIFELINE should track the case ID instead of storing an AI object reference.

## Modify or reuse

The source is in `LIFELINE_01.Stratis/`. The SQM is a classic text mission. Import a copy into Eden to edit the playable slots. The runway objects are generated at runtime. Test in hosted multiplayer, not an ordinary single-player preview.

- **lifeline/fn_config.sqf** sets the coordinates, timers, damage threshold and ticket pool. Set `LL_drill = false` to remove practice actions, bonus kits and the return shortcut.
- **lifeline/fn_layout.sqf** creates markers, facilities, supply boxes and vehicles. Replace it for another terrain and keep a valid `respawn_west` marker.
- **lifeline/fn_server.sqf**, **fn_handle.sqf** and **fn_update.sqf** manage the server ledger. **fn_request.sqf** checks the requesting player's network owner. **fn_publish.sqf** distributes case snapshots.
- **lifeline/fn_client.sqf**, **fn_bind.sqf**, **fn_actions.sqf**, **fn_transport.sqf** and **fn_effect.sqf** handle local actions, player damage and effects.
- For another mission, merge the two init hooks and the definitions in `description.ext`. Keep vanilla Revive disabled. Merge existing remote execution allowlists carefully. Use one WEST ticket pool and avoid competing damage handlers. The sample targets trusted co-op groups, with client-reported hits and client-side hold durations.

### Rebuild

With Node.js 18+ run `node tools/pack.cjs` from this folder. It packs the SQM, EXT, SQF and HPP files, reads them back and checks the archive against the originals. Copy the new PBO into MPMissions while the mission is stopped. Node is only a build tool. Eden's multiplayer export is another option.

### Dedicated-server check

`tools/smoke.sqf` is a development test. In a disposable copy append it to `initServer.sqf`, pack the copy, and run it alone on an empty local server with persistent mode and `-autoInit`. It spawns an AI test medic, calls server handlers directly, moves vehicles and consumes tickets. Look for `LLTEST` in the RPT. Expect six slots, truck load and unload, a single refund, expiry, helicopter loading, and a final ledger of one saved, two lost and ten tickets. Never append this test to the copy used for play.

In the local Arma 3 2.22 tests the dedicated server printed an early `a3_characters_f` warning before mission initialization and then started the Stratis mission. Check for `LIFELINE server ready` after the mission starts. These tests cover server logic only. Client input, loadouts, networking with real players and the respawn UI require a multiplayer playtest.
