class PickupGlowFixer extends Actor;

var Pickup Target;
var bool bDone;

replication
{
    reliable if (Role == ROLE_Authority && bNetInitial)
        Target;
}

function Setup(Pickup P)
{
    Target = P;
    P.AmbientGlow = 0;
}

simulated function Tick(float DeltaTime)
{
    if (Role == ROLE_Authority)
    {
        if (Target == None)
            Destroy();
        else
            Target.AmbientGlow = 0;   // Doesn't replicate, but hey ho....
    }

    if (Level.NetMode != NM_DedicatedServer && !bDone && Target != None)
    {
        Target.AmbientGlow = 0;
        bDone = true;
    }
}

defaultproperties
{
    RemoteRole=ROLE_SimulatedProxy
    bAlwaysRelevant=True
    bHidden=True
    DrawType=DT_None
}