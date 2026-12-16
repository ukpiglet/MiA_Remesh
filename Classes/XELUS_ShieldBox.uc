//=============================================================================
// XELUS_ShieldBox
//=============================================================================
class XELUS_ShieldBox extends ShieldPack placeable;
static function StaticPrecache(LevelInfo L)
{
	L.AddPrecacheStaticMesh(StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldBox');
}
function MatchStarting()
{
    GotoState('Sleeping', 'Begin');   // countdown starts now
}
state WaitingForMatch
{
Begin:
    bHidden = true;
    // if spawned mid-match, so don't wait for MatchStarting(). Should not be needed unless something dynamically adds one.
    if (!Level.Game.bWaitingToStartMatch)
        GotoState('Sleeping', 'Begin');
}
function bool IsSuperItem()
{
	return true;
}
defaultproperties
{
    Physics=PHYS_None
	RotationRate=(Yaw=0)
	CollisionRadius=16.0
	CollisionHeight=8.0
	PrePivot=(Z=16)
	DrawScale=0.6
	InitialState=WaitingForMatch
	StaticMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldBox'
}