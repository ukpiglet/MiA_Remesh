//#==================================================================#
//#  Quick mut to use Xelus327's rather good meshes                  #
//#  By Piglet 2026  https://discord.gg/xjvMaNBh53                   #
//#  See: https://www.nexusmods.com/unrealtournament2004/mods/2404   #
//#  Added candycanes for use at Christmas                           #
//#==================================================================#
class MutRemesh extends Mutator config(MiA_Remesh);
#exec OBJ LOAD FILE=XELUS_VanillaHQ_TEX.utx
#exec OBJ LOAD FILE=XELUS_VanillaHQ.usx
#exec OBJ LOAD FILE=MIA_CandyCane_TEX.utx
#exec OBJ LOAD FILE=MIA_CandyCane_SM.usx

// Used on server to create the RI. Used on client to store the found RI for use
var RemeshReplicationInfo RemeshRI;

struct PickupChange
{
	var string PickupClassName;
	var string WildClass;
	var StaticMesh NewMesh;
	var Material NewMat;
	var float Drawscale;
	var vector DrawScale3D;
	var bool bNoGlow;
};

struct BaseWithPickup
{
	var string BaseClassName;
	var string NewPickupName;
	var float RotateBy;
	var bool bNoGlow;
};

struct PickupBaseChange
{
	var string BaseClassName;
	var string NewMeshName;
	var float SpawnHeight;
};

struct ResolvedPickupBaseChange
{
	var class<xPickupBase> BaseClass;
	var StaticMesh NewMesh;
	var float SpawnHeight;
};

var ResolvedPickupBaseChange ResolvedPickupBaseChanges[32];
var int NumResolvedPickupBaseChanges;
// You can't have more than 32 bases without changing the arrays
var config array<PickupBaseChange> PickupBaseChanges;
var config array<BaseWithPickup> BaseWithPickupChanges;
var config array<PickupChange> PickupChanges;

// Variables
var config bool Pickups, PickupBases, Lockers, PickupBasesToPickup, MediumHealthHolo, ShieldHolo, SuperShieldHolo, UDamageHolo, CandyCanes, Debug;
var config string FlagBaseName;

var bool CTF;
var bool PickupBasesDone, FlagBasesDone;
var int FlagBaseCount;
var config int FlagBaseYawOffset, FlagBaseAmbientGlow;
var config float FlagBaseDrawscale, FlagBasePrePivotZ;

replication
{
	reliable if (Role == ROLE_Authority)
		CTF, PickupBases, Lockers, FlagBaseName, FlagBaseDrawscale, FlagBasePrePivotZ, FlagBaseYawOffset, FlagBaseAmbientGlow, Debug;
}

