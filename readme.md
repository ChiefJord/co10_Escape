# Arma 3 Mission: Co10 Escape

This Arma3 mission is the official successor of the original Escape mission from Arma 2, which was the first of its kind. The name is always prefixed with "co10" to differentiate it from the "Escape from XXX" missions that were released with Arma 3 by Bohemia Interactive.

## Overview

In this mission, you and your squad have been captured by enemy forces during a covert operation to gather intelligence on their presence ahead of a planned invasion. You're now being held captive and awaiting interrogation by high ranking enemy officers. However, loyal locals have hidden a stash of weapons in your prison, and it's up to you to retrieve them, overcome your guards, and escape. Once you're out, your objective is to find a map of the area, make contact with friendly forces, and reach the designated evacuation zone.

The mission is fully dynamic, meaning that every playthrough will be different. It's also quite challenging and designed to be played more than once.

## About the Mission

Escape was originally developed by Engima of Östgöta Ops for ArmA2. When ArmA3 was released, Vormulac and HyperZ made the effort to port the mission over to ArmA3. From that point on, Captain P. Star and Scruffy improved and fixed the mission to its current state. 
Most of the scripts have been replaced and updated to A3 standards and many new features and submodules where added.
At this point Escape is mostly rewritten

The last official release was 1.10.



## Available Versions

The mission is available with the following mod configurations:

- Vanilla
- Vanilla Apex
- CUP
- GM
- SOGPF
- SPE
- RHS (outdated)

The mission is available on the following terrains (with the mods above when applicable):

- Altis
- Stratis
- Tanoa
- Malden 2035
- Bornholm
- Chernarus
- Chernarus (Summer)
- Podagorsk
- Panthera
- Panthera (Winter)
- Isla Duala
- Lingor
- Dingor
- Abramia
- Sahrani
- United Sahrani
- Celle
- Takistan
- Porto
- Thirsk
- Thirsk (Winter)
- Capraia
- Clafghan
- Al Rayak
- Lythium
- Fallujah
- Esseker
- Australia
- Everon (CUP)
- Malden (CUP)
- Kolgujev (CUP)
- Nogova (CUP)
- Beketov
- Isles of Cumbrae
- Schwemlitz
- Diyala
- Kastellorizo
- Valtatie 5
- and more...

## Installation

**Warning:** This repository is bleeding edge development. While it is most up-to-date with new features, there may be bugs or some versions may even be unplayable.

You can find the newest packed version ready for use on your server mpmissions-folder here: http://co10esc.anzp.de/


To pack and install the mission on your own, follow these steps:

1. Clone the repository with `git clone <repo_url>`
2. Run `git submodule update --init --recursive` in the repository folder to fetch the revive submodule
3. Navigate to subfolder "Editing_and_Porting\Tools\Compiler" of the repository.
4. Start "EscapeCompiler.exe"
5. Select the repository folder (the folder with "Editing_and_Porting", "Code", "Configs",... folders in it).
6. Select the output folder.
7. Wait until all mission pbos are extracted to that folder (takes a few seconds as there are above 1000 individual missions in escape).
8. After completion the build folder will open. Copy all relevant missions to your local or server's mpmissions folder.

**Note:** Make sure that the server and all clients have the corresponding mods and terrains installed in order to play the mission.


For the old compilation method you may run `compile.py` from the main folder but this fole is depreciated

## Custom Fork Changes

This fork adds gameplay variety and AI/vehicle improvements:

