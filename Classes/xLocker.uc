//=============================================================================
// xLocker new-look. Just looks pretty....sits in space of knobbled real locker
//=============================================================================
class xLocker extends Actor placeable;

defaultproperties
{
	 DrawScale=0.5
	 DrawScale3D=(x=1.25,y=1.25,z=1)
     DrawType=DT_StaticMesh
     StaticMesh=StaticMesh'XELUS_VanillaHQ.PickupChargers.ChargerWeaponLocker'
     bNetInitialRotation=True
	 PrePivot=(X=0,Y=0,Z=105.0)
}
