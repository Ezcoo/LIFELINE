# LIFELINE

**Arma 3 · Cooperative MEDEVAC · Stratis · 1–6 players · v0.7**

LIFELINE is a vanilla multiplayer mission about getting a casualty home alive. A wounded player can return to base while a server-controlled AI continues the same medical case. The team must decide how much treatment to give at pickup, which transport to send and how to keep the patient alive when the hospital is full.

The mission runs entirely in SQF with packaged sounds and artwork. No ACE, KAT, CBA or client-side add-on is required. All physiology, medication effects and timings are fictional game mechanics.

[Download the mission](LIFELINE_07.Stratis.pbo) · [Read the field guide](FIELD-GUIDE-07.md) · [Browse the source](LIFELINE_07.Stratis/) · [Programmer guide](#programmer-guide)

Treatment supplies are unlimited by default across Stratis, Guided Training and Live Dispatch. To use finite inventory, set `LL_unlimitedSupplies = false;` in [fn_config.sqf](LIFELINE_07.Stratis/lifeline/fn_config.sqf) and rebuild the mission. In finite mode, `LL_supplies` defines each medic's stock and pressure dressings consume First Aid Kits.

## Add LIFELINE to your own mission

[Follow the three-step vanilla guide](VANILLA.md) or [download the integration kit](LIFELINE-Vanilla.zip). Place two markers, a playable medic and a transport in Eden, then copy the files beside your mission.sqm. The kit supports BLUFOR co-op on any terrain.

## Altis showcase

[LIFELINE | First Response](showcase/README.md) is a separate solo and co-op mission. Choose **Training** for three increasingly difficult calls. **Ground**, **Air Rescue** and **Mixed** offer open-ended shifts with roadside incidents, long-range helicopter extractions or both. Choose an AI driver or pilot to treat a casualty during the return trip. Mixed shifts let you choose the two roles independently. Civilian flights use Kavala Hospital’s rooftop helipad. Multiple medics can treat one patient together. After loading into Altis, choose **Military** for the airport field hospital or **Civilian** for the ambulance and rescue helicopter based near Kavala Hospital (Laws of War DLC). The first confirmed choice sets the team and mode for the session. [Download the showcase](LIFELINE_Showcase.Altis.pbo) or build it with `node tools/pack.cjs showcase`. For integration in your own scenario, start with the regular mission below.

## Play your first evacuation

1. Copy `LIFELINE_07.Stratis.pbo` into the Arma 3 installation's `MPMissions` directory. For a dedicated server, use the server's directory and the mission template `LIFELINE_07.Stratis`.
2. Host a multiplayer session on **Stratis**, select **LIFELINE 0.7 - Stratis** and take a medic slot. You can run the entire drill solo.
3. At the pickup cones, use the scroll menu to **Spawn practice casualty**. Aim at the casualty and hold **Patient chart**. Select **Physical exam**, then **Start**.
4. Compare both sides of the chest in **Scope**. Connect the monitor, treat the patient and check **Trends**. Repeat the physical exam to refresh what you can see and feel.
5. Close the chart. **Request MEDEVAC** opens a transport request. Use **MEDEVAC dispatch** to assign a vehicle. **Prepare MEDEVAC** commits the handoff and spends one ticket.
6. Carry, drag or load the patient. A passenger can reopen the chart aboard. Drivers should park before treating. Park inside the green hospital circle. From your seat or beside the vehicle, scroll to **Admit [patient] from vehicle**. You can also unload first and use **Admit to hospital**.
7. Open **Case debrief** to compare your observations and interventions with the simulated injuries. Try **Practice cardiac arrest** for a different starting condition.

### What counts as a save?

West starts with **12 tickets**. A medic can return an examined, stable player to duty in the field without spending a ticket. Evacuation costs one ticket, including in practice. The team earns it back when recovery finishes.

Admission requires an evacuated patient with circulation, either on foot or aboard a parked, grounded transport within **25 m** of the hospital. For direct admission the medic must be aboard or within **12 m** of that vehicle. Each of the **two beds** takes **90 seconds** to clear. If both are occupied, the patient remains in your care. The dispatch map helps the team plan the next arrival.

### Reading the patient

| Chart page | What it tells you |
| --- | --- |
| Chart and Body | Last physical findings, limb status, triage and the team's action log. An old exam can disagree with the live monitor. |
| Monitor and Defib | Electrical activity, pulse, breathing, alarms and charge status. An electrical trace can coexist with no detectable pulse. |
| Meds | Pending and active drug effects, stock counts in finite mode, infusion contents and flow. Treatment keeps acting during transport. |
| Trends | Five, ten or fifteen minutes of observations. Gold lines mark procedures. Gaps indicate missing samples. Pressure points use the cuff time. |
| Scope | Five listening sites. The examiner hears the stethoscope privately. Nearby players can hear equipment and monitor alarms. |
| Guide | In-game reference for controls, simulation and evacuation. |

## Programmer guide

### The case is the unit of continuity

A case has a stable numeric ID and a replaceable body object. Dispatch, medical history and physiology belong to the case. Animations, seat occupancy and proximity checks refer to the current body. Keep that distinction when extending the mission. A procedure started on a player must not complete on a replacement AI just because the case number still matches.

```text
Player hit ──► PLAYER ─────► field return when examined and stable
                  │
                  └──► Prepare MEDEVAC ───► EVAC ───► admitted ───► recovered
                             ▲              care      bed timer     +1 ticket
Practice ────► TRAIN ────────┘           continues
                       costs 1 ticket
```

A patient can die during any active field stage. Admission removes the active case and creates a timed bed entry. A practice patient already has an AI body, so handoff reuses it. For a player, handoff swaps in a server-local proxy and sends the original player back to base.

### Startup and ownership

[description.ext](LIFELINE_07.Stratis/description.ext) registers `LL_fnc_*` functions, dialogs, the remote execution policy and ticket respawn. [fn_config.sqf](LIFELINE_07.Stratis/lifeline/fn_config.sqf) runs at pre-initialization on each machine.

| Owner | Entry point | Responsibility |
| --- | --- | --- |
| Server | [initServer.sqf](LIFELINE_07.Stratis/initServer.sqf) → [fn_server.sqf](LIFELINE_07.Stratis/lifeline/fn_server.sqf) | Creates the layout, fleet, group, tickets and state arrays. Publishes the first snapshot and starts the update loop. |
| Player machine | [initPlayerLocal.sqf](LIFELINE_07.Stratis/initPlayerLocal.sqf) → [fn_client.sqf](LIFELINE_07.Stratis/lifeline/fn_client.sqf) | Waits for the local player and public board, binds actions and runs local presentation and audio. |
| Player object | [fn_bind.sqf](LIFELINE_07.Stratis/lifeline/fn_bind.sqf) | Handles local on-foot damage and sends a coarse hit zone. The server generates the injury profile. |

[fn_update.sqf](LIFELINE_07.Stratis/lifeline/fn_update.sqf) runs approximately every half second. It processes beds, cases, movement, measurements, seat locks and jobs. Each physiology step uses elapsed server time capped at two seconds. The loop sleeps **between** updates. State changes run unscheduled, so keep blocking waits and UI work out of this path.

### Follow one treatment through multiplayer

1. A chart action sends an operation, case ID, body and optional limb to [fn_request.sqf](LIFELINE_07.Stratis/lifeline/fn_request.sqf). The server checks that the sender owns the player object.
2. [fn_handle.sqf](LIFELINE_07.Stratis/lifeline/fn_handle.sqf) validates the requested operation and its context. Timed procedures enter `LL_jobs`. Each responder can have one active job. Multiple responders can work on a patient.
3. [fn_jobs.sqf](LIFELINE_07.Stratis/lifeline/fn_jobs.sqf) rechecks case, body, vehicle and access. Moving out of reach can interrupt work. [fn_care.sqf](LIFELINE_07.Stratis/lifeline/fn_care.sqf) applies a completed procedure and consumes supplies only in finite mode.
4. [fn_step.sqf](LIFELINE_07.Stratis/lifeline/fn_step.sqf) recalculates the patient. A zero-duration step updates immediate effects without advancing time. Later ticks integrate drug uptake, fluid delivery, blood loss, ventilation, oxygen debt, rhythm and reserve.
5. [fn_sample.sqf](LIFELINE_07.Stratis/lifeline/fn_sample.sqf) records observations. [fn_publish.sqf](LIFELINE_07.Stratis/lifeline/fn_publish.sqf) shares the public snapshot. [fn_effect.sqf](LIFELINE_07.Stratis/lifeline/fn_effect.sqf) accepts server-originated effects for local playback and object-local operations.

### State and measurement boundaries

[fn_model.sqf](LIFELINE_07.Stratis/lifeline/fn_model.sqf) constructs each `LL_cases` row. These zero-based indexes are shared across several functions.

| Index | Content |
| --- | --- |
| 0–2 | Current body, stable case ID, stage |
| 3–5 | Last simulation time, stability flag, label |
| 6–9 | Observation array, examined flag, arrest flag, internal flag |
| 10–12 | Movement, defibrillator charge, dispatch assignment |
| 13 | Server-private model hash map, including injuries, reserve, drug state, oxygen debts and history |

The public `LL_board` contains cases, saved count, lost count, tickets, beds, fleet and reports in that order. Publication omits index 13 and masks indexes 3, 4, 8 and 9. Use observations for the active chart. Drill debriefs intentionally reveal more after the field case closes.

A connected monitor samples roughly every two seconds. The cuff has a separate 30-second cycle. Physical findings change on examination. Trends retain one observation per five-second bucket, up to 181 points, and up to 48 procedure markers. [fn_diagnostics.sqf](LIFELINE_07.Stratis/lifeline/fn_diagnostics.sqf) requests data on demand while a diagnostic page is open. The server returns measured history or a site-specific sound mix to that viewer, keeping those payloads off the shared board.

### Where to make changes

| Goal | Start here |
| --- | --- |
| Tune the scenario | [fn_config.sqf](LIFELINE_07.Stratis/lifeline/fn_config.sqf) controls drill mode, locations, beds, tickets, timing, supplies and audio. [fn_layout.sqf](LIFELINE_07.Stratis/lifeline/fn_layout.sqf) places markers and vehicles. Check [mission.sqm](LIFELINE_07.Stratis/mission.sqm) for playable units when moving terrain. |
| Add a procedure | Add `[operation, label, seconds, supplySlot, medicOnly]` in [fn_options.sqf](LIFELINE_07.Stratis/lifeline/fn_options.sqf). Use −1 for reusable equipment or −2 for a First Aid Kit. Validate it in the server path, implement its effect in `fn_care`, then update the relevant UI, guide and tests. |
| Change how a treatment works | [fn_kinetics.sqf](LIFELINE_07.Stratis/lifeline/fn_kinetics.sqf) handles drug and infusion effects. Change the physiological inputs they influence in `fn_step`. Keep hidden injury names out of action availability. |
| Change transport | [fn_movePatient.sqf](LIFELINE_07.Stratis/lifeline/fn_movePatient.sqf), [fn_transport.sqf](LIFELINE_07.Stratis/lifeline/fn_transport.sqf) and [fn_seatLocks.sqf](LIFELINE_07.Stratis/lifeline/fn_seatLocks.sqf) coordinate poses, passenger positions and seat release. [fn_equipment.sqf](LIFELINE_07.Stratis/lifeline/fn_equipment.sqf) recreates visual props locally from case state. |
| Change displays and sound | [fn_medical.sqf](LIFELINE_07.Stratis/lifeline/fn_medical.sqf) routes chart tabs. [fn_alarm.sqf](LIFELINE_07.Stratis/lifeline/fn_alarm.sqf) maintains pulse timing. [fn_warning.sqf](LIFELINE_07.Stratis/lifeline/fn_warning.sqf) classifies readings and [fn_tonePlan.sqf](LIFELINE_07.Stratis/lifeline/fn_tonePlan.sqf) schedules alerts. |

## Build and verify

Run from the repository root with Node.js 18 or newer. No package installation is needed.

```sh
node tools/pack.cjs
```

The [packer](tools/pack.cjs) reads only `LIFELINE_07.Stratis/`, checks the diagram and required sound assets, writes the uncompressed PBO and verifies its contents and checksum. The explicit form `node tools/pack.cjs 07` also works. Rebuild after source changes and copy the new PBO to the host before testing.

The mission already contains its runtime assets. `Rsc/`, `artwork/` and `logo/` hold source material. The optional C# sound generators in `tools/` use a local Windows Audacity library and overwrite their corresponding OGG files. Run them in a scratch copy when designing sounds.

### Regression testing

[tools/smoke07.sqf](tools/smoke07.sqf) is a dedicated-server test harness. It creates units, exercises procedures and changes mission settings. Keep it out of the playable release.

1. In a separate working copy, append the harness to the mission's `initServer.sqf` on a new line. Build that copy and run it on an isolated Arma 3 server.
2. Check the server RPT for `LLTEST FINISHED`, search for `LLTEST FAIL` and script errors, and review `LLTEST BALANCE` for changes in survival timing.
3. With the normal release, test a player handoff, a second medic joining during transport, an interrupted procedure, a full hospital and eventual ticket recovery. Check audio timing, readable controls and patient poses on a real client.

Only the current playable release is kept in the working tree. Earlier missions, guides and tools remain available in Git history. To inspect the last multi-version snapshot separately, run `git worktree add --detach ../LIFELINE-archive 4f3179f`.