### New Features & Parameters
- **BIS Native Revive / Legacy Revive toggle** (`A3E_Param_ReviveSystem`, default: `BIS Native Revive`): Switch between Arma 3's native BIS Revive (anyone can revive, no FAK required, infinite bleedout) and `Legacy AT_Revive` (ignored if ACE Medical is loaded).
- **Damaged low-fuel offroad near starting prison** (`A3E_Param_StartVehicle`, default: `Disabled`): Spawns an empty `C_Offroad_01_F` with 3–7% fuel and 40–65% damage near the prison.
- **Split-cell prison start** (`A3E_Param_SplitStart`, default: `Disabled`): Places 2 secondary holding cells 120–200 m from the main prison and distributes players across them.
- **ComCenter hack counterattack** (`A3E_Param_ComCenterCounterattack`, default: `Enabled`): Starting a ComCenter hack dispatches an Attack Helicopter plus either a Reinforcement Truck (750–1200 m away) or a Drop Chopper with paratroopers.
- **SearchLeader ahead-of-vector ambush** (`A3E_Param_AheadAmbush`, default: `Enabled`): Deploys a 2-man stealth recon team 450–650 m ahead of the players' movement vector.
- **Random supply drops** (`A3E_Param_SupplyDrops`, default: `Enabled`): Paradrops either a stocked supply crate (weapons, AT, medkits, toolkit, grenades, smokes, maps/compasses) or a light armored vehicle with gear, marked with green smoke and a map marker, attracting nearby patrols.
- **Compromised ambush extraction LZ** (`A3E_Param_CompromisedLZ`, default: `Random (35%)`): Primary LZ can be an enemy ambush with a destructible/sabotageable comms jammer; destroying it reveals the backup extraction LZ, and popping smoke at extraction can trigger a final QRF wave.
- **Enemy radio intercepts** (`A3E_Param_RadioIntercepts`, default: `Sightings only`): Players carrying a radio (`ItemRadio` / TFAR / ACRE) receive intercepts when enemies start/finish calling in a sighting (plus optional Artillery/CAS warnings).
- **Player Fatigue & Stamina** (`A3E_Param_DisableFatigue`, default: `Disabled`): Disables Arma 3 fatigue and stamina for all players on join and respawn.
- **Custom Feature Trigger Log (Admin Chat)** (`A3E_Param_FeatureDebugChat`, default: `Disabled`): Prints `[Feature Log]` chat notifications to the admin/host when custom features without built-in chat messages trigger (start vehicle, split-cell start, ComCenter counterattack, ahead ambush, compromised LZ, separate CAS runs, and smoke mortar marking).
- **Corpse & wreck limits** (`A3E_Param_CorpseLimit`, default: `50`; `A3E_Param_WreckLimit`, default: `10`): Enables engine and Chronos corpse/wreck cleanup with `300 s` minimum age and `50 m` player-proximity protection.

### AI & Vehicle Tweaks
- **Armored traffic & combat engagement:** Raised `A3E_MaxMilitaryTrafficGroups` (`3` → `5`, `+2` after ComCenter hack), balanced traffic sides (50/50 OPFOR/Ind), increased armored vehicle odds, and made traffic switch to `SAD` (`COMBAT`) for at least 30s when engaging instead of driving away.
- **Side weighting:** Updated Infantry Patrols and Roadblocks to 40% primary enemy / 60% Independent.
- **Detection, radio & `SAD` behavior:** Replaced map-wide detection triggers with a `knowsAbout >= 2.5` check, removed the close-range `isHidden` blocker (units move to cover up to 5s before the 10s call), and updated `SAD` squads to track the newest Known Position, anchor in cover once in combat, and return to `PATROL` if `> 1300 m` away.
- **Separate CAS runs:** Added an independent CAS jet cooldown (`360s`, gun/missile/bomb with automatic weapon fallback and no AI `FLEE`) alongside the existing artillery/mixed-CAS roll.
- **Smoke & night flare mortar marking:** Added a separate SearchLeader mortar fire mode (`"SMOKE"`, `240s` cooldown, `30s` sighting threshold, `25 m` dispersion preferring white smoke) that fires 6 smoke rounds (plus flares at night) to mark reported positions without affecting HE artillery cooldown or causing nearby enemies to flee.

### Building Single Maps on Linux (`compile.py`)
`compile.py` now supports filtering and native Linux `armake2` packing:
```bash
python3 compile.py --island Fjord --mod CUP
```
Flags: `--island`, `--mod`, `--packer`, `--no-pack`, `--missions-only`.

## Credits

- Original Mission (Arma2) by Engima of Östgöta Ops.
- Mission ported to Arma3 by Vormulac and HyperZ.
- Continued development, rewrite of codebase and new features by Captain P. Star and Scruffy.
- (most) Island ports and unit configs by Scruffy.
- Mission-compiler by Captain P. Star
- Additional scripting and fixing by abelian, dystopian1, FrozenLiquidity, Cyprus, DPM.
- Magrepack by outlawed.
- Additional ports and configs by SurvivorOfZeds (IFA3+LEN), Nils5940 (IFA3), CRCError1970 (Malden and Kolgujev), and supercereal4 (Malden 2035).
- Testing: Maikeks, Darcy, Memphis Belle, Aurelia, Freshman, Roy, and many more.

## License

This mission is released under the [APL-SA license](https://www.bohemia.net/community/licenses/arma-public-license-share-alike) with the addition to release forks of this mission clearly marked as such.
For this it is sufficient to rename your mission by adding your tag or server and changing the version string in define.hpp.

## Feedback

Please post bugs and feedback in our Gitlab at the [Github bugtracker](https://github.com/CaptainPStar/co10_Escape/issues)<br>
You can join us at our Discord server at https://discord.gg/0kV3JvVEhmnMfmq1
