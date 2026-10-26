using UnityEngine;

public class TraitGallows : TraitShackle
{
	public override Vector3 GetRestrainPos
	{
		get
		{
			//IL_000a: Unknown result type (might be due to invalid IL or missing references)
			return EClass.setting.render.posGallows;
		}
	}
}
