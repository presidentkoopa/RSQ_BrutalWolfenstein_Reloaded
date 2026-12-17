# RSQ Brutal Wolf VR: handoff (2026-12-17)

## UNDONE (next session, 2026-12-17 05:00; owner's order: GNRC, WoS, then the rest)
- MG 42, Nebelwerfer and Leichenfaust hand reloads were never run on the rig.
- test30 (2026-12-17, delivered, not loaded in the engine): Flammenwerfer fuel-cell reload (island 4 of its body cut to
  tank.obj with tools/islands.py and compacted; wtable B 'tank', hold H, FLIP; RigMag down into the cradle, cap 100,
  sounds TESR1 / FUELPCK; gen_holds.py, gen_modeldef.py rerun). Every gun with ammo now reloads by hand (Panzerfaust,
  Panzerschreck, Tesla, Leichenfaust, Nebelwerfer already did). Lego twins for the boot, fists and grenade (cubetwin
  config: bd no longer skipped, cm_per_unit Boot 1.0, FIST 0.9, Grenade 0.625: Doom units, not metres; all frames,
  under the cap). Packed with models LZMA (pk3/ -> 123.6 MB).
- Rig log re-read (/tmp/agB/runs/bw_gunlook.log): StG 44 and Tesla DID load (the robot missed its "seated" line); the
  Kar98k "fail" started part-loaded (robot set-up). Open: Panzerschreck in both hands (the rocket's mouth is about 60 cm
  behind the grip: the robot never reaches it; a person may), FG 42 left-handed ("nothing to grab" from the pouch).
- test31: work list #14 in part: the MG 42 belt box takes BD22's MG 42 hold (J). The rocket hold (I) was tried for the
  Panzerfaust and Panzerschreck and NOT kept: it holds the rocket crosswise and puts the hands further apart (Panzerschreck
  60 cm at the seat, 98 when caught, against 52 and 92 with D); the Panzerfaust passes the rig with D.
- test32 (2026-12-17, delivered, not loaded): work list 10 to 13. #10 sv_rsqbw_tb_spacing / sv_rsqbw_tb_maxdots (menu rows,
  read once a tic in RSQBW_ShotFX.WorldTick), sparks 35 tics (were 105); the per-tic lookups left (VUPM, Lefty) were not
  cached: small, no compile here. #11 rsqbw_timed_reload (QuickReload -> out now, DoQuickReload QRTICS later; CanShoot
  false between). #12 RSQBW_HandSync (series template, tools/handsync; first in GameInfo AddEventHandlers), swing.zs Tick
  shifts the hand point by the sync's correction (ctrl 0 gun hand, 1 off-hand punch). #13 ALT_MELEE: knife MeleeStrike2
  punch (berserk MeleeStrike1Smash x2), axe AltAxeAttack at 0 / +-20 (berserk x2); Spear trigger = SOD.dec Fire
  (SpearProjectile, one SpearAmmo each, UNMLOP loop on CHAN_7, six then 30 tics, UNMSTO), thrust with no ammo.
  #18 owner: no CUM rifle: BWCUM out of KEYCONF slot 3.
- test33: the quick toss (BWGrenadeX) draws a stick grenade: tools/make_stickbomb.py lays the owner's stickbomb.glb
  (tools/src_models, CC-BY henskelion, credited) on the frag's 27-frame throw, frame by frame; Lego twin made. Owner:
  "just plug the gap for now".
