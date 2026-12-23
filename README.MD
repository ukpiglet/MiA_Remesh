# [MiA] Remesh for XELUS - Remesh v1.3 StaticMeshes and textures

By Piglet 2026  https://discord.gg/xjvMaNBh53
A UT2004 mutator by Piglet that gives pickups and pickup bases a new look, using Xelus327's rather good meshes. 

Also configurable to use other meshes and pickups of your choice.

## What it can do as a mutator on existing maps

- Re-mesh pickups: health, shields, adrenaline, UDamage and ammo with mesh of your choice.
- Re-mesh pickup bases with meshes of your choice or hide them entirely.
- Put pickups you want, such as Xelus327's health and shield boxes in place of pickup chargers. With config any pickup base can be replaced with any pickup you create.

### With default configuration, webadmin switches to:

- Switch between hologram versions of some pickups.
- Replace adrenaline and mini health with candy canes.

## Installation

1. Copy `MiA_Remesh.u` to your `System` folder.
2. Copy `XELUS_VanillaHQ.usx` and `CandyCane.usx` to `StaticMeshes`.
3. Copy `XELUS_VanillaHQ_TEX.utx` to `Textures`.
4. Select **[MiA] Remesh** in the mutator list, or add it to the server command line:

```
?mutator=MiA_Remesh.MutRemesh
```

The XELUS meshes are from https://www.nexusmods.com/unrealtournament2004/mods/2404

## Settings

Change these in the mutator settings, in WebAdmin (under **ReMesh**) or in `MiA_Remesh.ini`. Changes take effect from the next map.

| Setting | Default | What it does |
|---|---|---|
| `Pickups` | True | Re-mesh pickups using the configured replacements |
| `PickupBases` | True | Re-mesh pickup bases using the configured replacements|
| `Lockers` | True | Re-mesh Lockers |
| `PickupBasesToPickup` | False | Put configured pickups in place of specific charger classes |
| `MediumHealthHolo` | False | Hologram for medium health (when using default config) |
| `ShieldHolo` | False | Hologram for the shield  (when using default config)|
| `SuperShieldHolo` | False | Hologram for the super shield  (when using default config)|
| `UDamageHolo` | False | Hologram for UDamage  (when using default config)|
| `CandyCanes` | False | Red canes for adrenaline, blue for mini health (when using default config)|
| `FlagBaseName` | "" | Package.staticmesh name of the staticmesh you want to use. Blank to leave bases unchanged |
| `FlagBaseDrawscale` | (unchanged) | DrawScale to use for the staticmesh you specivied. Zero to leave as per stock base drawscale |
| `FlagBasePrePivotZ` | (unchanged) | Z height to adjust the static mesh. Zero to leave at the mesh's pivot point. Set positive value to move down and negative to move up|
| `FlagBaseAmbientGlow` | (unchanged) | AmbientGlow value for the static mesh. Zero to 255|
| `Debug` | False | Reserved for future use |


## Example setups


A `MiA_Remesh.ini` for Christmas:

Note: AS_Decos.ExplodingBarrel has pivot point half way down the mesh, so by default is half buried in the ground. Used raised 10 units up it looks like a pot when Christmas tree flag replacement is done.

```ini
[MiA_Remesh.MutRemesh]
Pickups=True
CandyCanes=True

FlagBaseName=AS_Decos.ExplodingBarrel
FlagBaseYawOffset=16384
FlagBaseDrawscale=1.000000
FlagBaseAmbientGlow=100
FlagBasePrePivotZ=-5.0
...
```

Holograms and box pickups:

```ini
[MiA_Remesh.MutRemesh]
PickupBasesToPickup=True
MediumHealthHolo=True
ShieldHolo=True
SuperShieldHolo=True
UDamageHolo=True
```

## Advanced configuration

There are three lists. Each entry is one line in the `[MiA_Remesh.MutRemesh]` section.

**If you edit a list, include every entry you want to keep**, as your list replaces the default one.

### PickupChanges: new pickup meshes

```ini
PickupChanges=(PickupClassName="XPickups.AdrenalinePickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPAdrenaline')
PickupChanges=(WildClass="SuperDuperHealthPack",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPHealthSuper',bNoGlow=True)
```

- `PickupClass`: the exact class pickup to change, or:
- `WildClass` : the pickup Class name - for example "SuperDuperHealthPack" for an embedded MyLevel.SuperDuperHealthPack
- `NewMesh`: optional, specifies its new mesh.
- `NewMat`: optional, specifies its new material.
- `Drawscale`: optional, sets the draw scale of the new mesh
- `DrawScale3D`: optional, sets the 3d scale of the new mesh
- `bNoGlow=True`: optional, turns off the pickup's glow.


**Keep the first six entries in this order** if you use the candy cane or hologram settings:

1. Adrenaline
2. Mini health
3. Medium health
4. Shield
5. Super shield
6. UDamage

Those settings override the mesh in the matching line.

### PickupBaseChanges: new base meshes

```ini
PickupBaseChanges=(BaseClassName="XGame.HealthCharger",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerHealth",SpawnHeight=-1.0)
```

- `BaseClassName`: the base to change.
- `NewMeshName`: its new mesh. Use `""` to hide the base.
- `SpawnHeight`: height at which the pickup spawns. `-1.0` keeps the normal height.

Up to 32 entries are used.

### BaseWithPickupChanges: boxes on chargers

Used when `PickupBasesToPickup=True`.

```ini
BaseWithPickupChanges=(BaseClassName="XGame.HealthCharger",NewPickupName="MiA_Remesh.XELUS_HealthBox",RotateBy=8336)
BaseWithPickupChanges=(BaseClassName="XGame.ShieldCharger",NewPickupName="MiA_Remesh.XELUS_ShieldBox",RotateBy=0)
BaseWithPickupChanges=(BaseClassName="XGame.SuperShieldCharger",NewPickupName="MiA_Remesh.XELUS_ShieldSuperBox",RotateBy=0)
```

- `BaseClassName`: the base to change.
- `NewPickupName`: the pickup to spawn.
- `RotateBy`: turns the mesh. 16384 is a quarter turn. HealthChargers are rotated on most maps
- `bNoGlow=True`: optional, turns off the glow.

The charger itself stays in the map, hidden. Its own pickup is turned off.

To turn off the glow for Xelus327's meshes, it is better to use `XELUS_HealthBoxNoGlow`, `XELUS_ShieldBoxNoGlow` or `XELUS_ShieldSuperBoxNoGlow` as the `NewPickupName`, instead of `bNoGlow=True`.


## Credits

- Mutator: Piglet, 2026. Discord: https://discord.gg/xjvMaNBh53
- Meshes: Xelus327. https://forums.nexusmods.com/profile/127389833-xelus327/



