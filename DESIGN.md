# Crimson Mk.I: design record

Why the mod behaves as it does. How to use it is in `README.txt`; measured boss numbers are from the real fight (mission 22, Mercenary).

## Principle of the boss version

"Authentic" means that the player has the boss's weapons, rhythm, phases and toughness. It does not mean copying every number: the boss fights one player for five minutes, while the player has to fight dozens of units in missions built for a normal aircraft. So:

1. Counts, fire rates, reload times, phase order and health are the boss's.
2. Where a literal copy would be useless or annoying to fly, the mod adapts it, says so in the README, and offers a setting when one makes sense.
3. Stock controls keep their stock function. Everything new has its own key.

## Measured facts the decisions rest on

| Boss | Value |
|---|---|
| Health | 750 in each of 4 phases |
| Gun | `CANNON_AI_AIR_C`, 2 damage per shell |
| Micro-missiles | 10-21 per stream, 0.07 s apart, 2.5 damage. One launcher in phase 1, two from phase 2; each fires for 1.5-2 s, then pauses 4-9 s, at targets within 3.5 km |
| Standard missiles | None: the AI fighter's own missile is never loaded |
| Railgun, from phase 2 | flash, 5-6 slugs in about 1 s, every 5-6.5 s in every phase that has it, 10 damage |
| Railgun trail | 2 damage a second for 5.9 s to a player within about 12 m of the slug's path, from one second after the slug if the slug itself hit; it never hurts AI units. The slug itself hits a fighter up to 25 m from its path |
| Spheres, from phase 3 | 7 Cordium (2 damage per hit), 9 railgun (5 slugs each), about 18 s apart, one type after the other in phase 4 |
| Speed | 1000 km/h while fighting; its limit is 3500 km/h and its turn setting 70. The player's PW-Mk.I has 4000 km/h and 150 |
| Hidden fields | `PerformanceModifier` and `DamageCounter` stay 0 in all phases. `LoopCountArea` is the size of the next sphere salvo (6: 7 Cordium, 8: 9 railgun), `PhaseOffset` goes to 4 at the end of phase 3. Between phases only the AI's evasion limit changes (11, 15, 20) |
| Phase 4 | smoke trails on the airframe; one blast effect at the boss when it starts |

Enemy health on Mercenary: fighters 35, helicopters 34, bombers 76, ships 20, ground units 10.

## Decisions

| Topic | Decision | Reason |
|---|---|---|
| Sphere controls | One key per type, and the fourth weapon slot fires the two in turn; the module key is untouched | The spheres are weapons, so using them must not cost the pilot the defensive module. A real weapon in the slot gives the game's own selection, number and reload bar |
| Phase display | Lights on fins and wing tips, colour and length of the flame, a glow on the tail and in the cockpit, `PHASE n` in the phase's colour | Damage alone did not tell the phases apart. The lights sit at the edges of the airframe so that they do not cover the view; flame and glow show the phase without covering anything |
| Phase change | The aircraft's own vapour burst and a view that widens by 10 degrees and returns within 0.9 s | A phase change is the main event of the fight. A ring of light would look like Overdrive's shock wave, which destroys missiles, so the boss version has none |
| HUD colour | The game's own in every phase | The game turns the whole HUD orange for a missile warning; a HUD tinted by phase would look like one |
| Livery | `PWMk1_05`, which the boss wears, in place of the standard `PWMk1_01` | The first campaign offers only the standard one. A livery chosen by the player stays |
| Second module | A key gives the module that is not equipped | Phases 3 and 4 are the hardest to survive, and the boss is not limited to one tool either |
| Sphere reload | Shared 18.5 s in phase 3, separate in phase 4 | Phase 3 has the boss's cadence; phase 4 has to feel different from it |
| Railgun burst | Starts in phase 2; phase 1 has the stock railgun | This is the boss's own order, and it gives phase 2 something new |
| Next-phase key | Hold K for 1 s, at the price of the current bar | With 3000 health in total, most missions would end before phase 3 |
| Damage | `damage_scale` 2 by default | At 1, a full missile stream (37.5) kills one fighter only if every missile hits |
| Health | 750 per bar | It is the boss's defining trait, and it is one setting away from anything else |
| Version keys | F7 boss, F6 Overdrive; the active version's key returns to stock. They work in the menus and the hangar and apply to the next flight | Switching in flight allowed free ammunition, changed the value of damage already taken, and could interrupt a salvo. F8 and F9 already zoom the stock camera |
| Version display | The hangar line under the aircraft's name, and the module label for 4 s in flight | The choice is usually made in the hangar, where there is no HUD |
| Missile targets | A target gets missiles until half of them would destroy it, then the next one gets them | An even spread of 5-damage missiles over fighters with 35 health would destroy none of them; all 15 on a weak target wastes the rest |
| Railgun reload on entering phase 2 | Ended at once | The stock railgun's 30 s reload would otherwise keep running into the phase that introduces the burst |
| Speed and turn rate | Stock | The player's aircraft is already faster and turns harder than the boss |
| Reload times by phase | The same in every phase | The boss's own intervals do not get shorter; phase 4 differs by its alternating sphere salvos |
| Railgun trails | The script gives them the boss's damage (`trail_damage`, times `damage_scale`) for the burst and the railgun spheres | The game checks trails against the player only, so the player's slugs would lack half of what makes the boss's railgun dangerous. As in the game, a target the slug itself hits takes trail damage from one second later. A fast target counts as crossing only if it was beside the trail at both of two successive checks (0.1 s apart). Orbital strikes have none: their slugs change course on the way |
| Phase 4 smoke | The boss's emitters, moved to the tail | At the boss's wing position the puffs cross the chase camera and the weapon panel |
| Phase 4 blast | Left out | `BP_Nuke_CRUISE_C` is a blast with camera shake, jamming and screen effects at the boss's position, not a missile; on the player it would only blind the pilot |
| Low-health warning | The mod turns the health bar red at 30 % | The red bar is the stock warning, and the health reserve would hide it |

