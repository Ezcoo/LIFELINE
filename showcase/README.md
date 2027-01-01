# LIFELINE | First Response

A standalone Altis showcase for one to six players. [Playable PBO](../LIFELINE_Showcase.Altis.pbo) · [Workshop description](WORKSHOP.txt) · [Preview artwork](../artwork/LIFELINE-512.png) · [Programmer guide](../README.md#programmer-guide)

## Host a session

Put the PBO in the host's `MPMissions` folder. Choose **Altis → LIFELINE | First Response** in multiplayer. For a dedicated host the template is `LIFELINE_Showcase.Altis`. All six slots are medics. Start alone or bring a crew. No community mods are required.

After the mission loads, choose **Military** or **Civilian** and select **Guided Training** or **Live Dispatch**. Press **Confirm selection**. The first valid confirmation sets the team and mode for everyone. Late joiners start with the same team. Restart the mission to change routes. Replaying the three calls keeps your current route.

| Team | Route | Requirements |
| --- | --- | --- |
| Military | Drive northeast along the Altis Airport runway or fly to the field hospital. The fleet includes a HEMTT, Ghost Hawk and Hunter. | Base game |
| Civilian | Follow the green line on the map from the pickup in Kavala. Enter Kavala Hospital from the west and park in the courtyard at grid 037129. | Laws of War DLC for the ambulance and paramedic outfit |

## Live Dispatch

Start at the hospital. After 12 seconds Operations marks the first patient on the map and files a request in MEDEVAC dispatch. Respond to five calls at different sites. Each shift shuffles the locations and injury profiles independently. The simulation runs while you drive. Split the work or handle the shift alone. Vehicle assignment is optional.

Examine the patient. The dispatch strip checks eight continuous seconds of circulation, controlled external bleeding, simulated SpO2 of at least 90 and systolic pressure of at least 80. Deterioration resets the clock before handoff. Choose your own treatments. Once clear, hold **Prepare MEDEVAC** and evacuate. Keep treating aboard as needed. These are fictional game rules.

Use **Load patient** directly within 12 metres of a parked transport. The ambulance uses its two stretchers, leaving the other seats for crew. Admit inside the green circle. A patient scores only when the bed clears. Losses advance the shift too. You have 20 seconds between calls. Treatment supplies are unlimited by default. If finite supplies are enabled, restock at the hospital crate. The crew and primary transport retain damage protection. After the fifth result, select **Start new shift** to reset the score and replenish missing tickets.

## Guided Training

A single soft note announces a new objective. A rising double tone confirms completion. Hide the instructor to silence both cues. These cues play locally and remain separate from the patient's monitor.

At the orange cones select **Start guided call**. The instructor shows the next objective and confirms each completed step. Hover over the chart's instruction strip for details. The scroll menu can hide and restore the instructor.

| Call | Field objectives | Care during transport |
| --- | --- | --- |
| First pickup · introductory | Examine, connect the monitor, treat the bleeding limb, recheck and tag | Complete a manual cuff cycle |
| Uneven breathing · intermediate | Compare both sides with the scope, treat the chest, support breathing, observe IV flow, medication uptake and trends | Renew breathing support |
| No pulse · advanced | Coordinate CPR and the defibrillator, restore circulation, examine, control bleeding, warm, tag and review trends | Repeat the physical exam |

Every call includes dispatch, a transport assignment, AI handoff, loading, travel, admission and a returned ticket. Load directly within 12 metres or drag or carry closer. After travelling at least 50 metres from pickup, select **Treat aboard**. Solo drivers must stop on the ground and stay seated. Passengers can work while moving. The hospital is the green circle on the map. Park inside it. Select **Admit [patient] from vehicle** while seated or beside the vehicle. You can still unload and admit on foot.

**Try two medics on one casualty.** Start an exam and a monitor connection together. On the final call one person can charge while another performs CPR. The charging player must deliver the shock. The instructor acknowledges overlapping procedures. Only one person can change the IV line at a time.

The team shares its current call and confirmations, including for late joiners. After a successful call, wait for the recovery notice and use **Return to pickup**. A loss repeats the current call. To abandon a stuck attempt, dismount and select **Restart call** twice within six seconds. This resets the attempt for the whole team. Starting again after the third pass replays the course. Progress lasts for the mission session.

### Training adjustments

Players are protected from damage and the scripted casualty starts as AI. Field physiology runs during the lesson. The showcase shortens bed recovery to 15 seconds, restores any finite training supplies and replenishes missing tickets between attempts. Leave the vehicle empty after handover so it can return to pickup. First Aid Kits are available at the supply crates. Treatment choices and timing are fictional game mechanics.

## Integrate LIFELINE in another mission

Start from [the regular mission](../LIFELINE_07.Stratis/). It handles live player casualties and retains normal ticket costs. Keep this showcase's instructor, training protections and scripted profiles out of your operation.

1. Copy the base mission's `lifeline/`, `sfx/` and `body.jpg` into a working copy of the destination mission. Keep the destination's terrain and playable units.
2. Merge the dialogs, LL function registrations including preInit, and remote execution whitelist from [description.ext](../LIFELINE_07.Stratis/description.ext). Reconcile the mission's revive, ticket, side and respawn settings. The sample assumes WEST.
3. Call `[] call LL_fnc_server;` from `initServer.sqf` and `[] spawn LL_fnc_client;` from `initPlayerLocal.sqf` once. Preserve your existing initialization.
4. Set `LL_drill = false` in the base configuration. Change pickup, hospital and respawn coordinates. Adapt `fn_layout.sqf` including its hard-coded props, supply depots, markers and fleet. Provide playable medics and cargo seats.
5. On a private server, test a real player handoff, simultaneous procedures, en route treatment, admission, recovery and a late join. Check for conflicts with existing damage handlers.

## Build and publish

Run `node tools/pack.cjs showcase` from the repository root. The command prints a fresh standalone Eden source path under `work/` and writes the PBO in the repository root. The existing `node tools/pack.cjs` command still builds the base mission.

[tools/showcase.cjs](../tools/showcase.cjs) copies the base mission, registers these lesson functions and inserts server hooks in the copy. It stops if an expected hook disappears. Change the lesson files here and rebuild. Edits to generated copies do not flow back.

[fn_picker.sqf](fn_picker.sqf) displays both choices of team and mode locally. The server verifies the sender and accepts one selection in [fn_choose.sqf](fn_choose.sqf) before starting case processing. [fn_route.sqf](fn_route.sqf) supplies shared coordinates. [fn_altisLayout.sqf](fn_altisLayout.sqf) places the fleet, markers and depots. Only military mode spawns hospital buildings.

The server publishes `LL_course = [level, state, caseId, completedKeys, contributorCount]`. The case ID survives body swaps. The client presents shared goals. Dispatch, care, transport and recovery are credited on the server. Stethoscope and Trends checks verify access to data, not how the player interprets it.

[fn_liveTick.sqf](fn_liveTick.sqf) publishes `LL_shift = [call, state, caseId, saved, lost, deadline]` on transitions. It uses the same server-owned AI case and handoff as training. The server keeps the shuffled decks and stability timer private. [fn_liveHUD.sqf](fn_liveHUD.sqf) renders the current objective for all clients.

For regression testing append [smokeShowcase.sqf](../tools/smokeShowcase.sqf) on a fresh line in a disposable copy of the generated `initServer.sqf`. Set `LL_testMode = 0;` for military or `LL_testMode = 1;` for civilian training before the appended code. Use 3 for military live dispatch and 4 for civilian live dispatch. Run on an isolated server and check the RPT for `LLCOURSE FINISHED`, failures and script errors. The test accelerates jobs and bed timers. Never publish that test copy.

For Workshop, open the clean generated mission in Eden, import the legacy mission if prompted and save a separate editor copy. Test hosted solo and with a second player. Use the supplied listing text and existing square logo. Confirm the GitHub link is public and the bundled assets are cleared for redistribution before publishing. Keep the same Workshop item for future updates.
