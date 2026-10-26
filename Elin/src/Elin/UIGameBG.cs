using UnityEngine;
using UnityEngine.UI;

public class UIGameBG : EMono
{
	public static UIGameBG Instance;

	public bool indoor;

	private Image image;

	public static bool IsActive
	{
		get
		{
			//IL_0016: Unknown result type (might be due to invalid IL or missing references)
			if (Object.op_Implicit((Object)(object)Instance))
			{
				return ((Graphic)Instance.image).color.a >= 1f;
			}
			return false;
		}
	}

	private void Awake()
	{
		image = ((Component)this).GetComponent<Image>();
		((MonoBehaviour)this).InvokeRepeating("Refresh", 0.5f, 0.5f);
		Refresh();
		Instance = this;
	}

	public void Refresh()
	{
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		//IL_003a: Unknown result type (might be due to invalid IL or missing references)
		//IL_006e: Unknown result type (might be due to invalid IL or missing references)
		float timeRatio = EMono.scene.timeRatio;
		SceneColorProfile color = EMono.scene.profile.color;
		color.sun.Evaluate(timeRatio);
		Color color2 = color.sky.Evaluate(timeRatio);
		color.skyBG.Evaluate(timeRatio);
		if (timeRatio < 0.3f)
		{
			Mathf.Min((0.3f - timeRatio) * 10f, 1f);
		}
		if (!indoor)
		{
			((Graphic)image).color = color2;
		}
	}
}