## How the less obvious parts work

- **Hangar.** The hangar lists an aircraft if the campaign's aircraft table has its row and the save's list says it is available, unlocked and purchased. Frontline 59 has a table of its own with six aircraft, in which the script adds the row of the PW-Mk.I. The save's entry is changed just before the hangar starts and set back when it is gone. In Frontline 59, whose list has no such entry at first, a locked one stays behind; the game makes the same one itself as soon as its table has the row. Setting it back at once also works, but the hangar then draws its panel for locked aircraft over the PW-Mk.I. If the entry were for sale, it would give 356250 credits for nothing. The game reads "for sale" from its table when it loads a save, so it cannot mark a borrowed aircraft in a save. A Frontline 59 save that still names the PW-Mk.I after the mod is removed loads normally.
- **Frontline 59.** It is a separate persistent level, so going there is a real change of level with a new player controller. The script ends the flight and lets go of all objects just before such a change (`RegisterLoadMapPreHook`, which does not run between missions). All its missions use the same hangar class as the campaign.
- **Health reserve.** The game ends the flight as soon as the real health reaches 0, whatever flags are set. The aircraft therefore carries 100000 real health, and the script counts each phase's bar itself, in health points; the HUD shows it in percent. If the set-up of a flight fails, the script puts the real health back and the flight stays stock; if only the fourth slot fails, the flight goes on without EUBM or ORB. When the player loses the aircraft and gets the same one back, the flight continues with its phase, health and version.
- **Micro-missiles.** The boss's missile class homes only on a target it is given, and the launcher overwrites that target shortly after the launch, so the script checks it every tick. In a tail chase most missiles pass 20-90 m from a fighter without touching it. The fuse computes the closest point between two ticks and explodes the missile there. The game's guidance misses more often with fewer frames per second, so one second after the launch the script switches the game's turning off and steers each missile towards the meeting point, by `missile_turn` degrees per second. Hits on a fighter 1.2 km ahead that the test moves through the same level turn each time, script's steering: 45 of 45 at 126 frames per second, 45 of 45 at 60, 44 of 45 at 30 (22 degrees per second); 28 of 30 at 129, 30 of 30 at 30 (35 degrees per second). With the game's guidance alone at 30 frames per second: 8 of 30 and 0 of 30; at 117 frames per second it is as good as the script's (25 of 30). These are counts of the fuse. With all allied units moved away, on the slow test PC, the health the fighter lost matched the fuse count to within two missiles in every run; there, in strong slow motion, the script's steering was less even (27 of 45 and 15 of 30). All runs are in `measurements.txt`. A missile whose target is gone takes another one within 3 km and 60 degrees of its nose.
- **Cordium spheres.** The boss's seven open 1.3-1.7 km from him, scattered over 2-4 km, mostly level, about 800 m from one to the next. The player's go to the targets: one to each that no earlier sphere covers within 350 m, the rest 800-1600 m around those, as far from each other as 30 random tries allow. One on every target would put the whole salvo in one place when they fly in formation, and a single sphere already destroys a fighter in about 2 s.
- **Railgun spheres.** They fire by themselves, but always at the player. The script turns each slug to an enemy when it appears, so the spheres stay visible and shoot from where they are.
- **Railgun burst and the outside view.** The slugs of the burst start 30 m below the nose. The outside camera sits behind and above the tail, so from the nose itself it would fly through six glowing trails, and the picture would stay almost white for 2 s. Near the ground they start less far down. A single stock shot does not have this problem.
- **Settings.** `defaults.lua` is a copy of `config.lua` made by `build.py`. It supplies the settings that a user's own, older `config.lua` lacks.
- **First-person HUD.** The game writes the real health there every frame, so the script hides that text and shows the bar's percentage in a text of its own.
- **Descriptions.** ORS and ORB have an English and a Chinese description. A translation pak leaves the game's language setting on English, so the script looks at the text of a stock weapon to choose.
- **Fourth slot.** The script adds a weapon of the game's own table with `Weapon_AddWeapon` (current index 3) and changes only the aircraft's copy of its row. A weapon of a kind that is already aboard would join that slot instead, so the boss's ORB uses the HVSM as its carrier. For ORB and ORS the launched missile is removed at once and the script's weapon takes its place.
- **Radar lines.** Every railgun slug, the stock player class `RAILGUN_PLAYER_C` included, leaves a `BP_RailgunStartPoint_C` that draws its path on the radar for 20 s. The slugs of the orbital strike and of the railgun spheres come from all directions and would cover the radar with a fan of 5 or 45 lines, so the script removes their markers; damage and the visible slugs stay the same. The nose railgun keeps its line, as in the stock game.
- **Spheres and the player.** A Cordium sphere looks for the player by itself; even with 0 damage its hit shows the damage warning. The script keeps the sphere's own hit cooldown active, so it never hits.
- **Lights.** The flash effect's visible glow is a lens flare that ignores the actor's scale. Its size is the billboard's share of the screen, its colour a material parameter; the script sets both.
- **Glow.** The game sets the brightness of the engines' own lights every frame, so the glow comes from two point lights of the mod without shadows, one above the tail and a weak one in the cockpit. The flame meshes keep a scale set once. The hull's emissive colour affects only the small lamps beside the engines.
- **Flame.** The stock afterburner mixes an orange and a violet layer, which together look pink. Phase 1 therefore gets a gold flame of its own, so that the four phases run from gold to crimson.
- **View at a phase change.** The game changes the field of view too. If it does so during the 0.9 s, its new value becomes the one to return to. A second phase change within the 0.9 s starts the running one again: two at once would take each other's values for the game's.
- **Looks that were tried and left out.** Beams as light wings run off the screen and draw red lines on the radar. The wing-tip trails have no colour parameter and lie behind the camera. The game's `Camera Jolt` function moves nothing.
- **Repeated targets.** The game's target switch never returns, and the game freezes, when the target list holds one unit twice and nothing else. It happened once in the boss fight; where the repeat came from is not known. Adding a repeat by hand froze the game without the mod and did not with it, because the script removes repeats every tick.