simulated function PostBeginPlay()
{
	local int i;
	Super.PostBeginPlay();

	if(Level.NetMode != NM_Client)
	{
		if (Level.Game.IsA('xCTFGame'))
			CTF = True;

		log("###############################################");
		log("#      MiA_Remesh.RemeshMut                   #");
		log("###############################################");

		AddToPackageMap("XELUS_VanillaHQ_TEX");
		AddToPackageMap("XELUS_VanillaHQ");
		if (CandyCanes)
		{
			AddToPackageMap("MIA_CandyCane_TEX");
			AddToPackageMap("MIA_CandyCane_SM");
		}

		// Just to save having to amend the .ini file with the server down for this with default ini. For most changes you'll need to edit the ini.
		// Pick the required meshes
		if (CandyCanes)
		{
			PickupChanges[0].NewMesh=StaticMesh'MiA_CandyCane_SM.v2_CandyCane';
			PickupChanges[0].NewMat=Shader'MIA_CandyCane_TEX.Cane.SH_v2_RedStripe';
			PickupChanges[1].NewMesh=StaticMesh'MiA_CandyCane_SM.v2_CandyCane';
			PickupChanges[1].NewMat=Shader'MIA_CandyCane_TEX.Cane.SH_v2_BlueStripe';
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
		RemeshRI = Spawn(class'RemeshReplicationInfo');
		if (RemeshRI == None)
			return;
		// Pickupbase changes replication to client
		RemeshRI.NumPickupBaseChanges = PickupBaseChanges.Length;
		if (RemeshRI.NumPickupBaseChanges > 32){
			log(name@"Warning, PickupBaseChanges > 32. Code change required to increase the replicationinfo array size");
			RemeshRI.NumPickupBaseChanges = 32;
		}
		for (i = 0; i < RemeshRI.NumPickupBaseChanges; ++i)
		{
			RemeshRI.SetPickupBaseChange(i,
				PickupBaseChanges[i].BaseClassName,
				PickupBaseChanges[i].NewMeshName,
				PickupBaseChanges[i].SpawnHeight
				);
		}
		// The server has finished populating the array.
		RemeshRI.bReplicationComplete = true;
	}
	else
	{
		// Runs on client. Server only replicates them as true if set, not false
		PickupBases = false;
		Lockers = false;
		Debug = false;
	}
}

simulated function PostNetBeginPlay()
{
	local bool TimerNeeded;

	// The mesh part is needed client side. The spawnheight is needed Serverside
	if (PickupBases)
		TimerNeeded=True;

	if (Lockers)
		UpdateLockers();

	if (FlagBaseName != "" && CTF)
		TimerNeeded = True;

	if (TimerNeeded)
		SetTimer(0.1, false);
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
	local int i;

	if (Other.IsA('xPickupBase'))
	{
		if (PickupBasesToPickup)
			for (i=0; i<BaseWithPickupChanges.length; i++)
			{
				if (String(Other.Class) == BaseWithPickupChanges[i].BaseClassName)
				{
					return ReplaceBaseWithPickup(xPickupBase(Other), BaseWithPickupChanges[i].NewPickupName, BaseWithPickupChanges[i].RotateBy, BaseWithPickupChanges[i].bNoGlow);
				}
			}
	}
	if( Pickups && Pickup(Other)!=None && !Other.IsA('UTWeaponPickup') )
		UpdatePickup(Pickup(Other));
	return true;
}

function bool ReplaceBaseWithPickup(xPickupBase Other, string aClassName, float someRotation, bool bNoGlow)
{
	local Pickup P;
	local class<Pickup> aClass;
	local rotator R;
	if ( aClassName == "" )
		return true;
	aClass = class<Pickup>(DynamicLoadObject(aClassName, class'Class'));
	if ( aClass != None )
	{
		R.Yaw = someRotation;
		P = Spawn(aClass,Other.Owner,Other.tag,Other.Location, Other.Rotation - R);
	}
	if (P != None)
	{
		if(bNoGlow)
			Spawn(class'PickupGlowFixer').Setup(P);
		Other.PowerUp = none;
		return false;
	}
	log(name@"Warning: Could not spawn a "$aClassName);
	return true;
}

final function UpdatePickup( Pickup P )
{
	local int i;
	local bool bChanged;

	for (i = 0; i < PickupChanges.Length; i++)
	{
		bChanged = false;
		if (   String(P.Class) == PickupChanges[i].PickupClassName
		    || (PickupChanges[i].WildClass != "" && string(P.Class.Name) == PickupChanges[i].WildClass )
		)
		{
			if( P.StaticMesh != PickupChanges[i].NewMesh && PickupChanges[i].NewMesh!=None )
			{
				if(PickupChanges[i].bNoGlow)
					Spawn(class'PickupGlowFixer').Setup(P);

				if (PickupChanges[i].Drawscale != 0.0f)
				{
					P.SetDrawScale(PickupChanges[i].Drawscale);
				}

				if (PickupChanges[i].DrawScale3D != vect(0,0,0))
				{
					P.SetDrawScale3D(PickupChanges[i].DrawScale3D);
				}

				if (PickupChanges[i].NewMesh != None)
					P.SetStaticMesh(PickupChanges[i].NewMesh);

				if (PickupChanges[i].NewMat != None)
				{
					// Offline
					P.Skins.Length = 0;
					P.Skins[0] = PickupChanges[i].NewMat;
					// Online
					P.RepSkin = PickupChanges[i].NewMat;
				}
				P.bOnlyReplicateHidden = false;
				bChanged = true;
			}
			break;
		}
	}

	if (Debug)
		if (!bChanged)
			log(name@" ******************* Did not change"@P.class);
}

simulated final function bool FindRemeshRI()
{
	if (RemeshRI != None)
		return true;
	foreach AllActors(class'RemeshReplicationInfo', RemeshRI)
		return true;
	return false;
}

simulated function timer()
{
	local int NumBaseClasses;

	// Update flag bases on the client, and rotate them to point to their opposite flag when done
	if (CTF && !FlagBasesDone && FlagBaseName != "" && Level.NetMode != NM_DedicatedServer)
	{
		UpdateFlagBases();
		if (!FlagBasesDone)
			SetTimer(0.1, false);
		else
			AimBases();
	}

	if (PickupBases && !PickupBasesDone)
	{
		if (RemeshRI == None && !FindRemeshRI())
		{
			//log(name@"Wait: Cannot find replicated pickup configuration");
			SetTimer(0.1, false);
		}
		else
			if (!RemeshRI.HasReceivedPickupBaseChanges())
			{
				//log(name@"Wait: replication has not completed");
				SetTimer(0.1, false);
			}
			else
			{
				NumBaseClasses = ResolvePickupBaseChanges();
				if (NumBaseClasses > 0){
					UpdatePickupBases();
					PickupBasesDone = True;
				}
			}
	}
}

// Note this will change all lockers and subclasses of locker. It could be changed to limit the range
simulated final function UpdateLockers()
{
	local WeaponLocker X;
	local xLocker XL;

	ForEach AllActors(class'WeaponLocker', X)
	{
		if (X.bHidden)
			Continue;

		XL = Spawn(class'xLocker', X,, X.Location, X.Rotation);

		if (XL != None)
			X.SetStaticMesh(None);
	}
}

simulated final function UpdateFlagBases()
{
	local xCTFBase FB;
	local StaticMesh SM;
	local vector HitLoc, HitNorm, End;

	SM = StaticMesh(DynamicLoadObject(FlagBaseName, class'StaticMesh', true));

	if (SM != None)
	{
		ForEach AllActors(class'xCTFBase', FB)
		{
			if (FB.bHidden)
				Continue;

			FB.Skins.Length = 0;
			FB.SetStaticMesh(SM);
			if (FlagBaseDrawscale != 0)
				FB.SetDrawScale(FlagBaseDrawscale);

			FB.PrePivot = vect(0,0,1) * (FlagBasePrePivotZ / FB.DrawScale);
			FB.AmbientGlow = FlagBaseAmbientGlow;

			End = FB.Owner.Location - vect(0,0,500);	// Trace down from the xRealCTFBase subclass owner as this is central (the FB is spawned with an offset prepivot)

			// Get its pivot point to the ground (note some pivot points are in very odd places!)
			if (Trace(HitLoc, HitNorm, End, FB.Owner.Location, false) != None) // false = trace world geometry, not ordinary actors
				FB.SetLocation(HitLoc);

			if( ++FlagBaseCount >= 2)	// If more than 2 then you can hope to be lucky in timing :D
				FlagbasesDone = True;
		}
	}
	else
	{
		log(name@"Error: Could not load static mesh: FlagBaseName="$FlagBaseName);
		FlagbasesDone = True; // to drop out
	}
}

// Start Rotate flag base meshes to face each other, using FlagBaseYawOffset as offset rotation to start

simulated function vector Flat(vector V)
{
    V.Z = 0;
    return V;
}

simulated function AimBases()
{
    local xRedFlagBase R;
    local xBlueFlagBase B, Best;
    local array<xBlueFlagBase> Used;
    local vector RedSum, BlueSum, Center, N, Point, Plane;
    local float Err, BestErr;
    local int i, NumRed, NumBlue;

    foreach AllActors(class'xRedFlagBase', R)
    {
        RedSum += Flat(R.Location);
        NumRed++;
    }
    foreach AllActors(class'xBlueFlagBase', B)
    {
        BlueSum += Flat(B.Location);
        NumBlue++;
    }
    if (NumRed == 0 || NumBlue == 0)
        return;

    Center = (RedSum + BlueSum) / (NumRed + NumBlue);
    N = Normal(BlueSum / NumBlue - RedSum / NumRed);

    foreach AllActors(class'xRedFlagBase', R)
    {
        Point = 2 * Center - Flat(R.Location);   // 180 degree symmetry
        Plane = Flat(R.Location) - 2 * ((Flat(R.Location) - Center) dot N) * N;   // mirror

        Best = None;
        foreach AllActors(class'xBlueFlagBase', B)
        {
            for (i = 0; i < Used.Length; i++)
                if (Used[i] == B)
                    break;
            if (i < Used.Length)
                continue;

            Err = FMin(VSize(Flat(B.Location) - Point), VSize(Flat(B.Location) - Plane));
            if (Best == None || Err < BestErr)
            {
                Best = B;
                BestErr = Err;
            }
        }

        if (Best != None)
        {
            Used[Used.Length] = Best;
            Face(R, Best);
            Face(Best, R);
        }
    }
}

simulated function Face(Actor From, Actor Target)
{
    local xCTFBase C;
    local rotator Rot;

    Rot = rotator(Flat(Target.Location - From.Location));
    Rot.Yaw += FlagBaseYawOffset;

    foreach DynamicActors(class'XGame.xCTFBase', C)
        if (C.Owner == From)
            C.SetRotation(Rot);
}

// End Rotate flag base meshes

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
			for (i = 0; i < NumResolvedPickupBaseChanges; i++)
			{
				// This bit is only effective client side
				if (X.Class == ResolvedPickupBaseChanges[i].BaseClass)
				{
					if(ResolvedPickupBaseChanges[i].NewMesh == None)
					{
						X.bHidden = True;
						X.SetDrawType(DT_None);
					}
					else
					{
						MB = Spawn(class'MyBase', X,, X.Location, X.Rotation);
						if (MB != None)
						{
							MB.SetStaticMesh(ResolvedPickupBaseChanges[i].NewMesh);
							X.bHidden = True;
							X.SetDrawType(DT_None);
						}
						else
							Break;
					}
					// This bit is only effective serverside as pickups are spawned there
					if (ResolvedPickupBaseChanges[i].SpawnHeight != -1.0f)
					{
						X.SpawnHeight = ResolvedPickupBaseChanges[i].SpawnHeight;
					}
					break;
				}
			}
		}
	}
}

