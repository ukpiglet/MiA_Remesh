//#==================================================================#
//#  Quick mut to use Xelus327's rather good meshes                  #
//#  By Piglet 2026  https://discord.gg/xjvMaNBh53                   #
//#  See: https://www.nexusmods.com/unrealtournament2004/mods/2404   #
//#  Added candycanes for use at Christmas                           #
//#  Yea. I know config could come from server to client. Lazy.      #
//#==================================================================#

class MutRemesh extends Mutator config(MiA_Remesh);

#exec OBJ LOAD FILE=XELUS_VanillaHQ_TEX.utx
#exec OBJ LOAD FILE=XELUS_VanillaHQ.usx
#exec OBJ LOAD FILE=CandyCane.usx

struct PickupChange
{
	var() class<Pickup> PickupClass;
	var() StaticMesh NewMesh;
	var() bool bNoGlow;
};

struct PickupBaseChange
{
	var() class<xPickupBase> BaseClass;
	var() StaticMesh NewMesh;
};

var array<PickupBaseChange> PickupBaseChanges;
var config array<PickupChange> PickupChanges;

// Temp hack as AmbientGlow is not replicating!
var String UnlitClassName[64];
var int UnlitClasses;

// Variables
var config bool Pickups, PickupBases, MediumHealthHolo, ShieldHolo, SuperShieldHolo, UDamageHolo, CandyCanes, Debug;

replication
{
	reliable if (Role == ROLE_Authority)
		Pickups, PickupBases, MediumHealthHolo, ShieldHolo, SuperShieldHolo, UDamageHolo, CandyCanes, Debug, 

		// Temp hack as AmbientGlow is not replicating!
		UnlitClasses, UnlitClassName;
}

simulated function PostBeginPlay()
{
	local int i;

	Super.PostBeginPlay();
	
	if(Level.NetMode != NM_Client)
	{
		log("###############################################");
		log("#      MiA_Remesh.RemeshMut                   #");
		log("###############################################");

		AddToPackageMap("XELUS_VanillaHQ_TEX");
		AddToPackageMap("XELUS_VanillaHQ");
		if (CandyCanes)
			AddToPackageMap("CandyCane");

		// Pick the required meshes
		if (CandyCanes)
		{
			PickupChanges[0].NewMesh=StaticMesh'CandyCane.Cane.Red';
			PickupChanges[1].NewMesh=StaticMesh'CandyCane.Cane.Blue';
		}

		if (MediumHealthHolo)
		{
			PickupChanges[2].NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPHealthMediumHologram';
			PickupChanges[2].bNoGlow=true;
		}

		if (ShieldHolo)
		{
			PickupChanges[3].NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldHologram';
			PickupChanges[3].bNoGlow=true;
		}

		if (SuperShieldHolo)
		{
			PickupChanges[4].NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldSuperHologram';
			PickupChanges[4].bNoGlow=true;
		}

		if (UDamageHolo)
		{
			PickupChanges[5].NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPUDamageHologram';
			PickupChanges[5].bNoGlow=true;
		}

		// Temp hack as AmbientGlow is not replicating!
		for (i=0; i < PickupChanges.Length; i++)
		{
			if (PickupChanges[i].bNoGlow)
			{
				UnlitClassName[UnlitClasses] = string(PickupChanges[i].PickupClass);
				UnlitClasses++;
			}
		}
	}
	else
	{
		// Replicate config variables to the client. Server only replicates them as true if set, not false
		Pickups = false;
		PickupBases = false;
		MediumHealthHolo = false;
		ShieldHolo = false;
		SuperShieldHolo = false;
		UDamageHolo = false; 
		CandyCanes = false;
		Debug = false;
	}
}

simulated function PostNetBeginPlay()
{
	if( Level.NetMode != NM_DedicatedServer)
	{
		if (PickupBases )
			UpdatePickupBases();

		// Temp hack as AmbientGlow is not replicating!
		SetTimer(3, false);
	}
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
	if( Pickups && Pickup(Other)!=None )
		UpdatePickup(Other);
	return true;
}

final function UpdatePickup( Actor P )
{
	local int i;

	for (i = 0; i < PickupChanges.Length; i++)
	{
		if (P.Class == PickupChanges[i].PickupClass)
		{
			if( P.StaticMesh != PickupChanges[i].NewMesh && PickupChanges[i].NewMesh!=None )
			{
				P.SetStaticMesh(PickupChanges[i].NewMesh);
				//P.AmbientGlow = 0; // Does not replicate
				Pickup(P).bOnlyReplicateHidden = false;
			}
			break;
		}
	}
}

// Temp hack as AmbientGlow is not replicating!
simulated function Timer()
{
	local Pickup P;
	local int i;

	ForEach AllActors(class'Pickup', P)
	{
		for (i = 0; i < UnlitClasses; i++)
		{
			if (string(P.Class) == UnlitClassName[i])
			{
				P.AmbientGlow = 0;
				break;
			}
		}
	}
}

