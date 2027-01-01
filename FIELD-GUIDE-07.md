# LIFELINE 0.7 | Advanced physiology and diagnostics

Host **LIFELINE 0.7 - Stratis** and pick a medic. At the cones, spawn a practice casualty and open **Patient chart**. Try **Scope** before connecting any equipment, then examine the patient and connect the monitor. Open **Trends** to follow changes during evacuation.

## Stethoscope

Select a chest marker or its numbered button. The patient faces you. Compare upper and lower sites on both sides, then listen over the heart. The sounds are private to the listener. Changing sites, leaving the page or losing contact ends playback. Wait for **LISTENING** before interpreting silence. The usual monitor tones remain audible.

A chest injury can reduce sound on one side. Airway restriction, lung load, fatigue and assisted breaths change the mix. A quiet chest alone does not identify a particular injury. An electrical trace without a pulse produces no heartbeat in the scope.

## Reading the trends

Choose 5, 10 or 15 minutes. The right edge is the latest server response. Rows show pulse, oxygen saturation, systolic pressure and respiratory rate. The chart keeps one observation per five-second interval. Vertical bars span the retained measurements in a display column. Blank columns are gaps. The cuff contributes at its own measurement time only. Gold lines and the age list show up to 48 completed procedures. Hover over a long entry for its full label.

Try a physical exam without a monitor, wait 20 seconds, then connect it. Compare the gap to the regular samples and run a cuff cycle. Have a second medic perform a procedure while you watch the graph. The view refreshes about every four seconds.

## Changes over time

Simulated compensation can mask worsening circulation. Brain, heart and tissue oxygen debt accumulate and clear at different rates. Watch for changing responsiveness and skin findings on repeat exams, irregular rates with AF and broad beats with PVC. Both rhythms can have a pulse. After circulation returns, pressure and rhythm can remain unstable for up to two minutes from the recovery effect alone. Underlying problems can persist longer. The server keeps the injury model private.

## Medications and fluids

Select **Meds** to review treatment. Anyone can observe the panel. Medics operate it.

The medications have real names. All levels, interactions, timing and response curves are simplified game rules, unsuitable for clinical training.

## Cardiac balance

A fresh patient now needs sustained stress to develop VT or lose their pulse. Extreme readings accelerate deterioration but no longer cause instant collapse. The arrest drill still begins in VF.

An untreated arrest now leaves roughly three to four minutes of simulated survival. The final third is asystole. CPR slows reserve loss during its support window. On return of circulation, the model clears accumulated rhythm strain and restores some reserve. Injuries still need attention and a patient can relapse.

These timings describe game progression, not survival from new hits, vehicle destruction or failed interventions. There is no visible death countdown. Read the monitor and reassess the patient as before.

Mission authors can adjust `LL_vtBuildTime`, `LL_collapseTime` and `LL_arrestTime` in `lifeline/fn_config.sqf`. Larger values give more time. The defaults are 60, 100 and 180 seconds under maximum stress. `LL_cprDrain` is the fraction of the normal drain that continues during CPR support.

## Medical guide and feedback

Open **Medical guide** from the scroll menu without a patient, or select **Guide** while treating someone. Choose a topic or use Prev and Next. The guide remembers the last topic for this session. The case and current procedure continue while you read. Select a chart tab to return to care.

Stationary responders on foot use vanilla treatment animations. Crouched and standing responders kneel. Prone responders use a prone action. Seated crew, movement, triage tags and short device controls skip the animation. Long procedures can outlast the animation. Follow the green progress bar to confirm completion.

A nearby Velcro sound marks a completed pressure dressing or a tourniquet being fitted or removed. The cuff volume has been lowered independently. In `lifeline/fn_config.sqf`, use `LL_cuffVolume` and `LL_velcroVolume` for the effects and `LL_medicAnimations` to toggle responder animations.

## Procedure progress, cuff audio and dispatch

The green strip along the bottom of the chart tracks the current timed procedure. Switching tabs preserves it. Close the chart and the strip moves to the HUD with the procedure name and percentage. An interruption clears it. Infusions have their own gauge after the bag is mounted.

