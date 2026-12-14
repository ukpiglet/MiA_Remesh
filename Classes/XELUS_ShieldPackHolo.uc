//=============================================================================
// ShieldPack Holo
//=============================================================================
class XELUS_ShieldPackHolo extends ShieldPack
	notplaceable;

static function StaticPrecache(LevelInfo L)
{
	L.AddPrecacheStaticMesh(StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldHologram');
}

defaultproperties
{
    StaticMesh=StaticMesh'XELUS_VanillaHQ.Pickups.PICKUPShieldHologram'
}