simulated final function UpdatePickupBases()
{
	local xPickupBase X;
	local MyBase MB;
	local int i;

	if (PickupBases)
	{
		ForEach AllActors(class'xPickupBase', X)
		{
			if (X.bHidden)
				Continue;

			for (i = 0; i < PickupBaseChanges.Length; i++)
			{
				if (X.Class == PickupBaseChanges[i].BaseClass)
				{
					MB = Spawn(class'MyBase', X,, X.Location, X.Rotation);

					if (MB != None)
					{
						MB.SetStaticMesh(PickupBaseChanges[i].NewMesh);
						X.bHidden = True;
						X.SetDrawType(DT_None);
					}
					break;
				}
			}
		}
	}
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
	local byte Weight;

	Weight=10;

	Super.FillPlayInfo(PlayInfo);

	PlayInfo.AddSetting("ReMesh", "Pickups", "Re-Mesh Pickups", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "PickupBases", "Re-Mesh PickupBases", 0, Weight++, "Check");
	
	PlayInfo.AddSetting("ReMesh", "MediumHealthHolo", "Medium Health uses Holo", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "ShieldHolo", "Shield uses Holo", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "SuperShieldHolo", "SuperShield uses Holo", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "UDamageHolo", "UDamage uses Holo", 0, Weight++, "Check");
		
	PlayInfo.AddSetting("ReMesh", "CandyCanes", "Use CandyCanes", 0, Weight++, "Check");
	
	PlayInfo.AddSetting("ReMesh", "Debug", "Debug", 0, Weight++, "Check");
}

static event string GetDescriptionText(string PropName)
{
	switch (PropName)
	{
		case "Pickups":			return "Re-Mesh Pickups";
		case "PickupBases":		return "Re-Mesh PickupBases";
		case "Debug":			return "Debug on/off";
		case "MediumHealthHolo":
		case "ShieldHolo":
		case "SuperShieldHolo":
		case "UDamageHolo":
								return "Hologram versions, when using default mut configuration";
		case "CandyCanes":		return "CandyCanes - when using default mut configuration";
	}

	return Super.GetDescriptionText(PropName);
}

defaultproperties
{
	Pickups=True
	PickupBases=True
	Debug=False
	MediumHealthHolo=False
	ShieldHolo=False
	SuperShieldHolo=False
	UDamageHolo=False
	CandyCanes=False

// These are not config, as not currently replicated to the client where they are used
	PickupBaseChanges(0)=(baseClass=Class'XGame.ShieldCharger',NewMesh=StaticMesh'XELUS_VanillaHQ.PickupChargers.ChargerShield')
	PickupBaseChanges(1)=(baseClass=Class'XGame.UDamageCharger',NewMesh=StaticMesh'XELUS_VanillaHQ.PickupChargers.ChargerShield')
	PickupBaseChanges(2)=(baseClass=Class'XGame.SuperShieldCharger',NewMesh=StaticMesh'XELUS_VanillaHQ.PickupChargers.ChargerShield')
	PickupBaseChanges(3)=(baseClass=Class'XGame.HealthCharger',NewMesh=StaticMesh'XELUS_VanillaHQ.PickupChargers.ChargerHealth')
	PickupBaseChanges(4)=(baseClass=Class'XGame.NewHealthCharger',NewMesh=StaticMesh'XELUS_VanillaHQ.PickupChargers.ChargerHealth')
	PickupBaseChanges(5)=(baseClass=Class'XGame.SuperHealthCharger',NewMesh=StaticMesh'XELUS_VanillaHQ.PickupChargers.ChargerHealth')
	PickupBaseChanges(6)=(baseClass=Class'XGame.xWeaponBase',NewMesh=StaticMesh'XELUS_VanillaHQ.PickupChargers.ChargerWeapon')
	PickupBaseChanges(7)=(baseClass=Class'XGame.WildcardBase',NewMesh=StaticMesh'XELUS_VanillaHQ.Misc.JumpPad')

// These must remain in this order so that Candycane replacements work correctly. If you change these then don't use webadmin Candycane setting
	PickupChanges(0)=(PickupClass=Class'XPickups.AdrenalinePickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPAdrenaline')
	PickupChanges(1)=(PickupClass=Class'XPickups.MiniHealthPack',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPMiniHealth')

// These must remain in this order so that hologram replacements work correctly. If you change these then don't use webadmin Hssologram settings
	PickupChanges(2)=(PickupClass=Class'XPickups.HealthPack',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPHealthMedium')
	PickupChanges(3)=(PickupClass=Class'XPickups.ShieldPack',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShield')
	PickupChanges(4)=(PickupClass=Class'XPickups.SuperShieldPack',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldSuper')
	PickupChanges(5)=(PickupClass=Class'XPickups.UDamagePack',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPUDamage')
	PickupChanges(6)=(PickupClass=Class'XPickups.SuperHealthPack',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPHealthSuper')

	PickupChanges(7)=(PickupClass=Class'XWeapons.AssaultAmmoPickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoAssault')
	PickupChanges(8)=(PickupClass=Class'XWeapons.BioAmmoPickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoBio')
	PickupChanges(9)=(PickupClass=Class'XWeapons.FlakAmmoPickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoFlak')
	PickupChanges(10)=(PickupClass=Class'XWeapons.LinkAmmoPickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoLink')
	PickupChanges(11)=(PickupClass=Class'XWeapons.MinigunAmmoPickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoMinigun')
	PickupChanges(12)=(PickupClass=Class'XWeapons.RocketAmmoPickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoRockets')
	PickupChanges(13)=(PickupClass=Class'XWeapons.ShockAmmoPickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoShock')
	PickupChanges(14)=(PickupClass=Class'XWeapons.SniperAmmoPickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoLightningCell')
	PickupChanges(15)=(PickupClass=Class'UTClassic.ClassicSniperAmmoPickup',NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoSniper')

	bAddToServerPackages=True
	GroupName="Remesh"
	FriendlyName="[MiA] Remesh"
	Description="Replaces pickup bases and pickups with Xelus327's rather good meshes."
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
}
