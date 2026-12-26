CRIMSON MK.I - the final boss's PW-Mk.I, and an Overdrive version
Version 1.3.1, for Project Wingman 2.1.1A

Your PW-Mk.I gets the weapons, phases and health of the final boss, or a fan-made loadout that goes further. The mod is
a UE4SS script. It changes no game files, and it leaves every other aircraft alone.

REQUIRES
  UE4SS 4.0.0 or newer (https://github.com/UE4SS-RE/RE-UE4SS/releases)

INSTALL
  1. Install UE4SS in  ProjectWingman\Binaries\Win64
  2. Copy the CrimsonMk1 folder into  ProjectWingman\Binaries\Win64\ue4ss\Mods
  3. In the hangar choose the PW-Mk.I. It is there from the first mission, in the campaign and in Frontline 59.
  To update, replace the folder. You can keep your own config.lua: settings it lacks take their default values.
  To uninstall, delete the CrimsonMk1 folder.

THE AIRCRAFT IN THE HANGAR
  You need not finish the campaign or buy the aircraft. It is only lent: it cannot be sold, and when you leave the
  hangar your save goes back to what you really bought. If you buy another aircraft and quit the game while still in
  the hangar, the save may keep the PW-Mk.I as bought. unlock_aircraft=false in config.lua turns the loan off.
  Conquest works the same way: the PW-Mk.I costs no points there. Until you have finished the campaign, it leaves the
  list when you buy another aircraft; open the hangar again to get it back.
  Two campaign missions follow straight on from the one before, without a hangar. You keep the aircraft you chose for
  that one, so the PW-Mk.I carries over.

CHOOSE A VERSION
  F7   Crimson, the boss's version, on or off
  F6   Overdrive on or off
  With both off you fly the stock PW-Mk.I. The keys work in the menus, the hangar and in flight, and apply to the next
  flight. The hangar shows CRIMSON or OVERDRIVE under the aircraft's name, and Conquest's map shows CRMSN or OVDRV
  behind it. The game starts with Crimson, so F7 turns that off.
  For Overdrive, the hangar's module list has a third entry, Cordium beam. It decides about gun and sentinels:
    Flares or AoA limiter    a stronger gun with real shells, no sentinels
    Cordium beam             the Cordium beam in place of the gun, and sentinels; the module key works the flares
  The Cordium beam is chosen at first; the mod remembers what you choose, also after a restart. Everything else is
  the same, and you always have both flares and AoA limiter (see N below).

CRIMSON WEAPONS
  BML-U            From phase 1. A stream of 15 micro-missiles that explode when they pass within 30 m of a target.
                   The selected target gets as many as it takes to destroy it, the next enemies ahead get the rest.
                   Missiles whose target is gone turn to another one. They fly about 4.5 km. 5 s reload, 200 shots.
  RG               From phase 2. A warning flash, then a burst of 6 railgun slugs that lead your target. 5.3 s reload,
                   120 shots. Point the nose within 25 degrees of the target; slugs reach 7.6 km. An enemy gets up to
                   twice the slugs it should take to destroy it, the next ones ahead get the rest; a distant fighter,
                   which dodges most slugs, gets the whole burst. Slugs left over, or with nobody in reach, fan out
                   around the nose in a cone. In phase 1 it is the stock railgun.
                   Each slug leaves a trail that hurts enemies who fly into it for 6 s, as the boss's trails hurt you.
  Cordium spheres  From phase 3. 7 spheres fly to the enemies ahead, open after 4 s and burn everything inside for 10 s;
                   they shrink during the last 4 s.
                   Enemies close together share a sphere; the spare ones open around them.
  Railgun spheres  From phase 3. 9 spheres fly out and fire 5 aimed slugs each, 45 in all, with trails as above.
                   Three of five go to the selected target until it has enough, the others to the enemies around it.
                   Both sphere types share one 18.5 s reload in phase 3. In phase 4 each has its own.
  Ships, airships  The game protects the hull as long as a turret stands, except from railgun slugs. For the RG, point
                   the nose at the hull itself: the burst then strikes the hull, whatever you have selected, and one
                   burst can destroy a cruiser or an air cruiser. The other weapons of this version have to destroy
                   the turrets first, then the hull. Airships that bring up new turrets in stages, as in Frontline
                   59's last mission, keep that protection.
  ORB, slot 4      From phase 3 the fourth weapon slot fires the two sphere types in turn. Its number shows how many
                   are ready.

OVERDRIVE WEAPONS (all of them from take-off, the starred ones stronger in each phase)
  Gun *            With the flares or the AoA limiter chosen. The game's own shells fly twice as fast and without drop,
                   and lead an enemy within 3 degrees of the nose and 3 km. Each shot is 2 shells, 3 in phase 2 and 4
                   from phase 3 on, 5 shots a second.
  Cordium beam *   With that module, in place of the gun. It reaches 4 km and bends up to 5 degrees to a target. It
                   burns for 4 s and recharges in 8 s; the gun's ammunition number shows the charge. Over the last 20 it
                   gets narrower. When it is empty, wait until BEAM in the line below the health bar has gone from 0 to
                   20 and press again; a short, high sound tells you when.
                   By phase 4 it is three times as wide, burns for 8 s and recharges in 4 s.
  ORS              Replaces the STDM. Five heavy slugs fall on the target from 3 km above it. Those that it does not
                   need go to other enemies within 1.5 km of it.
                   It reaches 8 km. 60 strikes, 8 s reload. Its slugs go through the protection of a hull too: one
                   strike on a turret can destroy a whole cruiser or air cruiser.
  BML-U            The boss's stream with 24 stronger missiles and a 60 m fuse.
  RG               The boss's burst. Its slugs split at Cordium spheres too, see below, as far as they fly (7.6 km).
  EUBM, slot 4     The game's unused nuclear missile. Select it and fire it like any missile; it flies to the target you
                   selected, or without one to an enemy ahead, close ones first, and reaches about 8 km. If its target
                   is destroyed on the way, it turns to the nearest enemy within 3 km of there. The blast hits every
                   enemy within 1.5 km and destroys the enemy missiles there; a thin circle marks that distance
                   for a moment. A ship goes down with its turrets in one blast.
                   4 missiles, 30 s reload. It cannot hurt you or your allies. The screen turns white and then orange
                   with the flash and clears after about 10 s; the sound follows, later the farther away the blast is.
  Spheres          Both types, each with its own reload. The beam and every railgun slug split at an open Cordium
                   sphere that they pass through: short beams jump from it to the three nearest enemies around it, up
                   to 1.8 km away. The beam does so all the time it is in the sphere, a slug of the RG or the ORS once,
                   and those of the railgun spheres up to three times a second. So launch both types together (G and
                   B): the Cordium spheres open just before the railgun spheres fire through them.
  Sentinels *      With the Cordium beam chosen. Beams from the two fin tips that hit enemies within 2 km and shoot
                   down missiles aimed at you.
                   They take the nearest enemy; one behind you counts as half as far away. A beam that stops a
                   missile is blue-white.
                   Each fires every 2 s and stops a missile every 5 s. In phase 4 the wing tips add two more, and
                   each of the four fires every 1.2 s and stops a missile every 2 s.
  OVERLOAD         Phase 4 only: hold K for half a second to burn your last health bar, 30 a second, for everything the
                   aircraft has. All weapons and the flares are ready at once and reload three times as fast. The beam
                   turns red, needs no charge, reaches 6 km, does twice the damage and jumps from the enemies it burns
                   to others within 1 km of them; at a Cordium sphere it splits to six enemies instead of three. Each
                   sentinel fires every 0.4 s, up to 3 km. Every 1.5 s two slugs fall from orbit on your target, or on
                   the enemy nearest to your nose. A shock wave marks the start and the end.
                   Everything you destroy in phase 4, overload or not, gives health back: 25 for a fighter, 10 for a
                   vehicle, 15 for a turret, more for heavy targets. In a crowd the overload keeps itself going.
                   It stops at half of the health bar, or when you press K again after at least 3 s, and the next one
                   is ready 10 s later. It needs 62% of the bar to start. Without a kill a full bar lasts 12.5 s. The
                   gun's ammunition number shows how much health is left for it.
                   Without the beam, the gun does twice the damage, uses no ammunition and goes through the protection
                   of hulls.
  Flak trail *     From phase 2 your flares, on either key, also leave 6 to 10 flak bursts behind the tail. They hurt
                   pursuers and stop missiles that fly into them.
  Shock wave       Every phase change destroys the enemy missiles within 1.5 km, does 30 damage to enemies within 600 m
                   and refills the beam.
  Early change     Hold K with more than half of the health bar left, and the phase change also makes every weapon, both
                   sphere types and the flares ready at once. Its shock wave does 60 damage, enough for a fighter, up to
                   1 km away. So you can fire everything, hold K and fire everything again. A charging sound and a red
                   shock wave, with explosions where its damage ends, tell you that you got it. With less health left,
                   K only starts the next phase and the wave is purple.

KEYS (all but 4 can be changed in config.lua)
  G                Cordium spheres
  B                Railgun spheres
  4                The game's own key for the fourth weapon slot: ORB in Crimson, EUBM in Overdrive.
                   It selects the weapon, the missile button fires it. If another mod already puts a weapon there,
                   that weapon stays, and ORB and EUBM are missing. G and B still fire the spheres.
  N / mouse thumb  The module you did not equip: flares every 7 s, or the AoA limiter while held.
                   The normal module key keeps working the one you equipped, so you have both.
  K, held 1 s      Give up the current health bar and start the next phase. In Overdrive see Early change above, and in
                   its phase 4 OVERLOAD
  F6, F7           Choose the version (see above)

PHASES AND HEALTH (both versions)
  You have four full health bars, as the boss does on Mercenary. Emptying a bar, or holding K, starts the next phase with
  a full bar and 4 s without damage. Emptying the fourth bar destroys the aircraft. So does the ground in any phase.
  Each bar holds 750 health, the boss's value on Mercenary (250 on Easy, 400 on Normal, 500 on Hard). The stock
  aircraft has 100.
  The aircraft shows its phase: from phase 2 lights on the fin tips, redder in each phase. With sentinels the fin tips
  glow white in phase 1 already, because they fire from there. The afterburner burns gold, then orange, red and crimson,
  and grows to twice its length. From phase 2 a glow lights the tail and the cockpit, amber at first and crimson in the
  end. In phase 4 the aircraft trails smoke. A phase change comes with a burst of vapour, and the view widens for a
  moment.
  The aircraft wears the boss's dark red livery in place of the standard one. Another livery that you choose in the
  hangar stays.

HUD
  PHASE 1 to 4     Above the health bar: white, amber, orange, crimson. OVERLOAD during an overload.
  Line below it    What your extra keys do, with the key in brackets as set in config.lua (names longer than two
                   characters are left out), and OK or the seconds until it is ready.
                   [K] PHASE 2: hold K for the next phase. In Overdrive's phase 4, [K] OVERLOAD says that you can
                   start one, OVERLOAD and a number that you can in so many seconds. BEAM takes this place while the
                   empty beam charges.
                   [G] C-ORB: Cordium spheres. [B] R-ORB: railgun spheres. In Crimson both appear from phase 3 on,
                   and a > marks the type that slot 4 fires next.
                   [N] FLR for flares, or [N] AOA for the limiter, AOA ON while you hold it.

SETTINGS
  CrimsonMk1\Scripts\config.lua holds the keys, health, damage, reload times, ammunition and counts. Restart the game
  after editing.
    start_mode='overdrive'     the version the game starts with: 'boss' (Crimson), 'overdrive' or 'stock'
    damage_scale=1             the boss's exact damage for its four weapons; the default 2 suits a player who has to
                               clear whole missions. Overdrive has a damage_scale of its own
    unlock_all_weapons=true    every boss weapon from phase 1
    unlock_aircraft=false      the PW-Mk.I only after the campaign, at its price, also in Conquest, and not in
                               Frontline 59
    sound_volume=0             no sounds for launching spheres and strikes, as in the boss fight, nor for the ready beam
    phase_look=false           no lights and glow, the stock afterburner, no vapour and no wider view at a phase change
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
    splitting                  beam and slugs split at Cordium spheres. Off: they pass straight through
    sentinels                  the beams from fin tips and wing tips. Off: none, whatever the module. With beam off as
                               well there is no third module
    flak_trail                 the flak bursts behind your flares. Off: plain flares
    shock_wave                 the blast around you at a phase change and an overload. Off: an early phase change still
                               makes every weapon ready
    overload                   holding K in phase 4. Off: K does nothing there

HOW CRIMSON DIFFERS FROM THE BOSS
  You keep the stock aircraft's STDM, which the boss does not fire.
  Damage is doubled by default, and the micro-missiles have a proximity fuse, turn towards a target a little
  better, and share out their targets.
  No allied aircraft are called in, and the blast that opens the boss's fourth phase is left out.
  The smoke of phase 4 leaves the tail instead of the wing, so that it does not cover your view.

TESTED
  Single-player campaign missions, the start of Frontline 59's first mission and of a first Conquest mission,
  keyboard. Gamepad and VR are untested.
  Heavy Units 1.6 works alongside this mod, in the campaign and in Frontline 59: its ships fly as usual, and the
  PW-Mk.I keeps everything described here.

This mod contains no game assets. Project Wingman belongs to Sector D2.
