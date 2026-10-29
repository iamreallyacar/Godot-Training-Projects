using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class ItemGachaResult : EMono
{
	public UIButton buttonGet;

	public UIButton buttonDump;

	public Portrait portrait;

	public Chara chara;

	public UIText textName;

	public UIText textBio;

	public UIText textJob;

	public UIText textDetail;

	public UIText textResult;

	public UIText textHobby;

	public UIText textWork;

	public UIText textLifeStyle;

	public LayerGachaResult layer;

	public LayoutGroup layoutTag;

	public void SetChara(Chara c, LayerGachaResult _layer)
	{
		//IL_0042: Unknown result type (might be due to invalid IL or missing references)
		//IL_0066: Unknown result type (might be due to invalid IL or missing references)
		//IL_0182: Unknown result type (might be due to invalid IL or missing references)
		//IL_018c: Expected Obj, but got Unknown
		//IL_01d3: Unknown result type (might be due to invalid IL or missing references)
		//IL_01dd: Expected Obj, but got Unknown
		layer = _layer;
		chara = c;
		portrait.SetChara(c);
		if (c.IsPCC)
		{
			((Component)portrait.imageChara).transform.localScale = new Vector3(1.4f, 1.4f, 1f);
			((Graphic)portrait.imageChara).rectTransform.anchoredPosition = new Vector2(45f, -120f);
		}
		((Text)textName).text = c.NameBraced;
		((Text)textJob).text = c.job.GetName();
		((Text)textBio).text = c.bio.TextBio(c);
		foreach (Element e in c.elements.ListBestSkills())
		{
			HintIcon hintIcon = Util.Instantiate<HintIcon>("UI/Element/Item/Tag Skill", (Component)(object)layoutTag);
			hintIcon.text.SetText(e.Name);
			hintIcon.text2.SetText(e.Value.ToString() ?? "");
			hintIcon.tooltip.onShowTooltip = (UITooltip t) =>
			{
				e.WriteNote(t.note, chara.elements);
			};
			((Component)(object)hintIcon).RebuildLayout();
		}
		((Component)(object)textResult).SetActive(enable: false);
		((UnityEvent)((Button)buttonGet).onClick).AddListener((UnityAction)(() =>
		{
			EMono.Sound.Play("good");
			Confirm(add: true);
		}));
		buttonDump.tooltip.text = "gachaDump".lang(GetMedal().ToString() ?? "");
		((UnityEvent)((Button)buttonDump).onClick).AddListener((UnityAction)(() =>
		{
			EMono.Sound.Play("pay");
			Confirm(add: false);
		}));
		((Text)textHobby).text = c.GetTextHobby();
		((Text)textWork).text = c.GetTextWork();
		((Text)textLifeStyle).text = "lifestyle".lang() + ": " + ("lifestyle_" + c.idTimeTable).lang();
	}

	public int GetMedal()
	{
		return 1;
	}

	public void Confirm(bool add)
	{
		((Component)(object)textResult).SetActive(enable: true);
		textResult.SetText(add ? "Get!" : "Discarded", add ? FontColor.Good : FontColor.Bad);
		((Component)(object)buttonDump).SetActive(enable: false);
		((Component)(object)buttonGet).SetActive(enable: false);
		layer.items.Remove(this);
		if (add)
		{
			EMono.Home.AddReserve(chara);
			Msg.Say("gachaAdd", chara);
		}
		else
		{
			EMono.pc.ModCurrency(GetMedal(), "medal");
		}
		if (layer.items.Count == 0)
		{
			layer.Close();
		}
	}
}
