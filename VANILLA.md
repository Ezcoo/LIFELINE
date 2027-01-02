# Add LIFELINE to a vanilla Arma 3 mission

Use this for **BLUFOR co-op on any terrain**. No mods, DLC or separate player installation are required. The kit includes medical care, dispatch, patient transport, hospital beds and ticket rewards. Your mission supplies the players, vehicles and objectives. AI drivers, AI pilots and generated calls belong to the separate Altis showcase.

## 1. Place four things in Eden

Save a copy of your mission first. Reuse existing objects where possible.

| Place | What to set |
|---|---|
| A NATO Combat Life Saver | Make the medic playable. Add another playable BLUFOR soldier for co-op. |
| A marker at base | Set **Variable Name** to `respawn_west`. Leave room for returning players. |
| A marker at the hospital | Set **Variable Name** to `ll_hospital`. Put it on flat ground where a vehicle can park. A building is optional. |
| An empty NATO HEMTT Transport | Set **Variable Name** to `ll_transport`. Any suitable vehicle with spare passenger seats works. |

Use the **Variable Name** field, even for markers. The marker's visible text can say anything. Save the mission.

## 2. Copy the files

Download [LIFELINE-Vanilla.zip](LIFELINE-Vanilla.zip) and extract it. In Eden, choose **Scenario → Open Scenario Folder**. Open the extracted `Copy into mission` folder and copy **its contents** beside your `mission.sqm`. Keep your own `mission.sqm`.

If Windows asks to replace a file, **skip it** and follow the matching instruction below. Otherwise go straight to step 3.

- **Existing `initServer.sqf` or `initPlayerLocal.sqf`** — copy the lines from the matching kit file to the top of yours, once. Keep any existing `params` line first.
- **Existing `description.ext`** — open both files. Copy missing settings and classes into yours. Keep just one of each setting. Use the kit's base respawn, Tickets template and disabled revive. If you already have `CfgFunctions`, place the kit's `class LL` inside it. If you already have `CfgRemoteExec`, add `LL_fnc_request` and `LL_fnc_effect` inside its `class Functions` with the supplied targets. Preserve your other entries.
- **Existing `sfx` folder** — merge its contents. Check for matching filenames before replacing any sounds. If you already have a `lifeline` folder, check for an older installation before continuing.

## 3. Check it in multiplayer

Reopen the mission and host it in multiplayer. Pick the medic. Open the scroll menu and look for **LIFELINE / Medical guide**. Press **Ctrl + Shift + D** to open dispatch. Check that the hospital and transport are where you placed them.

**Solo test** — temporarily change `LL_drill = false;` to `LL_drill = true;` in `lifeline/fn_config.sqf`. Restart the mission. Stand near `respawn_west`, choose **Spawn practice casualty**, then open **Patient chart**. Switch drill mode back off before sharing the mission.

In live play, seriously wounded players on foot become patients. A medic can **Prepare MEDEVAC**, load the patient and admit them from a parked vehicle within 25 metres of the hospital. The default setup has two beds and returns a ticket after 90 seconds of recovery.

## Optional changes

- Edit `LL_radius`, `LL_bedCount`, `LL_recoveryTime` or `LL_initialTickets` in `lifeline/fn_config.sqf`. The server adds 12 BLUFOR tickets by default. Set the initial amount to zero if your mission already supplies them.
- To list more vehicles in dispatch, name them in Eden and add their names to the list in `lifeline/fn_layout.sqf`.
- Disable other revive or damage scripts that handle the same wounds. If the guide is missing, check both marker names and make sure `lifeline` sits directly beside `mission.sqm`.