On **Monitor**, select **Cycle BP** to run the full 11.78-second cuff recording. The last pressure stays visible in the chart until the cycle finishes. An automatic measurement starts inflating about 18 seconds after the last reading, so the next pressure arrives at about 30 seconds. Connecting the monitor and physical exams still give an initial spot reading. **Mute** silences cuff audio along with monitor tones. Nearby observers and occupants of the same vehicle hear the current cycle.

**Ctrl + Shift + D** opens dispatch with an embedded map. Select a request and vehicle to frame the route. Blue shows the vehicle leg. Green connects the patient to the hospital. The lines show direction, not a road route. Pan and zoom without leaving dispatch. **Locate case** still opens the full map.

## Reading the panel

The header shows the latest sampled pulse, oxygen and respiration with a separate age for blood pressure. Return to **Chart** for the team log and the last examined pain response. Re-examine to refresh it. An unresponsive patient's pain response reads *Unclear*.

Select a medication on the left and press **Give** to start a four-second action. Switching tabs keeps the procedure running. **Interrupt** cancels an unfinished procedure. Each completed action adds 100 simulated units to the pending amount.

- **Pending** shows what has yet to take effect. Poor circulation delays uptake.
- **Active** shows current simulated exposure. Bars fill at 150 units. The number continues beyond the scale. Cold or poor circulation slows clearance.
- **Interactions** shows overlapping active pairs. The banner is informational. It neither blocks an action nor prescribes the next one.

