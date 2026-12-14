//=============================================================================
// SuperShieldPack Holo
//=============================================================================
class XELUS_SuperShieldPackHolo extends SuperShieldPack
	notplaceable;

static function StaticPrecache(LevelInfo L)
{
	L.AddPrecacheStaticMesh(StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldSuperHologram');
}

defaultproperties
{
    StaticMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldSuperHologram'
}