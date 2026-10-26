using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

public class ButtonRoster : UIButton, IPointerEnterHandler, IEventSystemHandler, IPointerExitHandler
{
	public Chara chara;

	public float iconPivot;

	public Image barMood;

	public UIText textName;

	public RectTransform rect;

	public Portrait portrait;

	private static Gradient gradient;

	public WidgetRoster roster => WidgetRoster.Instance;

	public void SetChara(Chara c)
	{
		//IL_00b9: Unknown result type (might be due to invalid IL or missing references)
		chara = c;
		chara.SetImage(icon);
		bool flag = roster.extra.portrait && !chara.GetIdPortrait().IsEmpty();
		portrait.SetChara(c);
		((Component)(object)portrait).SetActive(flag && !roster.extra.onlyName);
		((Behaviour)icon).enabled = !flag && !roster.extra.onlyName;
		((Graphic)icon).rectTransform.anchoredPosition = new Vector2(0f, (float)(roster.extra.width / 2));
		Refresh();
	}

	public void Refresh()
	{
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		//IL_007a: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ac: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bd: Unknown result type (might be due to invalid IL or missing references)
		//IL_0134: Unknown result type (might be due to invalid IL or missing references)
		if (gradient == null)
		{
			gradient = EClass.Colors.Dark.gradients["mood"];
		}
		float num = Mathf.Clamp((float)chara.hp / (float)chara.MaxHP, 0f, 1f);
		((Transform)((Component)(object)barMood).Rect()).localScale = new Vector3(num, 1f, 1f);
		((Graphic)barMood).color = gradient.Evaluate(num);
		Color c = EClass.Colors.Dark.gradientHP.Evaluate((float)chara.hp / (float)chara.MaxHP);
		((Text)mainText).text = "".TagColor(c, chara.hp.ToString() ?? "");
		((Component)(object)mainText).SetActive(roster.extra.showHP);
		if (roster.extra.showHP)
		{
			textName.SetText(chara.NameSimple);
		}
		else
		{
			((Text)textName).text = "".TagColor(c, chara.NameSimple);
		}
		((Component)(object)textName).SetActive(roster.extra.onlyName);
		((Button)(object)this).SetOnClick(() =>
		{
			bool flag = EClass.ui.IsActive;
			if (flag)
			{
				LayerInventory layer = EClass.ui.GetLayer<LayerInventory>();
				if (Object.op_Implicit((Object)(object)layer) && layer.Inv.owner.IsPCFaction && layer.Inv.currency == CurrencyType.None)
				{
					flag = false;
				}
			}
			if ((chara.IsPC || chara.IsDisabled || !EClass.pc.HasNoGoal) | flag)
			{
				SE.Beep();
			}
			else
			{
				EClass.ui.CloseLayers();
				LayerInventory.CreateContainer(chara);
			}
		});
	}

	public override void OnPointerEnter(PointerEventData eventData)
	{
		if (Object.op_Implicit((Object)(object)WidgetMouseover.Instance))
		{
			WidgetMouseover.Instance.roster = chara;
		}
	}

	public override void OnPointerExit(PointerEventData eventData)
	{
		if (Object.op_Implicit((Object)(object)WidgetMouseover.Instance))
		{
			WidgetMouseover.Instance.roster = null;
		}
	}
}
