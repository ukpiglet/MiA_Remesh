//=============================================================================
// SuperShieldPack
//=============================================================================
class XELUS_SuperShieldPack extends SuperShieldPack
	notplaceable;

static function StaticPrecache(LevelInfo L)
{
	L.AddPrecacheStaticMesh(StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldSuper');
}

defaultproperties
{
    StaticMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldSuper'
}