## Overdrive

A second loadout in `overdrive.lua`. `main.lua` calls it only in flights that start in Overdrive, so it cannot affect the boss version. It answers "what would this aircraft be if it were not limited to what the boss did", using weapons that exist in the game.

| Slot | Weapon | Reason |
|---|---|---|
| All | Available from take-off | Phases still give four health bars, but a normal mission would end before weapons tied to phase 3 appear |
| Gun | Cordium beam (`BP_WeaponBeam_C`) with a charge | The gun was the plainest weapon. The charge replaces ammunition so that the beam is used in bursts. Air-burst shells were considered; two looks for one trigger add confusion and little use |
| 1 | Orbital strike instead of the STDM | The STDM exists on every aircraft. The idea is from CIF's orbital weapon; the slugs correct their course on the way down so that they also hit turning fighters. A strike does 125 damage without aiming, a full railgun burst 120 with it, so strikes are limited to 60 and a 12 s reload per launcher; with the STDM's own ammunition and reload there would be no reason to use slot 3 |
| 2, 3 | The boss's missile stream, stronger, and the boss's burst | They are the aircraft's identity |
| 4 | EUBM | The stock class flies, homes and shows a nuclear explosion, but damages a single unit by 34, as an ordinary missile does. The script adds the blast: 300 at the centre, 90 at the 1.5 km edge |
| Escort | Two sentinel beams from the fin tips | They take the place of allied aircraft: they defend and attack without adding units that a mission's script does not expect |

