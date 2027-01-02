CRIMSON MK.I - the final boss's PW-Mk.I, and an Overdrive version
Version 1.6.5, for Project Wingman 2.1.1A

Your PW-Mk.I gets the weapons, phases and health of the final boss, or a fan-made loadout that goes further. The mod
is a UE4SS script. It changes no game files, and it leaves every other aircraft alone.

REQUIRES
  UE4SS 4.0.0 or newer (https://github.com/UE4SS-RE/RE-UE4SS/releases)

INSTALL
  1. Install UE4SS in  ProjectWingman\Binaries\Win64
  2. Copy the whole CrimsonMk1 folder into  ProjectWingman\Binaries\Win64\ue4ss\Mods  and leave it as it is:
       ue4ss\Mods\CrimsonMk1\enabled.txt      UE4SS starts the mod because this file is there
       ue4ss\Mods\CrimsonMk1\Scripts\         four .lua files
  3. In the hangar choose the PW-Mk.I. It is there from the first mission, in the campaign and in Frontline 59.
  To update, copy the new folder over the old one. If you have changed config.lua, keep a copy of it first, because the
  new one replaces it. You can put the old one back: settings it lacks take their default values. It also keeps the old
  version's numbers, so it is better to make your changes again in the new file.
  To uninstall, delete the CrimsonMk1 folder.
  If nothing happens, look at  ProjectWingman\Binaries\Win64\ue4ss\UE4SS.log  after a start of the game:
    no such file                       UE4SS is not running: dwmapi.dll and the ue4ss folder from its zip have to be
                                       directly beside ProjectWingman-Win64-Shipping.exe
    no line "[CrimsonMk1] loaded"      the CrimsonMk1 folder is in the wrong place, one folder too deep or incomplete
  The Nexus page ends with a step-by-step guide: https://www.nexusmods.com/projectwingman/mods/938

THE AIRCRAFT IN THE HANGAR
  You need not finish the campaign or buy the aircraft. It is only lent: it cannot be sold, and when you leave the
  hangar your save goes back to what you really bought. If you buy another aircraft and quit the game while still in
  the hangar, the save may keep the PW-Mk.I as bought. unlock_aircraft=false in config.lua turns the loan off.
  Conquest works the same way: the PW-Mk.I costs no points there. Until you have finished the campaign, it leaves the
  list when you buy another aircraft; open the hangar again to get it back.

MERCENARY DIFFICULTY
  The difficulty menu offers Mercenary from your first campaign on, with any aircraft; the stock game does so only after
  you have finished one. The boss's health and weapons in this mod are those of that difficulty. The mission modifiers
  still need a finished campaign. unlock_mercenary=false in config.lua leaves the menu as it is.
  Recommended: play both versions on Mercenary. The weapons are tuned against its enemies, so the lower difficulties
  will feel easy. If Mercenary is too easy as well and you have finished the campaign, add the modifiers Double Time
  (twice the enemy fighters) and Ace Training (enemies of the highest rank): most of these weapons are made for many
  targets. Without modifiers, turn the aim assist off with F5, or enter smaller health bars in config.lua, for example
  phase_health={500,500,500,375}, the boss's own on Hard.
  Two campaign missions follow straight on from the one before, without a hangar. You keep the aircraft you chose for
  that one, so the PW-Mk.I carries over.

CHOOSE A VERSION
  F7   Crimson, the boss's version, on or off
  F6   Overdrive on or off
  With both off you fly the stock PW-Mk.I. The keys work in the menus, the hangar and in flight, and apply to the next
  flight. The hangar shows CRIMSON or OVERDRIVE under the aircraft's name, and Conquest's map shows CRMSN or OVDRV
  behind it. The game starts with Crimson, so F7 turns that off.
  For Overdrive, the hangar's module list has a third entry, Cordium beam. It decides about gun and defence:
    Flares or AoA limiter    a stronger gun with real shells, and a flak guard that stops missiles and hurts
                             close enemies by itself
    Cordium beam             the Cordium beam in place of the gun, and sentinels; the module key works the limiter
  The Cordium beam is chosen at first; the mod remembers what you choose, also after a restart. Everything else is
  the same, and you always have both flares and AoA limiter (see N below).

CRIMSON WEAPONS
  BML-U            From phase 1. A stream of 15 micro-missiles, 30 from phase 2, as the boss then fires from a second
                   launcher. They explode when they pass within 30 m of a target.
                   Enemies locked on the HUD come first if they are in reach. Each gets as many as should destroy it,
                   allowing for some that miss. The selected target and the next enemies ahead get the rest, also
                   without a lock, those behind a hill or a wall last.
                   One target takes full damage from the first 10 missiles of a shot and a quarter from each further
                   one; for railgun spheres it is 6 slugs of a salvo. No fighter or bomber needs that many, but against
                   a boss use the RG or, in Overdrive, the beam and the ORS as well. This holds for both versions.
                   Missiles whose target is gone turn to another one. They lock on up to 9 km away, like the
                   stock BML-U, and fly for 14 s. 5 s reload, 50 shots in phase 1 and 200 from phase 2.
  RG               From phase 2. After a second of charging, a burst of 6 railgun slugs that lead your target. 5.3 s
                   reload, 120 shots. Point the nose within 25 degrees of the target, up to 8 km away. The slugs usually
                   spread over several fighters, since one destroys a fighter; a distant one, which is harder to hit,
                   can get more of them. Aiming ahead by hand works too. Slugs left over, or with nobody in reach, fan
                   out around the nose in a cone. Each slug leaves a trail that hurts enemies
                   who fly into it for 6 s, as the boss's trails hurt you. In phase 1 it is the stock railgun.
  Flares           30 at a time, as the boss drops them: a line straight behind you and one to each side.
  Cordium spheres  From phase 3. 7 spheres fly to the enemies ahead, open after 4 s and burn every enemy inside for
                   10 s; they shrink during the last 4 s. Enemies close together share a sphere; the spare ones open
                   around them.
  Railgun spheres  From phase 3. 9 spheres fly out and, after 5 to 7 s, fire 5 slugs each, 45 in all, with trails as
                   above. As with the boss's, two of five fly in random directions and three are aimed: two of those at
                   the selected target until it has enough, the third at the enemies around it, aircraft first if the
                   target is one. With no enemy within 5 km of the sphere they fly at random too. Both sphere types
                   share one 18.5 s reload in phase 3. In phase 4 each has its own.
  Ships, airships  The game protects the hull as long as a turret stands, except from railgun slugs. For the RG, point
                   the nose at the hull itself: the burst then strikes the hull, whatever you have selected, and one
                   burst can destroy a cruiser or an air cruiser. Slugs of the railgun spheres go through as well. All
                   other weapons have to destroy the turrets first, then the hull. The only exception is the CDV
                   Roosevelt in Frontline 59's last mission: until its turrets are gone in all stages, this mod's
                   slugs do not go through either, because its early end would leave the mission stuck.
  ORB, slot 4      From phase 3 the fourth weapon slot fires the two sphere types in turn. Its number shows how many
                   salvos are ready: at most 1 in phase 3 and 2 in phase 4.

OVERDRIVE WEAPONS (all of them from take-off; the starred ones grow stronger with the phases)
  Gun *            With the flares or the AoA limiter chosen. The game's own shells fly twice as fast and without
                   drop, and lead an enemy within 3 degrees of the nose and 3 km. Aim at the enemy, ahead of it, or
                   with the game's lead circle: all three work. Each shot is 2 shells, 3 in phase 2 and 4 from
                   phase 3 on, 5 shots a second.
  Cordium beam *   With that module, in place of the gun. It reaches 4 km and bends up to 5 degrees to a target. It
                   burns for 4 s and recharges in 8 s; the gun's ammunition number shows the charge. Over the last 20
                   it gets narrower. When it is empty, wait: BEAM in the line below the health bar counts towards 20 and
                   disappears with a short, high sound. Then press again. It hits enemies up to 30 m from its
                   line. By phase 4 it has gone from gold to deep red, does 1.75 times the damage, hits up to 60 m
                   from its line, burns for 8 s and recharges in 4 s.
  ORS              Replaces the STDM. Five heavy slugs fall on the target from 3 km above it. One destroys a fighter;
                   those that the target does not need go to other enemies within 1.5 km of it.
                   It reaches 10 km. 60 strikes, 6 s reload. Its slugs go through the protection of a hull too: one
                   strike on a turret can destroy a whole cruiser or air cruiser.
  BML-U            A flak barrage: 45 homing missiles per shot with a 60 m fuse; three destroy a fighter. Each bursts
                   like an airship's flak and for 3 s also hurts every other enemy within 250 m and stops missiles
                   there, so tight formations and ships suffer most. The smoke clears before you fly into it. 200
                   shots.
  RG               The boss's burst with 1.4 times Crimson's damage: two slugs destroy a bomber or an air
                   cruiser. The slugs fly 2.7 times as fast as the boss's, as fast as the stock railgun's, so that
                   distant fighters rarely dodge them. They split at Cordium spheres too, see below, however far
                   away.
  EUBM, slot 4     The game's unused nuclear missile. Select it and fire it like any missile; it flies to the target you
                   selected, or without one to an enemy ahead, close ones first, and reaches about 12 km. If its target
                   is destroyed on the way, it turns to the nearest enemy within 5 km of there, unless that lies too far
                   off its course. The blast hits every enemy within 2.5 km, hard enough to destroy anything but a boss,
                   and destroys the enemy missiles there; a thin circle marks that distance for a moment. A ship goes
                   down with its turrets in one blast. 4 missiles, 30 s reload. It cannot hurt you or your allies. The
                   screen turns white and then orange with the flash and clears after about 10 s; the sound follows,
                   later the farther away the blast is.
  Spheres          Both types, each with its own reload, and both ready at every phase change. The Cordium spheres burn
                   every 0.25 s instead of 0.35, and all five slugs of a railgun sphere are aimed. The beam, the gun's
                   shells and every railgun slug split at an open Cordium sphere that they pass through: short beams
                   jump from it to the three nearest enemies around it, up to 1.8 km away, that are not inside a sphere
                   themselves. A slug of the RG or the ORS does so once at each sphere; the beam, the shells and the
                   slugs of the railgun spheres do so every 0.3 s. So launch both types together (G and B): the Cordium
                   spheres open just before the railgun spheres fire through them.
  Missiles         An open Cordium sphere destroys every enemy missile that flies into it, and the beam every one that it
                   meets. So a salvo behind you, see G below, holds off pursuers and their missiles.
  Sentinels *      With the Cordium beam chosen. Two beams that hit enemies within 2 km and shoot down missiles aimed
                   at you. Each shot starts at a fin tip or wing tip from which it does not cross your aircraft. They
                   take the nearest enemy; one behind you counts as half as far away. The beams are teal, those that
                   stop a missile blue-white. Each fires every 2 s for 12 damage, three shots for a fighter, and stops
                   a missile every 5 s. Phase 4 adds two more, and each of the four fires every 1.2 s and stops a
                   missile every 2 s.
  Flak guard *     With the flares or the AoA limiter chosen. A flak burst stops the nearest missile aimed at you, up to
                   1.2 km away, and those within 120 m of it: one burst every 3 s, in phase 4 every 1.2 s. While
                   there is no missile to stop, it fires at the nearest enemy within 1.2 km at the same rate, pursuers
                   first: 10 damage to everybody within 120 m. It protects about as well as the sentinels and attacks
                   more weakly; the gun makes up for that.
  OVERLOAD         Phase 4 only: hold K for half a second to burn your last health bar, 30 a second, for everything the
                   aircraft has. All weapons and the flares are ready at once and reload three times as fast (BML-U:
                   twice). The aircraft turns a fifth faster and speeds up more than twice as fast. The beam turns
                   white-hot, needs no charge, reaches 6 km, hits up to about 80 m from its line, does twice the damage
                   and jumps from the enemies it burns to others within 1 km of them; at a Cordium sphere it splits to
                   six enemies instead of three. Each sentinel fires every 0.4 s, up to 3 km. Every 1.5 s two slugs
                   fall from orbit on your target, or on an enemy ahead, up to 10 km away. A shock wave marks the start
                   and the end. Everything you destroy in phase 4, overload or not, gives health back: 25 for a
                   fighter, 10 for a vehicle, 15 for a turret, more for heavy targets, and 300 for each health bar that
                   the final boss loses. In a crowd the overload keeps itself going. It stops at half of the health
                   bar, or when you press K again after at least 3 s, and the next one is ready 10 s later. It needs
                   62% of the bar to start. Without a kill a full bar lasts 12.5 s; the HUD counts the seconds that are
                   left, and with the beam the gun's ammunition number shows how much of that health is left in
                   percent. Without the beam, the gun does twice the damage, uses no ammunition and goes through
                   the protection of hulls.
  Flares           The boss's 30, as in Crimson. They come with a phase change too.
  Flak trail *     Your flares, on either key, also leave 4 to 10 flak bursts behind the tail, more in each phase.
                   They hurt pursuers and stop missiles that fly into them.
  Shock wave       Every phase change destroys the enemy missiles within 1.5 km, does 35 damage, enough for a
                   fighter, to enemies within 1 km, and refills the beam.
  Early change     Hold K with more than half of the health bar left, and the phase change also makes every weapon,
                   both sphere types and the flares ready at once. The HUD shows PHASE 2+, with a plus, as long as you
                   would get this. Its shock wave does 60 damage up to 1.5 km away. So
                   you can fire everything, hold K and fire everything again; it gives no new ammunition. A charging
                   sound and a red shock wave, with explosions where its damage ends, tell you that you got it. With
                   half or less left, K only starts the next phase and the wave is orange.

KEYS (all but 4 can be changed in config.lua)
  G                Cordium spheres
  B                Railgun spheres
                   Press either key briefly for the enemies ahead; they leave when you let go. Hold it for a third of a
                   second and they go to the aircraft that pursue you, up to 4 km behind; with nobody there they open
                   where you were, behind you. As ever, the selected target counts as ahead wherever it is.
                   With nobody ahead, a brief press goes to the pursuers too. Spheres that go behind you sound
                   lower, and the HUD shows BACK.
  4                The game's own key for the fourth weapon slot: ORB in Crimson, EUBM in Overdrive.
                   It selects the weapon, the missile button fires it. If another mod already puts a weapon there,
                   that weapon stays, and ORB and EUBM are missing. G and B still fire the spheres.
  N / mouse thumb  The module you did not equip: flares every 7 s, or the AoA limiter while held.
                   The normal module key keeps working the one you equipped, so you have both. With the Cordium beam
                   it has the AoA limiter, held or switched as set in the game, and N has the flares;
                   beam_module='flares' in config.lua swaps the two.
                   Otherwise, better equip the AoA limiter than the flares: on its own key you can hold or switch
                   it, on N only hold it, and flares need just one press on either key.
  K, held          Hold it for half a second to give up the current health bar and start the next phase. In Overdrive
                   see Early change above, and in its phase 4 OVERLOAD. A sound and HOLD >>>>> on the HUD follow the
                   hold. next_phase_keys={'K','ThumbMouseButton2'} adds the second side button of the mouse
  F5               In flight: aim assist off or on, at once. While it is on, the RG, the Cordium beam and Overdrive's
                   gun find their targets by themselves. While it is off, they go exactly where the nose points:
                     RG             all six slugs of the burst fly along the nose, none spreads out. Each hits what
                                    it passes within 100 m, like the stock railgun's. Crimson's slugs are slower
                                    than that one's, so aim farther ahead; Overdrive's are as fast
                     Cordium beam   does not bend
                     Gun            fires at the stock aircraft's shell speed and drop, so the game's lead circle is
                                    right for it: lay the circle over the enemy
                   Homing missiles, the ORS, the spheres and everything that fires by itself are not affected.
  F6, F7           Choose the version (see above)

PHASES AND HEALTH (both versions)
  You have four full health bars, as the boss does on Mercenary. Emptying a bar, or holding K, starts the next phase
  with a full bar and 6 s without damage, 10 s in phase 4, as long as the boss is safe. Emptying the fourth bar
  destroys the aircraft. So does the ground in any phase.
  In Crimson, use K: phase 1 has the stock railgun and half the missiles, and in an ordinary mission enemy fire may
  never empty the first bar. For every weapon from take-off with all four bars, set unlock_all_weapons=true or fly
  Overdrive.
  To begin in a later phase, in either version, set start_phase in config.lua. start_phase=4 gives you all of phase 4
  from take-off, but only the last health bar. In Overdrive that includes the overload, and kills give health back from
  the start, but you have no phase changes, with their shock waves and instant reloads.
  Each bar holds 750 health, the boss's value on Mercenary. On Easy, Normal and Hard he has 250, 400 and 500, and less
  in phase 4. The stock aircraft has 100. phase_health in config.lua sets the four bars; Overdrive's overload and the
  health for kills adapt to the last one.
  The aircraft shows its phase: the afterburner burns gold, then orange, red and crimson, and grows to twice its length.
  From phase 2 a glow lights the tail and the cockpit, amber at first and crimson in the end. In phase 4 the aircraft
  trails smoke. A phase change comes with a burst of light at both fins, an explosion on the airframe and a burst of
  vapour, and the view widens for a moment.
  Phase 4 begins with three explosions and the boss's own sound.
  The aircraft wears the boss's dark red livery in place of the standard one. Another livery that you choose in the
  hangar stays.

HUD
  PHASE 1 to 4     Above the health bar: white, amber, orange, crimson. During an overload OVERLOAD and the seconds it
                   will last without a kill. SAFE 6 in front of it: no damage for 6 more seconds after a phase change.
  Line below it    What your extra keys do, with the key in brackets as set in config.lua (key names longer than two
                   characters are left out), and OK or the seconds until it is ready. [G] C-ORB: Cordium spheres. [B]
                   R-ORB: railgun spheres. In Crimson both appear from phase 3 on, and a > marks the type that slot 4
                   fires next. BACK for 2 s: the spheres have gone to your pursuers, or stay behind you.
                   [N] FLR for flares, or [N] AOA for the limiter, AOA ON while you hold it.
                   [K] PHASE 2: hold K for the next phase; at the start of a flight it has the colour of that phase and
                   takes turns with HOLD [K]. In Overdrive, PHASE 2+ with a plus says that more than half of the bar is
                   left, so K also makes everything ready, see Early change. In its phase 4, [K] OVERLOAD says that
                   you can start one, OVERLOAD and a number that you can in so many seconds, HP 50/62 that you have 50%
                   health and need 62%, and [K] END that you can end it.
                   BEAM takes the place of [K] while the empty beam charges to 20. K works all the same.
  In reach?        Three weapons have no lock-on box, so the HUD tells you when an enemy is in reach. RG, C-ORB and
                   R-ORB are dim while there is none: for the RG within 8 km and 25 degrees of the nose, for the
                   spheres within 9 km and 60 degrees, or the selected target anywhere within 9 km, or an aircraft
                   within 4 km behind you. They can be fired all the same. In Overdrive the green nose symbol in the
                   middle turns orange when the beam or the gun would hit an enemy if you fired now. With the aim
                   assist off, RG is never dim.
  F5 notice        The module's label shows ASSIST OFF or ASSIST ON for 4 s. While the aim assist is off, the line below
                   the health bar begins with ASSIST OFF.
  F6 / F7 notice   In flight the module's label shows NEXT: CRMSN (Crimson), OVDRV (Overdrive) or STOCK for 4 s, the
                   version of your next flight.

SETTINGS
  CrimsonMk1\Scripts\config.lua holds the keys, health, damage, reload times, ammunition and counts. Restart the game
  after editing.
    start_mode='overdrive'     the version the game starts with: 'boss' (Crimson), 'overdrive' or 'stock'
    damage_scale=1             all of Crimson's boss weapons times this. The values just above it set each weapon; for
                               the boss's own damage per hit enter missile_damage=2.5, slug_damage=10,
                               sphere_damage=2 and trail_damage=3. Overdrive has a damage_scale of its own
    extra_hit_share=1          full damage also when a BML-U shot or a salvo of railgun spheres all hits one target
    aim_assist=false           the aim assist is off when the game starts; F5 still switches it
    start_phase=4              every flight begins in phase 4, on the last health bar; 2 and 3 work as well
    unlock_all_weapons=true    every boss weapon from phase 1, with 30 missiles per shot
    unlock_aircraft=false      the PW-Mk.I only after the campaign, at its price, also in Conquest, and not in
                               Frontline 59
    unlock_mercenary=false     Mercenary difficulty only after the campaign
    sound_volume=0             no sounds for launching spheres and strikes, as in the boss fight, for the RG's slugs
                               after the first, phase changes, shock waves, the overload and the ready beam
    phase_look=false           no glow, the stock afterburner, and no burst of light, explosion, vapour or wider
                               view at a phase change, nor smoke in phase 4
    phase_kick=0               the view does not widen at a phase change
    boss_livery=false          the standard livery stays
    overdrive={...}            all values of the Overdrive weapons; {a,b,c,d} holds the values for phases 1 to 4
  The overdrive part begins with a switch for each thing that Overdrive adds. All are on; change true to false to turn
  one off, for example splitting=false:
    beam                       the Cordium beam. Off: every module has Overdrive's gun, and the third module is called
                               Sentinels and only adds those
    orbital_strike             the ORS. Off: the stock STDM, and no slugs from orbit in an overload
    eubm                       the nuclear missile. Off: slot 4 is ORB and fires the two sphere types in turn, as in
                               Crimson
    splitting                  beam, shells and slugs split at Cordium spheres. Off: they pass straight through
    sentinels                  the beams from fin tips and wing tips. Off: none, whatever the module. With beam off as
                               well there is no third module
    flak_guard                 the flak that stops missiles and hurts close enemies when you have no sentinels.
                               Off: none
    flak_trail                 the flak bursts behind your flares. Off: plain flares
    shock_wave                 the blast around you at a phase change and an overload. Off: an early phase change still
                               makes every weapon ready
    overload                   holding K in phase 4. Off: K does nothing there

HOW CRIMSON DIFFERS FROM THE BOSS
  You keep the stock aircraft's STDM, which the boss does not have, and its gun: 10 damage per shell, 5 a second. The
  boss's is the gun of every AI fighter: 2 per shell, about 18 a second.
  He fights one opponent, you fight dozens. So your weapons hit about four times as hard as his: one railgun slug or
  three micro-missiles destroy a fighter, and so do two seconds inside a Cordium sphere, which burns twice as often.
  Your micro-missiles, slugs and spheres are shared out among the enemies. Slugs are aimed ahead of the target; his
  fly at the place where it is. The micro-missiles turn better and explode within 30 m of a target, his within a few
  metres. In phase 4 each sphere type has a reload of its own. The boss goes on firing them in turn. Your ammunition
  is limited, and the RG charges without the flash that announces the boss's burst. The blast that opens the boss's
  fourth phase is left out. The smoke of phase 4 leaves the tail instead of the wing, so that it does not cover your
  view.

TESTED
  Single-player campaign missions, the start of Frontline 59's first mission and of a first Conquest mission,
  keyboard. Gamepad and VR are untested.
  Heavy Units 1.6 works alongside this mod, in the campaign and in Frontline 59: its ships fly as usual, and the
  PW-Mk.I keeps everything described here.

This mod contains no game assets. Project Wingman belongs to Sector D2.
