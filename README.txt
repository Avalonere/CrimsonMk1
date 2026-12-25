CRIMSON MK.I - the boss version of the PW-Mk.I, and an Overdrive version
Version 1.1.1, for Project Wingman 2.1.1A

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
  Two campaign missions follow straight on from the one before, without a hangar. You keep the aircraft you chose for
  that one, so the PW-Mk.I carries over.

CHOOSE A VERSION
  F7   Boss on or off
  F6   Overdrive on or off
  With both off you fly the stock PW-Mk.I. The keys work in the menus, the hangar and in flight, and apply to the next
  flight. The hangar shows BOSS or OVERDRIVE under the aircraft's name. The game starts with Boss.

BOSS WEAPONS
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
                   Both sphere types share one 18.5 s reload in phase 3. In phase 4 each has its own.
  ORB, slot 4      From phase 3 the fourth weapon slot fires the two sphere types in turn. Its number shows how many
                   are ready.

OVERDRIVE WEAPONS (all of them from take-off, the starred ones stronger in each phase)
  Gun *            A Cordium beam that reaches 4 km and bends up to 5 degrees to a target. It burns for 4 s and recharges
                   in 8 s; the gun's ammunition number shows the charge. When it is empty, wait for 20 and press again.
                   By phase 4 it is three times as wide, burns for 8 s and recharges in 4 s.
  ORS              Replaces the STDM. Five heavy slugs fall on the target from 3 km above it.
                   It reaches 8 km. 60 strikes, 8 s reload.
  BML-U            The boss's stream with 24 stronger missiles and a 60 m fuse.
  RG               The boss's burst.
  EUBM, slot 4     The game's unused nuclear missile. Select it and fire it like any missile; it flies to the target
                   you selected, or without one to an enemy ahead, close ones first, and reaches about 8 km. The blast
                   hits every enemy within 1.5 km; a ring of light marks that distance. 4 missiles, 30 s reload. It
                   cannot hurt you or your allies. The screen turns white and then orange with the flash and clears
                   after about 10 s; the sound follows, later the farther away the blast is.
  Spheres          Both types, each with its own reload.
  Sentinels *      Beams from the two fin tips that hit enemies within 2 km and shoot down missiles aimed at you.
                   Each fires every 2 s and stops a missile every 5 s; in phase 4 every 0.8 s and every 2 s.
  Flak trail *     From phase 2 your flares, on either key, also leave 6 to 10 flak bursts behind the tail. They hurt
                   pursuers and stop missiles that fly into them.
  Shock wave       Every phase change destroys the enemy missiles within 1.5 km, hurts enemies within 600 m and refills
                   the beam. Holding K gives up a health bar for that and for the stronger weapons.

KEYS (all but 4 can be changed in config.lua)
  G                Cordium spheres
  B                Railgun spheres
  4                The game's own key for the fourth weapon slot: ORB in the boss version, EUBM in Overdrive.
                   It selects the weapon, the missile button fires it. If another mod already puts a weapon there,
                   that weapon stays, and ORB and EUBM are missing. G and B still fire the spheres.
  N / mouse thumb  The module you did not equip: flares every 20 s, or the AoA limiter while held.
                   The normal module key keeps working the one you equipped, so you have both.
  K, held 1 s      Give up the current health bar and start the next phase
  F6, F7           Choose the version (see above)

PHASES AND HEALTH (both versions)
  You have four full health bars, as the boss does. Emptying a bar, or holding K, starts the next phase with a full bar
  and 4 s without damage. Emptying the fourth bar destroys the aircraft. Flying into the ground does so in any phase.
  Each bar holds 750 health, the boss's value on Mercenary. The stock aircraft has 100.
  The aircraft shows its phase: from phase 2 lights on the fin tips, from phase 3 also on the wing tips, larger and
  redder in each phase. Overdrive's fin tips glow white in phase 1 already, because its sentinels fire from them. The
  afterburner burns gold, then orange, red and crimson, and grows to twice its length. From phase 2 a glow lights the
  tail and the cockpit, amber at first and crimson in the end. In phase 4 the aircraft trails smoke. A phase change
  comes with a burst of vapour, and the view widens for a moment.
  The aircraft wears the boss's dark red livery in place of the standard one. Another livery that you choose in the
  hangar stays.

HUD
  PHASE 1 to 4     Above the health bar: white, amber, orange, crimson.
  Line below it    The extra weapons, each with OK or the seconds until it is ready: C-ORB (Cordium spheres), R-ORB
                   (railgun spheres), and the module on your second key: FLR for flares, or AOA for the limiter, AOA ON
                   while you hold it.

SETTINGS
  CrimsonMk1\Scripts\config.lua holds the keys, health, damage, reload times, ammunition and counts. Restart the game
  after editing.
    start_mode='overdrive'     the version the game starts with: 'boss', 'overdrive' or 'stock'
    damage_scale=1             the boss's exact damage; the default 2 suits a player who has to clear whole missions.
                               Overdrive has a damage_scale of its own
    unlock_all_weapons=true    every boss weapon from phase 1
    unlock_aircraft=false      the PW-Mk.I only after the campaign, at its price, and not in Frontline 59
    sound_volume=0             no launch sounds for spheres and orbital strikes, as in the boss fight
    phase_look=false           no lights and glow, the stock afterburner, and no show at a phase change
    phase_kick=0               the view does not widen at a phase change
    boss_livery=false          the standard livery stays
    overdrive={...}            all values of the Overdrive weapons; {a,b,c,d} holds the values for phases 1 to 4

HOW THE BOSS VERSION DIFFERS FROM THE BOSS
  You keep the stock aircraft's STDM, which the boss does not fire.
  Damage is doubled by default, and the micro-missiles have a proximity fuse, turn towards a target a little
  better, and share out their targets.
  No allied aircraft are called in, and the blast that opens the boss's fourth phase is left out.
  The smoke of phase 4 leaves the tail instead of the wing, so that it does not cover your view.

TESTED
  Single-player campaign missions and the start of Frontline 59's first mission, keyboard. Gamepad, VR and Conquest
  are untested.

This mod contains no game assets. Project Wingman belongs to Sector D2.