- **Phases.** The weapons stay the same in all four phases and get stronger. Handing out different weapons per phase would cost two health bars before the beam, the orbital strike and the nuke appear. The phase 1 values are the baseline; in phase 4 the beam burns for 8 of every 12 s instead of 4, and the sentinels fire 2.5 instead of 1 shot per second.
- **Shock wave.** `BP_Nuke_CRUISE_C`, the boss's own blast, whites out the screen for over a second even without its screen filter. Three growing rings of light and a smaller phase flash show the wave without hiding the fight. It ignores missiles of the player's side.
- **Flak trail.** `BP_FlakSmall_C` provides the look, the script the damage: the stock burst did nothing to an enemy 15 m away. `BP_FlakArea_C` is not used because its smoke covers the screen for seconds from 800 m away.
- **EUBM and the player.** The game's other nuclear bomb, `EUFB_C`, destroys the player 4 km away and does not spare the launching aircraft, so it is not used. The EUBM blast affects enemies only. While a nuke or spheres are out, the script lists enemies at any distance, so turning away after the launch does not save the targets; otherwise it lists those within 11.7 km.
- **Screen and radar after the blast.** The game's explosion creates a radar jammer that stays for good and distorts the map; the script stops it from being created. Its orange screen appears from one frame to the next and stays; the script lets it rise within 0.3 s of the flash, holds it for `nuke_haze` and fades it out over `nuke_fade`. The sound arrives 0.6 s plus 0.44 s per kilometre after the flash (measured at 2, 6, 9.6 and 12 km), so at most distances it falls into the orange. The game mutes other sounds for a moment at the flash.
- **EUBM flight.** The stock missile accelerates so slowly that it runs out of time 4 km short of a target 6 km away. With three times the acceleration and 16 s of flight it hits that target after 11 s. It keeps the selected target at any distance; without one it takes an enemy ahead within `nuke_range`, chosen by distance and angle together: a close one well off the nose goes before a distant one straight ahead.
- **EUBM blast.** A mission can use the same explosion class. The script takes an explosion for its own only if the player's aircraft caused it and it lies at one of the player's nuclear missiles. When the player loses the aircraft, the script removes nuclear missiles in flight and switches the orange screen off: without the script, the explosion would keep its orange screen and radar jammer for good.
- **Beam's shape.** The game draws a beam as two flat strips that cross at a right angle (`LightningMesh`, 8 vertices), one level and one upright. In a banked turn the camera sees one of them broad and the other narrow, as a sheet with a fin. The script rolls the beam until both lie at 45 degrees to the camera and cover each other, and makes it 1.41 times as wide, so that it looks as wide as before in level flight.
- **Launch sounds.** The spheres have no launch sound, and the strike's slugs are first heard from 3 km up, a second after the button. The script adds the sound of the airships' Cordium gun, lower for Cordium spheres and higher for railgun spheres, and the railgun's charging sound for railgun spheres and strikes. They are played without a place in space, about 5 dB above the engine in recordings.
- **Beam.** The stock beam grows for 3 s before it reaches its full length and brightness, which is most of a burst and far longer than a sentinel's shot. The script moves its timeline to the end, so every beam is complete at once. The stock gun keeps firing, which tells the script that the trigger is held whatever key it is bound to; the shells are removed. The script tests for hits along the line itself, up to ten times a second. The damage follows the charge spent, and the rest is dealt when the trigger is released, so short presses lose nothing. Measured with all allied units moved away, where an enemy loses no health without the player's fire: a phase 1 charge does 240.0 at 22 and at 88 frames per second, eight short presses 107.7 for a charge worth 107.7 and 116.9 for 116.9.
- **Sentinels.** Their hits show the HIT message only when they destroy the target; otherwise it would never leave the screen and hide the one for the player's own shots. They start at the fin tips, where both versions carry the phase lights, so Overdrive needs no lights of its own. Only in phase 1, when the boss version has none, do Overdrive's fin tips carry a small one, white like `PHASE 1` on the HUD. Effects such as these lights outlive the aircraft and the mission, so they get a 3 s life that is renewed while the flight lasts.
- **Beams of a moment.** The sentinels' beams and the rings of light last from 0.3 to 2.5 s. A beam stays where it was made while the aircraft flies on, 58 m in a quarter of a second at 833 km/h, so the script moves both ends of a sentinel's beam to the fin tip and the target in every tick. Every such beam fades out at the end of its life through its width and intensity. Less intensity also makes a beam shorter, which would open the rings at their corners, so the script lengthens it by as much.
- **Boss fight.** In 105 s of automatic flying without the beam, Overdrive took about 1000 of the boss's 3000 health.

## Limits

- At 20 frames per second nearly all micro-missiles miss a hard-turning fighter (1 of 45 hit): they pass at 40-50 m, outside the fuse.
- Damage effects, spheres and missiles were tested on Mercenary in missions 1, 10 and 22.
