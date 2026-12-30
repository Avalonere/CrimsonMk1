# Crimson Mk.I

[中文](README.zh-CN.md)

A UE4SS script mod for **Project Wingman** 2.1.1A. Your PW-Mk.I gets the weapons, phases and health of the campaign's final boss, or a fan-made loadout, Overdrive, that goes further. It changes no game files and leaves every other aircraft alone. (The pictures show the last boss's aircraft and weapons.)

**Download:** [Nexus Mods](https://www.nexusmods.com/projectwingman/mods/938) or [GitHub releases](https://github.com/Avalonere/CrimsonMk1/releases)

**Video:** [YouTube](https://youtu.be/ERrj49PhLss)

![The four phases](screenshots/01-four-phases.jpg)

| Crimson | Overdrive |
|---|---|
| ![Railgun spheres](screenshots/08-railgun-spheres.jpg) | ![Beam and railgun slugs split at Cordium spheres](screenshots/13-overdrive-splitting.jpg) |
| ![Railgun burst against an airship](screenshots/06-railgun-airship.jpg) | ![Overload](screenshots/17-overdrive-overload.jpg) |
| ![Railgun burst with no target ahead](screenshots/05-railgun-cone.jpg) | ![Cordium beam](screenshots/10-overdrive-beam.jpg) |
| Missile streams, railgun bursts, Cordium and railgun spheres, with counts, rates and health measured in the real fight on Mercenary | Cordium beam that splits at your spheres or a faster gun with real shells (your choice in the hangar), orbital strikes, a homing flak barrage, the game's unused nuclear missile, sentinel beams or an automatic flak guard, and a flak trail; in phase 4 an overload that burns your health for all of it at once |

## Install

1. Install [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS/releases) 4.0.0 or newer in `ProjectWingman\Binaries\Win64`.
2. Copy the `CrimsonMk1` folder from the zip into `ProjectWingman\Binaries\Win64\ue4ss\Mods`.
3. Choose the PW-Mk.I in the hangar. It is there from the first mission.

The game starts with Crimson, the boss's version, on. `F7` turns it off or on, `F6` Overdrive, from the next flight on. In flight, `F5` turns the aim assist of the railgun, the beam and the gun off or on at once. [README.txt](README.txt) describes the weapons, the keys and the main settings, and [config.lua](CrimsonMk1/Scripts/config.lua) explains each setting.

Tested in single-player campaign missions and at the start of Frontline 59 and Conquest, with the keyboard. Gamepad and VR are untested.

## In this repository

| Path | Content |
|---|---|
| `CrimsonMk1/Scripts/main.lua` | the Crimson version, phases, HUD, hangar |
| `CrimsonMk1/Scripts/overdrive.lua` | Overdrive's weapons |
| `CrimsonMk1/Scripts/config.lua` | settings; `defaults.lua` is its copy, made by `build.py` |
| `README.txt`, `README_CN.txt` | the manual in English and Chinese, both in the zip |
| `DESIGN.md` | why the mod behaves as it does, and how the less obvious parts work |
| `measurements.txt` | the raw numbers behind `DESIGN.md` |
| `build.py` | packs `release/CrimsonMk1-<version>.zip` |

## Use of AI

The code and the texts were written by an AI assistant (Claude) under the author's direction. The mod contains no AI-made pictures, sounds or models. The screenshots are captures of the game.

## Licence and credits

The code is under the [MIT licence](LICENSE). Project Wingman and everything visible in the screenshots belong to Sector D2; the repository contains no game assets. The idea of an orbital weapon comes from the CIF Experimental Weapons mod.