// Copy info in from the replicated PickupBase data
simulated function int ResolvePickupBaseChanges()
{
	local int i;
	local string BaseClassName, NewMeshName;
	local float SpawnHeight;
	if (RemeshRI == None)
	{
		log(name@"Error RemeshRI not found");
		return 0;
	}
	for (i = 0; i < RemeshRI.NumPickupBaseChanges; i++)
	{
		RemeshRI.GetPickupBaseChange(i, BaseClassName, NewMeshName, SpawnHeight);
		ResolvedPickupBaseChanges[NumResolvedPickupBaseChanges].BaseClass = class<xPickupBase>(DynamicLoadObject(BaseClassName, class'Class', true));
		if (ResolvedPickupBaseChanges[NumResolvedPickupBaseChanges].BaseClass == none)
		{
			log(name@"Error: Cannot resolve BaseClass"@i@BaseClassName@" - ignoring");
			Continue;
		}
		if (NewMeshName != "")
		{
			ResolvedPickupBaseChanges[NumResolvedPickupBaseChanges].NewMesh = StaticMesh(DynamicLoadObject(NewMeshName, class'StaticMesh', true));
			if (ResolvedPickupBaseChanges[NumResolvedPickupBaseChanges].NewMesh == none)
			{
				ResolvedPickupBaseChanges[NumResolvedPickupBaseChanges].BaseClass = none;
				log(name@"Cannot resolve NewMesh"@i@NewMeshName@" - ignoring");
				Continue;
			}
		}
		ResolvedPickupBaseChanges[NumResolvedPickupBaseChanges].SpawnHeight = SpawnHeight;
		NumResolvedPickupBaseChanges++;
	}
	return NumResolvedPickupBaseChanges;
}

