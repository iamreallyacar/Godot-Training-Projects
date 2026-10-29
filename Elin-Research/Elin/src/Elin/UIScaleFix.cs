using UnityEngine;

public class UIScaleFix : EMono
{
	private void Awake()
	{
		//IL_00d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_0050: Unknown result type (might be due to invalid IL or missing references)
		//IL_0056: Unknown result type (might be due to invalid IL or missing references)
		//IL_0069: Unknown result type (might be due to invalid IL or missing references)
		//IL_0092: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b7: Unknown result type (might be due to invalid IL or missing references)
		int scale = EMono.core.config.ui.scale;
		if (scale > 20 && scale <= 22)
		{
			Vector3 val = new Vector3(1f, 1f / (1f * (float)scale * 0.05f), 1f);
			((Component)this).transform.localScale = val;
			if (val.y < 0.91f && ((Component)this).transform.localPosition.y * 10f % 10f == 0f)
			{
				((Component)this).transform.localPosition = new Vector3(((Component)this).transform.localPosition.x, ((Component)this).transform.localPosition.y + 0.1f, 1f);
			}
		}
		else
		{
			((Component)this).transform.localScale = new Vector3(1f, 1f, 1f);
		}
	}
}