- Owner 2026-12-17: no posed hands for now; all meshes and Lego models stay as they are (#15, #16 closed). #17: a Lego
  stick grenade (our CubeKit way, from Brutal Wolfenstein's own grenade art) to be used in the mesh set too; scopes and
  flash / backblast still open.
- Engine launches need the owner's word each time (owner 2026-12-17: "code fixes only"; auto mode blocked a launch). Ask
  for one batched load check, then build the pk3 and deliver to C:\Users\Command\Desktop\WEAPONTEST.

VR hand-reloading 3D weapon pack for Brutal Wolfenstein II v0.2 (`ZMC-BWIIv0.2.pk3`) on QuestZDoom 17.3. Branch
`qzd-reload`. Source `pk3/`, tools `tools/`. Read first: `rsq_ubqseries/weaponsets/VR_WEAPONSET_LESSONS.md`.

## State

- Build: test28, built from this commit as `/tmp/wolf_build/RSQBW-test28.pk3` (`cd pk3 && zip -r -X`). Not copied to
  `rsq_ubqseries/weaponsets/BrutalWolf_VR/` (test27 is still the file there). Not pushed.
- Work list: `/home/claude/reads/WOLF_READ.md` section H. Items 1 to 9 are in test28. Items 10 to 18 are open.

## test29 (2026-12-17): Gun Look, menus

- Gun Look at the top of the options (Cube by default): 133 cube twins of the gun models, about 2 mm cubes, 1.8M faces,
  each gun coloured from its Brutal Wolfenstein pickup sprite (knife, axe and spear have none: Doom's palette). 53 twin
  classes, every part within 1.00 cube of its original, so the reload numbers stand. tools/cubetwin.py, tools/gunlook/,
  MODELDEF.rsqbwcube, zscript/rsqbwc.
- Menus: the Test and Debug page shows its tooltips, the "(m)" label is gone, Replace Weapons has a row.
- README: Gun Look and Progress sections with the cube render sheet.
- Rig before the owner's no-rig order (logs /tmp/agB/runs/): RSQ Wheel shows 32 cards (31 weapons and the fists); hand
  reloads 36 of 42 pass (StG 44, FG 42, Tesla and Kar98k fail in one hand each, the Panzerschreck in both); MG 42,
  Nebelwerfer and Leichenfaust not run. The screenshots did not frame the gun, so the cube guns are not seen on the rig.
- Owner: commit and deliver test29 (2026-12-17); he checks the cube look in the headset.

## What test28 changed

| Item | Change | Where |
|---|---|---|
| 1 | A second pickup of a gun from Brutal Wolfenstein's own spawner, or its `HasDual*` token, registers the second gun | handler.zs |
| 2 | `+zoom` uses BWKick, `+user3` is Dual, `+user1` uses BWGrenadeX (nothing when the class `RSQGN_Handler` exists), `+reload` also reloads the off gun | handler.zs `Buttons` |
| 3 | MG 42 and Tesla fire as held loops with one tail; Garand last shot is GARF2 alone, clip out is GARR1; every gun has Brutal Wolfenstein's pickup sound; Leichenfaust LCHLO and LCHR1; knife, axe, spear draw sounds; revolver REVR2; Panzerschreck PANR1, PANR2, PANR3; Panzerfaust PANUP; a click for alt on a gun without one; each hand fires on its own channel | weapons.zs, melee.zs, gun.zs `FireSound`, `SoundTick`, `Later` |
| 4 | `Snd` and `NoAmmo` count down instead of stamping map time | gun.zs |
| 5 | A magazine caught inside the seat depth seats at once through `SeatMag` | gun.zs `H_MAG` |
| 6 | Self-hit guard; doors keep their list on a save load; fists ignore the trigger; no DecorativeTracer with True Bullets on; `QuickReload` shuts the cover, chambers with an empty reserve, refills the M30 rifle barrel; part-full magazines fade after 3 minutes; hand-drop mirror follows handedness; Panzerfaust well, PPSh drum top, MG 42 and Panzerfaust floor origins; RSQTRFIT 46 rows | rounds.zs, doors.zs, melee.zs, gun.zs, drop.zs, weapons.zs, holds.zs, RSQTRFIT.rsqbw |
| 7 | Three options, below | gun.zs `AutoCycle`, `AutoChamber`, `direct` |
| 8 | Tooltip panel on the main and Dual Wield pages; every row has a tip | MENUDEF.rsqbw, rsmenu.zs, language.rstips, tools/gen_tips.py |
| 9 | The Grip choice of Grab Ammo With is removed; the off trigger grabs | gun.zs `GrabButtons` |

## Options added (defaults)

- `rsqbw_slide_auto` Auto Slide Release, on. Replaces `rsqbw_autoslide` (off); new name so the default reaches saved
  settings. Covers lock-back slides, StG 44 / FG 42 / AA-12, and open bolts.
- `rsqbw_manual` Manual Bolt And Pump, off. Off: Kar98k and Trench Gun cycle themselves `rTics + 2` tics after the shot
  (back sound and case, 12 tics, forward sound); the Kar98k stays open when empty and takes its clip with the bolt shut;
  the MG 42 cover stays shut. On: the hand works the part while within 10 cm of it; elsewhere the gun cycles after 35 tics.
- `rsqbw_nonstandard` Non-Standard Reloads, off. Off: Nebelwerfer and both Leichenfausts fire from the reserve with
  Brutal Wolfenstein's reload sound and fire time.
- `rsqbw_grabbutton` is gone.

## Rig runs (2026-12-16, real parent mod, doom2.wad, logs in `/tmp/wolf_build/logs/`)

- Loads with no script error or VM abort; each options page opens (`t_load28`, `menu.png`).
- `allguns.py`: 21 guns pass on defaults; Nebelwerfer and Leichenfaust report FAIL on defaults because they no longer
  hand-load; both pass with `rsqbw_nonstandard 1`; Kar98k, MG 42, Trench Gun pass with `rsqbw_manual 1`
  (`allguns_test28.txt`, `allguns_test28_manual_on.txt`).
- New against old pack, same script: `t_item1` (second gun, +user3), `t_item2` (kick, grenade, off-gun reload),
  `t_snd` (loops, Garand, alt click), `t_kar` (five shots, empty reserve), `t_seat`, `t_count` (next map), `t_cover`,
  `t_quick`, `t_nonstd`, `t_manual_on`, `actions_new.txt`, `t_rsqgn` (RSQ Grenade loaded).
- Checkers: `snd_check.txt` (139 sound names resolve, none undefined or missing), `geo_after.txt`, `geo_worldmag.txt`.
- Not run: left-handed play, doors across a save, the self-hit guard, netplay, any series mod but RSQ Grenade.

## Known

- With RSQ Grenade loaded `+user1` throws nothing at all: this pack stands down and RSQ Grenade reads `+user1` only
  with BD22 VR loaded (`Grenade/zscript/rsqgn/hand.zs:769`).
- The series' `tools/rsmenu/rstips.py` has no LOOK entry for this pack: the panel uses the default accent, no icon.
- `tools/rig/*` still carry the old absolute paths; working copies are in `/tmp/wolf_build/` (`run.sh`, `py/`, `probe/`).
- The sound loops need the sound system to report a playing channel: on the rig run without `-nosound` to see one start.

## Regenerate

`python3 tools/gen_holds.py` (after a well number changes), `python3 tools/gen_tips.py` (after a menu row or tip
changes), `python3 tools/make_rsqtrfit.py <pk3>` (after a model changes).

## Owner's standing rules

- Commit and push only when he says. No release pk3 replaced without his okay. Stay out of `RS_VR_Weapons`.
- Plain words, ask only real questions. Options tips: one short plain sentence, American spelling, no parentheses.

## Next

`NEXT.md` (off-hand poses), then work list items 10 to 18.