| Medication | Gameplay effect |
| --- | --- |
| [Morphine](https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=69a0d5be-3211-4b7f-962b-e9d9a507321f) | Reduces simulated pain over time and slows breathing. |
| [Midazolam](https://www.dailymed.nlm.nih.gov/dailymed/fda/fdaDrugXsl.cfm?setid=3c2fd6ee-4ede-4ee4-8c05-34c93598f381&type=display) | Reduces responsiveness. Overlap with morphine adds to the breathing penalty. |
| [Norepinephrine](https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=5fbd0e3b-703b-412e-8b71-bd0a0dbf4500) | Raises simulated pressure and can add rhythm strain. |
| [Doxapram](https://dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=b8eb330a-a75b-46cb-b694-5be9327ed2eb) | Increases respiratory drive in the model. |
| [Amiodarone](https://www.dailymed.nlm.nih.gov/dailymed/drugInfo.cfm?setid=0c9ee15a-5741-4aaa-8d80-c7bd2e45822e) | Reduces simulated rhythm strain, heart rate and pressure. |

The links identify each medication. The table describes the game model only.

## Equipment in the world

Connect a monitor or begin charging to deploy a combined monitor and defibrillator beside the patient. The device stays with the case after a shock or a charge timeout. An exam or hands-on care opens a first-aid kit. A dressing adds a bandage roll, warming adds a heat pack, and an injection leaves a prop for 25 seconds. A blood bag stays visible while connected, including when paused.

During drag or carry, the rescuer wears the equipment at the hips. In a vehicle, the defibrillator rides on the patient's lap. When no defibrillator is deployed, the closed kit occupies that spot instead. Smaller items are packed away in transit. Use **Put down patient** to release a dragged or carried patient directly into the unconscious ground pose. The equipment is laid out again after release or unloading.

These props are visual only. They consume no inventory or passenger slots. Each client recreates them from the active case within 100 metres, including on late join. They clear on case closure. Set LL_gearRange in lifeline/fn_config.sqf to change the distance or use 0 to disable the display.

## Loading a patient

After **Prepare MEDEVAC**, aim at the patient and hold **Load patient (assigned or nearest)** when you and the patient are within 12 metres of a parked vehicle. Otherwise drag or carry closer and load from the scroll menu. An assigned vehicle takes priority. Without an assignment the nearest suitable transport with an available cargo seat is used. If loading fails you keep hold of the patient. Boarding yourself still sets the patient down outside.

At the field hospital, park within the green circle and select **Admit [patient] from vehicle**. A medic can do this aboard or on foot within 12 m of the vehicle. Each admission requires a pulse and an open bed. If either is missing, keep treating aboard. Unloading and admitting on foot remains available.

Each loaded patient holds a specific cargo seat until admitted, unloaded or lost. Use **Unload** beside the parked transport to free the seat. Dispatch reservations still apply to waiting patients. The Laws of War ambulance van uses only its two stretchers. If both are occupied, free a stretcher or bring another transport. Other vehicles use regular cargo seats. The HEMTT has 15 of these. Its two firing positions remain available to other passengers.

## Device sounds

The defibrillator uses its original rising charge sound and two-tone ready signal. Routine pulse beeps follow the measured rate, with pitch varying by oxygen saturation and the high-rate or low-oxygen alert state.

## Visual alerts

Monitor and Defib readings use shadow-free text. On **Monitor**, yellow flashes once per second for warnings. Red flashes 1.5 times per second for critical readings. The values stay visible through both phases. Every affected reading flashes at once, even when audio is muted. The header shows the highest priority alert.

Pulse and ECG rate share the rate alert while a pulse is present. If the pulse disappears, the rhythm and pulse line flashes red on **Monitor** and **Defib**. The electrical rate stays separate, so you can still see electrical activity during PEA. Oxygen saturation, respiratory rate and BP have their own highlights. The last BP stays visible beside the countdown while the cuff cycles. Stale BP readings lose their highlight.

## Monitor audio

The button beside **Cycle BP** shows your current mode. Click to cycle. Each player controls their own mix for the session.

| Mode | Routine pulse | Warnings and no-pulse alarm |
| --- | --- | --- |
| AUTO (default) | On every tab of the patient chart you have open | All nearby connected monitors |
| ALL | All nearby connected monitors, even with the chart closed | Same as AUTO |
| MUTE | Silent | Silent, including the cuff |

Listen for two repetitions for a warning (0.96 seconds) or three slightly higher repetitions for a critical alert (1.44 seconds, 1.53 for BP). Open **Monitor** for the highest-priority reading. The in-game **Monitor alerts** guide explains the sounds.

| Measurement | Sound |
| --- | --- |
| Pulse or VT | Paired short taps |
| SpO2 | Two short high beeps followed by a longer low beep |
| Respiratory rate | One longer low beep followed by a short one |
| Systolic BP | Low sustained beep |

Each measurement runs its own timer. Warnings are due every 10 seconds, critical alerts every 4 seconds. Alerts across nearby patients take turns, starting with the earliest deadline. The usual 0.24-second gap shrinks as the queue fills. If the clips cannot fit back-to-back inside a repeat window, they overlap. For example, two simultaneous critical alerts fit in four seconds, while three require overlap. A severity change replaces only that measurement’s current sound and starts its new timer. A return to normal, loss of signal or local mute removes the relevant alerts. Loss of pulse replaces that patient's warnings with the continuous alarm. Other patients' warnings, routine beats and defibrillator cues remain independent.

Adjust LL_warningVolume and LL_criticalVolume in fn_config.sqf. The eight mono recordings are included in the mission. The optional offline generator in tools/alerts0613.cs builds the oxygen alerts using the local Audacity sndfile library. BP uses the updated recordings from the project folder.

These thresholds belong to the game simulation.

| Reading | Warning | Critical |
| --- | --- | --- |
| Pulse | Below 50 or above 140 | Below 40, above 165 or pulsed VT |
| SpO2 | Below 92 | Below 85 |
| Respiratory rate | Below 10 or above 32 | Below 6 |
| Systolic BP | Below 90 | Below 70 |

BP uses the displayed cuff value for up to 35 seconds at the default settings. A new measurement refreshes it. Warnings use threshold crossings and sustained abnormal values. They do not predict future readings.

## No-pulse alarm

Use **Practice cardiac arrest** and select **Monitor → Connect**. A continuous tone replaces the regular pulse beep when the monitor reads zero pulse. This includes VF, PEA and asystole. Electrical activity and compression motion do not count as a pulse. A pulsed rhythm, including simulated VT with a pulse, keeps its normal beat cadence.

Warning tones come from the patient, even with everyone's chart closed. Warnings, critical alerts and continuous no-pulse alarms carry up to 72 metres. Routine pulse beeps carry up to 36 metres, the cuff and Velcro up to 18 metres, and defibrillator cues including the recovery pulse up to 42 metres. Once loaded, only people aboard the same vehicle hear that patient's sounds. **Mute** silences your own monitor and cuff audio. Other listeners, Velcro and defibrillator cues are unaffected.

Each alarm stops when its patient regains a pulse, goes out of range, loses telemetry for six seconds or closes. In fn_config.sqf, LL_sfxGain multiplies every effect volume by 1.5 and LL_sfxDistance multiplies each world range by 3. LL_warningRange controls the extended alert radius. Set it to LL_monitorRange to restore the v0.6.9 range.

To test with a teammate, choose ALL, connect a monitor and close both charts. Have the second player start at 12 metres during a cuff cycle, move to 22 metres, then continue to 40 metres and return. Check that the cuff fades first and the pulse resumes without reopening the chart. Load the patient and compare the sound inside and outside the vehicle.

## Infusion controls

Choose **Crystalloid**, **Blood** or **Plasma** to mount one bag on the patient. The shared line starts at normal speed. Its gauge shows remaining contents, estimated time to empty and current flow. Use **Pause**, **Slow**, **Normal** or **Fast** to control it. **Discard** removes the remainder without refunding it. **Interrupt** only stops the current procedure. A mounted bag continues running until paused, discarded or empty.

The totals labelled **C**, **B** and **P** count delivered game units for each product. Crystalloid adds less retained volume and more dilution. Blood reduces accumulated dilution. Plasma has an intermediate balance. Excess volume can impair breathing. A full reservoir does not tell you how much the patient needs.

The patient's line, pending and active levels, and delivery totals persist through handoff and vehicle transfers. Supplies are unlimited by default. Each IV bag still empties and the defibrillator still needs charging before each shock. In finite mode, refill your stock at a supply crate and carry First Aid Kits for dressings. Field treatment ends on hospital admission. See the [mission guide](README.md#play-your-first-evacuation) for dispatch and hospital controls.

## Quick playtest

1. Compare a patient before an intervention, during uptake and after a repeat exam. Watch for changes in breathing and pressure as effects overlap.
2. Pause a bag, switch tabs and return. Confirm the level is unchanged. Resume, prepare evacuation and check the same bag in the vehicle as a passenger.
3. With a teammate, watch the same patient and try simultaneous bag changes. Only one line operation can run at a time.
4. On **Monitor**, compare each beep to the blue pulse peak. Switch to AUTO and check that the pulse continues on Body and Meds, then goes quiet when you close the chart. Measurement warnings can still sound. Electrical activity or CPR motion alone does not produce pulse beeps. Muting the monitor leaves the defibrillator ready tone independent.

## Mission authors

Build with `node tools/pack.cjs 07`. Install `LIFELINE_07.Stratis.pbo` in Arma 3's `MPMissions`. Keep `tools/smoke07.sqf` outside the release. Tune stock, uptake, clearance, bag capacity and flow in `lifeline/fn_config.sqf`. The simulation runs in `fn_kinetics.sqf` and `fn_step.sqf`. The panel is in `fn_pharmacy.sqf`. The diagnostic pages use fn_diagnostics.sqf, fn_plot.sqf and fn_acoustic.sqf. The three original stethoscope effects are bundled. The optional offline generator tools/scope07.cs uses the Windows Audacity sndfile library and is unnecessary for play.

## Responsiveness during arrest

If you have already examined a patient, cardiac arrest immediately changes the chart to **Unresponsive**, **No rise** and **Pain response / None**. The previous exam time stays visible. Repeat the physical exam after circulation returns to reassess the patient.
