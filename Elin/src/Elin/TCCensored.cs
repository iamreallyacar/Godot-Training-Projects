using UnityEngine;

public class TCCensored : TC
{
	public override Vector3 FixPos
	{
		get
		{
			//IL_003b: Unknown result type (might be due to invalid IL or missing references)
			//IL_0012: Unknown result type (might be due to invalid IL or missing references)
			//IL_0030: Unknown result type (might be due to invalid IL or missing references)
			if (owner.IsPCC)
			{
				return TC._setting.censorPos.PlusY(owner.IsDeadOrSleeping ? (-0.3f) : (-0.05f));
			}
			return TC._setting.censorPos;
		}
	}
}
