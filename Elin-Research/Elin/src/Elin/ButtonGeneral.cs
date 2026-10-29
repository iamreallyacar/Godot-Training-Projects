using UnityEngine;
using UnityEngine.UI;

public class ButtonGeneral : UIButton
{
	public Image imageFrame;

	public Portrait portrait;

	public void SetCard(Card c, FontColor color = FontColor.Ignore)
	{
		if (Object.op_Implicit((Object)(object)portrait))
		{
			portrait.SetChara(c.Chara);
		}
		else
		{
			c.SetImage(icon);
		}
		mainText.SetText(c.Name, color);
	}
}
