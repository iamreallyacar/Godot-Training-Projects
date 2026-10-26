public class AI_PryOpen : AI_TargetThing
{
	public override CursorInfo CursorIcon => CursorSystem.Container;

	public override bool HasProgress => true;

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

	public override bool CanManualCancel()
	{
		return true;
	}

	public override AIProgress CreateProgress()
	{
		return new Progress_Custom
		{
			canProgress = CanProgress,
			onProgressBegin = () =>
			{
				owner.Say("pry_start", owner, target);
			},
			onProgress = (Progress_Custom p) =>
			{
				owner.PlaySound("lock_pry");
				if (p.progress >= 3)
				{
					if (target.trait.TryPryOpenLock(owner, msgFail: false) == LockOpenState.Success)
					{
						p.CompleteProgress();
					}
					else if (EClass._zone.IsCrime(owner, this))
					{
						owner.pos.TryWitnessCrime(owner);
					}
				}
			},
			onProgressComplete = () =>
			{
			}
		}.SetDuration(100, 10);
	}

	public override void OnCancelOrSuccess()
	{
		if (owner != null && !target.isDestroyed && target.c_lockLv != 0)
		{
			owner.Say("pry_end", owner, target);
		}
		EClass.Sound.Stop("lock_pry", 0f);
	}
}
