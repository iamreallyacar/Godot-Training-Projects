using UnityEngine;

public class TraitLight : TraitTorch
{
	public override ToggleType ToggleType => ToggleType.Light;

	public override Color? ColorExtra
	{
		get
		{
			//IL_001a: Unknown result type (might be due to invalid IL or missing references)
			if (owner.c_lightColor == 0)
			{
				return base.ColorExtra;
			}
			return owner.LightColor;
		}
	}
}
