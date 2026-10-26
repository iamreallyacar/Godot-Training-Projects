using UnityEngine;
using UnityEngine.UI;

public class ButtonChara : UIButton
{
	public enum Mode
	{
		Default,
		Hire,
		Journal,
		Embark,
		Ranking
	}

	public Portrait portrait;

	public UIText textName;

	public UIText textAlias;

	public UIText textBio;

	public UIText textWork;

	public UIText textHobby;

	public UIText textLifeStyle;

	public new UIItem item;

	public Transform transDefeated;

	public LayoutGroup layoutTag;

	public void SetChara(Chara c, Mode m)
	{
		if (Object.op_Implicit((Object)(object)portrait))
		{
			portrait.SetChara(c);
		}
		if (m == Mode.Ranking)
		{
			((Text)textBio).text = ((c.currentZone == null) ? "???" : c.currentZone.Name);
		}
		else
		{
			((Text)textAlias).text = c.Aka;
			if (Object.op_Implicit((Object)(object)textBio))
			{
				((Text)textBio).text = c.race.GetText().ToTitleCase(wholeText: true) + " " + c.bio.TextAge(c) + " " + Lang._gender(c.bio.gender);
			}
		}
		((Text)textName).text = c.Name;
		if (Object.op_Implicit((Object)(object)layoutTag))
		{
			((Component)(object)layoutTag).DestroyChildren();
			HintIcon hintIcon = Util.Instantiate<HintIcon>("UI/Element/Item/Tag General", (Component)(object)layoutTag);
			hintIcon.text.SetText(c.job.GetName().ToTitleCase(wholeText: true));
			((Component)(object)hintIcon).RebuildLayout();
			((Component)(object)layoutTag).RebuildLayout();
		}
	}
}
