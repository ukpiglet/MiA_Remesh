// AmbientGlow does not replicate
// You also need to reload the mesh to get it to take effect, (or somehow update it client side before the mesh is set)
class PickupGlowFixer extends Actor;
var Pickup Target;
replication
{
	reliable if (Role == ROLE_Authority && bNetInitial)
		Target;
}
function Setup(Pickup P)
{
	Target = P;
	MakeChange();
	if (Role == ROLE_Authority)
		SetTimer(3, True);
}
function Timer()
{
	if (Target == None)
		Destroy();
}
simulated function Tick(float DeltaTime)
{
	if (Role == ROLE_Authority)
		Disable('Tick');
	if (Level.NetMode != NM_DedicatedServer && Target != None && Target.AmbientGlow != 0)
	{
		MakeChange();
		Disable('Tick');
	}
}
simulated function MakeChange()
{
	local StaticMesh M;
	Target.AmbientGlow = 0;
	// This toggle required in order to reliably pick up the change in Ambient glow
	if (Target.DrawType == DT_StaticMesh)
	{
		M = Target.StaticMesh;
		Target.SetStaticMesh(None);
		Target.SetStaticMesh(M);
	}
}
defaultproperties
{
	RemoteRole=ROLE_SimulatedProxy
	bAlwaysRelevant=True
	bHidden=True
	DrawType=DT_None
}