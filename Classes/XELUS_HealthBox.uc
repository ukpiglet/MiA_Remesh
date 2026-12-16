//=============================================================================
// XELUS_HealthBox
//=============================================================================
class XELUS_HealthBox extends HealthPack placeable;
static function StaticPrecache(LevelInfo L)
{
	L.AddPrecacheStaticMesh(StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPHealthMedBox');
}
defaultproperties
{
    Physics=PHYS_None
	RotationRate=(Yaw=0)
	CollisionRadius=16.0
	CollisionHeight=8.0
	PrePivot=(Z=14.4)
	DrawScale=0.6
	StaticMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPHealthMedBox'
}