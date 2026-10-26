public class AI_OpenLock : AI_TargetThing
{
	public override CursorInfo CursorIcon => CursorSystem.Container;

	public override bool HasProgress => true;

	public override bool CanTargetInventory => true;

	public override bool IsHostileAct
	{
		get
		{
			if (target != null)
			{
				return target.isNPCProperty;
			}
			return false;
		}
	}

	public override AIProgress CreateProgress()
	{
		return new Progress_Custom
		{
			canProgress = CanProgress,
			onProgressBegin = () =>
			{
				Thing thing = owner.things.FindBest<TraitLockpick>((Thing t) => -t.c_charges);
				if (thing != null)
				{
					owner.Say("lockpick_start_pick", thing, target);
				}
				else
				{
					owner.Say("lockpick_start", owner, target);
				}
				owner.PlaySound("lock_pick");
			},
			onProgress = (Progress_Custom p) =>
			{
				switch (target.trait.TryOpenLock(owner, msgFail: false))
				{
				case LockOpenState.Success:
					p.CompleteProgress();
					EClass.Sound.Stop("lock_pick", 0f);
					break;
				case LockOpenState.NotEnoughSkill:
					owner.Say("lockpick_end", owner, target);
					p.Cancel();
					EClass.Sound.Stop("lock_pick", 0f);
					break;
				default:
					if (EClass._zone.IsCrime(owner, this))
					{
						owner.pos.TryWitnessCrime(owner);
					}
					break;
				}
			},
			onProgressComplete = () =>
			{
				if (target.c_lockLv != 0 && owner != null)
				{
					owner.Say("lockpick_end", owner, target);
				}
			}
		}.SetDuration(30, 10);
	}
}
