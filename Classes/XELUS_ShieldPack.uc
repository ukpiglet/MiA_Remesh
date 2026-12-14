//=============================================================================
// ShieldPack
//=============================================================================
class XELUS_ShieldPack extends ShieldPack
	notplaceable;

static function StaticPrecache(LevelInfo L)
{
	L.AddPrecacheStaticMesh(StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShield');
}

defaultproperties
{
    StaticMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShield'
}