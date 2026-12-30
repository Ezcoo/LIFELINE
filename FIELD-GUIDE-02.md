# LIFELINE 0.2.3 | Stratis field guide

A vanilla Arma 3 co-op mission for 1–6 players. Host **LIFELINE 0.2.3 - Stratis** on LAN and select **Lead medic** or **Flight medic**. Earlier versions can stay installed.

## Check the patch

- **Radio.** Spawn a practice patient, perform a handoff, load, then unload. The AI should remain silent throughout. Normal player communications are unaffected.
- **Carry.** Use third person to check the shoulder position while turning and moving. Drop the patient and check normal movement returns. Drag uses the previous pose.
- **Sound.** Start **Practice cardiac arrest**. The patient should spawn silently. A patient who deteriorates into arrest later still triggers a single alert. Release **Charge defibrillator** halfway through the rising tone to cancel it. On a completed hold the two-tone beep repeats while the device is ready. Nearby players on foot or the occupants of the patient's vehicle hear it. Only the treating medic hears the heartbeat after success.
- **Reset.** Let the ready countdown run out once. After 20 seconds the beep stops and **Charge defibrillator** returns. Check that the charge count is unchanged. Recharge and select **Use charge**. The ready beep should stop and a confirmation beep should play. The patient clock continues throughout.
- **Tuning.** In `lifeline/fn_config.sqf`, adjust `LL_deviceVolume`, `LL_deviceRange` and `LL_pulseVolume`. Zero volume mutes that category. The carry anchor and rotation are `LL_carryOffset` and `LL_carryYaw`. Rebuild after edits.

The PBO includes five mono Ogg Vorbis clips. The 20-second ready sound uses the original recording at its original speed, alternating about every 260 ms. No engine loop is needed. The short alert is separate. The original WAVs in `Rsc/sfx/` are outside the mission directory.

| Clip | Source | Interval or duration in seconds |
| --- | --- | --- |
| `alert.ogg` | Defibrillator_S08ER.77.wav | 5.389–6.427 |
| `ready.ogg` | Defibrillator_S08ER.77.wav | 5.389–7.469 repeated to 20 seconds |
| `charge.ogg` | `Defibrillator_S08ER.77.wav` | 0–5.32 |
| `confirm.ogg` | `Defibrillator_S08ER.71.wav` | 0–0.54 |
| `pulse.ogg` | `Heartbeat_ZA02.337.wav` | 1.24–4.59 |

## Try a complete evacuation

1. Scroll to **Spawn practice casualty** at the orange cones. Aim at the patient and hold **Examine patient**. The first regular case after a fresh start has bleeding. Control it with one First Aid Kit.
2. Hold **Prepare MEDEVAC**. It costs one of the team's 12 tickets. A human patient returns to base and leaves an AI patient. The training casualty uses the same server case and ticket rules.
3. Try **Drag patient** or **Carry patient**. Move a few metres, leaving room on your right. Scroll to **Put down patient** before giving care, loading or admitting. Movement works on converted AI only. If you enter a vehicle mid-carry or mid-drag, the patient is left at your last on-foot location. Dismount and use Load to seat them.
4. Park the HEMTT within 12 metres of both you and the casualty. Hold **Load into nearest vehicle**. Move other vehicles away if you want to test the Ghost Hawk instead.
5. Drive about 410 metres north-northeast along the runway to the square H inside the green circle. Park, get out, scroll to **Unload**, then aim at the patient and hold **Admit to hospital**. A stable, living patient restores one ticket. A lost patient costs no additional ticket.
6. Drive back with the truck for another run. **Return to pickup** only moves the player.

## Try an emergency

Choose **Practice cardiac arrest** at the cones for a timed scenario. The simulated patient starts with 60 seconds. Use **Perform CPR**, **Examine patient**, then **Control bleeding**. Hold **Charge defibrillator** for six seconds. When the board reads **READY**, the same medic must select **Use charge** before either countdown expires. Look for **STABLE** and proceed with evacuation. These are game rules for this mission.

| Game condition | Available action | Resource or outcome |
| --- | --- | --- |
| Unexamined | Examine patient | Anyone can reveal injuries to the team |
| Bleeding | Control bleeding | 1 vanilla First Aid Kit |
| Airway problem | Support airway | Medic, 1 virtual airway kit |
| Both injuries | Treat each in either order | First completed treatment adds 30 seconds outside arrest |
| Cardiac arrest | Perform CPR | Anyone, once per arrest, adds 45 seconds |
| Arrest after CPR and all injury care | Charge defibrillator | Medic, 20-second ready window |
| Device ready | Use charge | Charging medic, 1 virtual charge on success |
| Stable | Admit after evacuation, or return a human to duty in the field | 600 seconds of support |

Regular practice cases rotate through bleeding, airway problems and both injuries by case number. Their starting windows are 150, 120 and 90 seconds respectively. The emergency drill also advances the case number. If a window expires, the patient enters arrest. Missing the arrest deadline or taking lethal damage ends the case. Handoff and loading never reset the clock.

## Two-player test

Have a rifleman scroll to **Simulate my wound** for a combined injury. Examine them and control bleeding, then hand off before finishing treatment. The rifleman can use **Return to pickup** from base to come back as the driver. Load the AI and board as a passenger. Use the scroll menu to find **Support airway** for the same case number during the drive. The driver or pilot must stop on the ground to give care. If an action is hard to find, unload the patient and continue beside them.

Check the **Case board** for time and supplies. A medic starts each life with three airway kits and two resuscitation charges. Stand within five metres of a supply box at pickup or base and select **Refill medic supplies**. Take vanilla First Aid Kits from the inventory separately.

## Mission files and testing

- The host needs `LIFELINE_023.Stratis.pbo` in the game's `MPMissions` directory. No addons are required.
- The editable mission is in `LIFELINE_023.Stratis/`. Change balance in `lifeline/fn_config.sqf`. The available actions are in `fn_options.sqf`, the server treatment logic is in `fn_care.sqf` and manual movement is in `fn_movePatient.sqf`.
- Build the PBO with `node tools/pack.cjs 023`. Only the build step needs Node.js. The v0.1 command and files are separate.
- For developer tests only, append `tools/smoke023.sqf` to `initServer.sqf` in a disposable copy. Follow the dedicated-server procedure in the README. The smoke test spawns AI, moves vehicles and consumes tickets. It is excluded from the playable PBO.
- The v0.2.3 smoke test checks boarding while dragging and carrying, the original deadline, patient release and subsequent loading. It cannot verify player input, first-person animation alignment, joins during a case or the live player handoff. Test these with a second player. The mission is intended for trusted co-op groups.