static function FillPlayInfo(PlayInfo PlayInfo)
{
	local byte Weight;
	Weight=10;
	Super.FillPlayInfo(PlayInfo);
	PlayInfo.AddSetting("ReMesh", "Pickups", "Re-Mesh Pickups", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "PickupBases", "Re-Mesh PickupBases", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "Lockers", "Re-Mesh Lockers", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "PickupBasesToPickup", "Swap pickupBases to specified pickups", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "MediumHealthHolo", "Medium Health uses Holo", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "ShieldHolo", "Shield uses Holo", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "SuperShieldHolo", "SuperShield uses Holo", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "UDamageHolo", "UDamage uses Holo", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "CandyCanes", "Use CandyCanes", 0, Weight++, "Check");
	PlayInfo.AddSetting("ReMesh", "FlagBaseName", "FlagBaseMesh name", 0, Weight++, "Text", "90");
	PlayInfo.AddSetting("ReMesh", "FlagBaseDrawscale", "Flag base drawscale", 0, Weight++, "Text", "5;0:5");
	PlayInfo.AddSetting("ReMesh", "FlagBaseYawOffset", "Flag base rotation value",  0, Weight++, "Text", "5;-99999:99999");
	PlayInfo.AddSetting("ReMesh", "FlagBasePrePivotZ", "Flag base Z adjustment",  0, Weight++, "Text", "5;-99999:99999");
	PlayInfo.AddSetting("ReMesh", "FlagBaseAmbientGlow", "Flag base ambient glow",  0, Weight++, "Text", "5;0:255");
	PlayInfo.AddSetting("ReMesh", "Debug", "Debug", 0, Weight++, "Check");
}

