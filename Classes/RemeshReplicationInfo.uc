class RemeshReplicationInfo extends ReplicationInfo;

struct PickupBaseChange
{
	var string BaseClassName;
	var string NewMeshName;
	var float SpawnHeight;
	var bool bReceived;
};

var PickupBaseChange ReplicatedPickupBaseChanges[32];
var int NumPickupBaseChanges;
var bool bReplicationComplete;

replication
{
	reliable if (Role == ROLE_Authority)
		ReplicatedPickupBaseChanges,
		NumPickupBaseChanges,
		bReplicationComplete;
}

// Server
function SetPickupBaseChange(int Index, string BaseClassName, string NewMeshName, float SpawnHeight)
{
	ReplicatedPickupBaseChanges[Index].BaseClassName = BaseClassName;
	ReplicatedPickupBaseChanges[Index].NewMeshName   = NewMeshName;
	ReplicatedPickupBaseChanges[Index].SpawnHeight   = SpawnHeight;
	ReplicatedPickupBaseChanges[Index].bReceived     = true;
}

// Client
simulated function GetPickupBaseChange(int Index, out string BaseClassName, out string NewMeshName, out float SpawnHeight)
{
	BaseClassName = ReplicatedPickupBaseChanges[Index].BaseClassName;
	NewMeshName = ReplicatedPickupBaseChanges[Index].NewMeshName;
	SpawnHeight = ReplicatedPickupBaseChanges[Index].SpawnHeight;
}

simulated function bool HasReceivedPickupBaseChanges()
{
	local int i;
	if (!bReplicationComplete)
		return false;
	for (i = 0; i < NumPickupBaseChanges; ++i)
	{
		if (!ReplicatedPickupBaseChanges[i].bReceived)
			return false;
	}
	return true;
}

defaultproperties
{
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
}