using UnityEngine;
using UnityEngine.UI;

public class ButtonGridExt : MonoBehaviour
{
	public Image imageBar;

	public void Refresh(Card c)
	{
		//IL_003e: Unknown result type (might be due to invalid IL or missing references)
		float num = (float)c.hp / (float)c.MaxHP * 0.9f;
		imageBar.fillAmount = 0.1f + num;
		((Graphic)imageBar).color = EClass.Colors.Dark.gradientTool.Evaluate(num);
	}
}