static event string GetDescriptionText(string PropName)
{
	switch (PropName)
	{
		case "Pickups":				return "Re-Mesh Pickups";
		case "PickupBases":			return "Re-Mesh PickupBases";
		case "Lockers":				return "Re-Mesh Lockers";
		case "PickupBasesToPickup":	return "Turn off configured pickup bases and add pickups instead";
		case "Debug":				return "Debug on/off";
		case "MediumHealthHolo":
		case "ShieldHolo":
		case "SuperShieldHolo":
		case "UDamageHolo":
									return "Hologram versions, when using default mut configuration";
		case "CandyCanes":			return "CandyCanes - when using default mut configuration";
		case "FlagBaseName":		return "Flag base name";
		case "FlagBaseDrawscale":	return "Flag base drawscale (zero for no scale)";
		case "FlagBaseYawOffset":	return "Flag base rotation (zero for none) - e.g. 16384, 32768 or -16384 -  for 90, 180 or 270 degrees";
		case "FlagBasePrePivotZ":	return "Flag base Z adjustment (zero for none) to move pivot. Positive number is down. Negative, up";
		case "FlagBaseAmbientGlow":	return "Flag base ambient glow";
	}
	return Super.GetDescriptionText(PropName);
}
defaultproperties
{
	Pickups=True
	PickupBases=True
	Lockers=True
	PickupBasesToPickup=False
	FlagBaseName=""
	FlagBaseYawOffset=
	FlagBaseDrawscale=0.0;
	FlagBasePrePivotZ=0.0;
	Debug=False
	MediumHealthHolo=False
	ShieldHolo=False
	SuperShieldHolo=False
	UDamageHolo=False
	CandyCanes=False
//=============================================
// Change pickup charger to a pickup.
//=============================================
	BaseWithPickupChanges(0)=(BaseClassName="XGame.HealthCharger",NewPickupName="MiA_Remesh.XELUS_HealthBox",RotateBy=8336)
	BaseWithPickupChanges(1)=(BaseClassName="XGame.ShieldCharger",NewPickupName="MiA_Remesh.XELUS_ShieldBox",RotateBy=0)
	BaseWithPickupChanges(2)=(BaseClassName="XGame.SuperShieldCharger",NewPickupName="MiA_Remesh.XELUS_ShieldSuperBox",RotateBy=0)
	// Note: You can use ",bNoGlow=True" to set AmbientGlow=0, at the expense of having another actor spawned.
	//BaseWithPickupChanges(0)=(BaseClassName="XGame.HealthCharger",NewPickupName="MiA_Remesh.XELUS_HealthBox",RotateBy=8336,bNoGlow=true)
	// or just specify these classes, which saves a spawned actor:
	//BaseWithPickupChanges(0)=(BaseClassName="XGame.HealthCharger",NewPickupName="MiA_Remesh.XELUS_HealthBoxNoGlow",RotateBy=8336)
	//BaseWithPickupChanges(1)=(BaseClassName="XGame.ShieldCharger",NewPickupName="MiA_Remesh.XELUS_ShieldBoxNoGlow",RotateBy=0)
	//BaseWithPickupChanges(2)=(BaseClassName="XGame.SuperShieldCharger",NewPickupName="MiA_Remesh.XELUS_ShieldSuperBoxNoGlow",RotateBy=0)

//=============================================
// Change of pickup base mesh
//=============================================
	PickupBaseChanges(0)=(baseClassName="XGame.ShieldCharger",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerShield",SpawnHeight=-1.0)
	PickupBaseChanges(1)=(baseClassName="XGame.UDamageCharger",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerShield",SpawnHeight=-1.0)
	PickupBaseChanges(2)=(baseClassName="XGame.SuperShieldCharger",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerShield",SpawnHeight=-1.0)
	PickupBaseChanges(3)=(baseClassName="XGame.HealthCharger",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerHealth",SpawnHeight=-1.0)
	// Example for removing mesh from existing pickup base
	//PickupBaseChanges(3)=(BaseClassName="XGame.HealthCharger",NewMeshName=,SpawnHeight=-1.000000)
	PickupBaseChanges(4)=(baseClassName="XGame.NewHealthCharger",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerHealth",SpawnHeight=-1.0)
	PickupBaseChanges(5)=(baseClassName="XGame.SuperHealthCharger",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerHealth",SpawnHeight=-1.0)
	PickupBaseChanges(6)=(baseClassName="XGame.NewSuperHealthCharger",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerHealth",SpawnHeight=-1.0)
	PickupBaseChanges(7)=(baseClassName="XGame.xWeaponBase",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerWeapon",SpawnHeight=-1.0)
	PickupBaseChanges(8)=(baseClassName="XGame.NewWeaponBase",NewMeshName="XELUS_VanillaHQ.PickupChargers.ChargerWeapon",SpawnHeight=-1.0)
	PickupBaseChanges(9)=(baseClassName="XGame.WildcardBase",NewMeshName="XELUS_VanillaHQ.Misc.JumpPad",SpawnHeight=-1.0)

//=============================================
// Change the mesh of pickups.
//=============================================
// You can use ",bNoGlow=True" to set AmbientGlow=0, at the expense of having another actor spawned.
// These must remain in this order so that Candycane replacements work correctly. If you change these then don't use webadmin Candycane setting
	PickupChanges(0)=(PickupClassName="XPickups.AdrenalinePickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPAdrenaline')
	PickupChanges(1)=(PickupClassName="XPickups.MiniHealthPack",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPMiniHealth')
// These must remain in this order so that hologram replacements work correctly. If you change these then don't use webadmin Hologram settings
	PickupChanges(2)=(PickupClassName="XPickups.HealthPack",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPHealthMedium')
	PickupChanges(3)=(PickupClassName="XPickups.ShieldPack",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShield')
	PickupChanges(4)=(PickupClassName="XPickups.SuperShieldPack",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldSuper')
	PickupChanges(5)=(PickupClassName="XPickups.UDamagePack",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPUDamage')
	PickupChanges(6)=(PickupClassName="XPickups.SuperHealthPack",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPHealthSuper')
	PickupChanges(7)=(PickupClassName="XWeapons.AssaultAmmoPickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoAssault')
	PickupChanges(8)=(PickupClassName="XWeapons.BioAmmoPickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoBio')
	PickupChanges(9)=(PickupClassName="XWeapons.FlakAmmoPickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoFlak')
	PickupChanges(10)=(PickupClassName="XWeapons.LinkAmmoPickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoLink')
	PickupChanges(11)=(PickupClassName="XWeapons.MinigunAmmoPickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoMinigun')
	PickupChanges(12)=(PickupClassName="XWeapons.RocketAmmoPickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoRockets')
	PickupChanges(13)=(PickupClassName="XWeapons.ShockAmmoPickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoShock',Drawscale=0.5,Drawscale3D=(X=1,Y=1,Z=1))
	PickupChanges(14)=(PickupClassName="XWeapons.SniperAmmoPickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoLightningCell')
	PickupChanges(15)=(PickupClassName="UTClassic.ClassicSniperAmmoPickup",NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoSniper')
	PickupChanges(16)=(PickupClassName="XGame.UDamageReward",WildClass=,NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPUDamageHologram',DrawScale=0.000000,DrawScale3D=(X=0.000000,Y=0.000000,Z=0.000000),bNoGlow=True)
	PickupChanges(17)=(PickupClassName="Onslaught.ONSAVRiLAmmoPickup",WildClass=,NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoAVRIL',DrawScale=0.000000,DrawScale3D=(X=0.000000,Y=0.000000,Z=0.000000),bNoGlow=False)
	PickupChanges(18)=(PickupClassName="Onslaught.ONSGrenadeAmmoPickup",WildClass=,NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoGrenadeLauncher',DrawScale=0.000000,DrawScale3D=(X=0.000000,Y=0.000000,Z=0.000000),bNoGlow=False)
	PickupChanges(19)=(PickupClassName="Onslaught.ONSMineAmmoPickup",WildClass=,NewMesh=StaticMesh'XELUS_VanillaHQ.Pickups.AmmoMineLayer',DrawScale=0.000000,DrawScale3D=(X=0.000000,Y=0.000000,Z=0.000000),bNoGlow=False)

	bAddToServerPackages=True
	GroupName="Remesh"
	FriendlyName="[MiA] Remesh"
	Description="Replaces pickup bases and pickups with Xelus327's rather good meshes v1.3. Configurable for other replacements"
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
}