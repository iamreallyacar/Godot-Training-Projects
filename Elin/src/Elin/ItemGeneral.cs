using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class ItemGeneral : UIItem, IPrefImage
{
	private const int IconSize = 40;

	private const int IconPadding = 10;

	private const int ButtonPaddingWhenIcon = 3;

	public LayoutGroup layout;

	public int paddingSubText = 50;

	public Card card;

	private int count;

	private bool built;

	private Dictionary<string, UIButton> subButtons = new Dictionary<string, UIButton>();

	private Dictionary<string, Component> prefabs = new Dictionary<string, Component>();

	public void SetChara(Chara c, BaseListPeople list = null)
	{
		card = c;
		c.SetImage(button1.icon);
		string text = c.Name;
		if (EClass.Branch?.uidMaid == c.uid)
		{
			text += ("(" + "maid".lang() + ")").TagSize(12);
		}
		FontColor c2 = FontColor.ButtonGeneral;
		if (list is ListPeopleParty)
		{
			if (c.isDead)
			{
				c2 = FontColor.Bad;
			}
			else if (!(list as ListPeopleParty).CanJoinParty(c))
			{
				c2 = FontColor.Warning;
			}
		}
		else if (c.isDead)
		{
			c2 = FontColor.Bad;
		}
		else if (c.IsPCParty)
		{
			c2 = FontColor.Good;
		}
		else if (c.hp < c.MaxHP / 2 && c.currentZone == EClass._zone)
		{
			c2 = FontColor.Warning;
		}
		if (list is ListPeopleBuySlave)
		{
			text = text + " " + c.bio.TextBioSlave(c);
		}
		button1.mainText.SetText(text, c2);
	}

	public RenderRow GetRenderRow()
	{
		return card?.sourceRenderCard;
	}

	public void OnRefreshPref()
	{
		if (card != null && card.isChara)
		{
			SetChara(card.Chara);
		}
	}

	public void Clear()
	{
		if (count <= 0)
		{
			return;
		}
		foreach (UIButton componentsInDirectChild in ((Component)this).transform.GetComponentsInDirectChildren<UIButton>(true))
		{
			if ((Object)(object)componentsInDirectChild != (Object)(object)button1)
			{
				Object.DestroyImmediate((Object)(object)((Component)componentsInDirectChild).gameObject);
			}
		}
		count = 0;
	}

	public UIButton AddSubButton(Sprite sprite, Action action, string lang = null, Action<UITooltip> onTooltip = null, string id = null)
	{
		//IL_0051: Unknown result type (might be due to invalid IL or missing references)
		//IL_007f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0089: Expected Obj, but got Unknown
		UIButton uIButton;
		if (built)
		{
			uIButton = subButtons[id];
		}
		else
		{
			uIButton = Util.Instantiate<UIButton>("UI/Element/Button/SubButton", (Component)(object)((Component)this).transform);
			((Component)(object)uIButton).Rect().anchoredPosition = new Vector2((float)(count * -40 - 20 - 10), 0f);
		}
		uIButton.icon.sprite = sprite;
		((UnityEventBase)((Button)uIButton).onClick).RemoveAllListeners();
		((UnityEvent)((Button)uIButton).onClick).AddListener((UnityAction)(() =>
		{
			action();
		}));
		if (!lang.IsEmpty())
		{
			uIButton.tooltip.enable = true;
			uIButton.tooltip.lang = lang;
		}
		if (onTooltip != null)
		{
			uIButton.tooltip.id = "note";
			uIButton.tooltip.onShowTooltip = onTooltip;
			uIButton.tooltip.enable = true;
		}
		uIButton.highlightTarget = button1;
		if (!built)
		{
			count++;
			if (id != null)
			{
				subButtons[id] = uIButton;
			}
		}
		return uIButton;
	}

	public UIButton GetSubButton(string id)
	{
		return subButtons.TryGetValue(id);
	}

	public void SetMainText(string lang, Sprite sprite = null, bool disableMask = true)
	{
		button1.mainText.SetText(lang.lang());
		if (Object.op_Implicit((Object)(object)sprite))
		{
			button1.icon.sprite = sprite;
			((Graphic)button1.icon).SetNativeSize();
			if (disableMask)
			{
				DisableMask();
			}
		}
		else
		{
			DisableIcon();
		}
	}

	public UIButton SetSubText(string lang, int x, FontColor c = FontColor.Default, TextAnchor align = (TextAnchor)3)
	{
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		//IL_0058: Unknown result type (might be due to invalid IL or missing references)
		//IL_0079: Unknown result type (might be due to invalid IL or missing references)
		((Component)(object)button1.subText).SetActive(enable: true);
		button1.subText.SetText(lang.lang(), c);
		((Text)button1.subText).alignment = align;
		((Graphic)button1.mainText).rectTransform.sizeDelta = new Vector2((float)(x - paddingSubText), 20f);
		((Graphic)button1.subText).rectTransform.anchoredPosition = new Vector2((float)x, 0f);
		return button1;
	}

	public UIButton SetSubText2(string lang, FontColor c = FontColor.Default, TextAnchor align = (TextAnchor)5)
	{
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		((Component)(object)button1.subText2).SetActive(enable: true);
		button1.subText2.SetText(lang.lang(), c);
		((Text)button1.subText2).alignment = align;
		return button1;
	}

	public T AddPrefab<T>(string id) where T : Component
	{
		Component val = prefabs.TryGetValue(id);
		T val2 = (T)(object)((val is T) ? val : null);
		if ((Object)(object)val2 != (Object)null)
		{
			return val2;
		}
		val2 = Util.Instantiate<T>("UI/Element/Item/Extra/" + id, (Component)(object)((Component)this).transform);
		prefabs[id] = (Component)(object)val2;
		return val2;
	}

	public void SetSound(SoundData data = null)
	{
		button1.soundClick = data ?? SE.DataClick;
	}

	public void DisableIcon()
	{
		//IL_0048: Unknown result type (might be due to invalid IL or missing references)
		((Component)(object)((Component)button1.icon).transform.parent).SetActive(enable: false);
		if (!Object.op_Implicit((Object)(object)button1.keyText))
		{
			((Graphic)button1.mainText).rectTransform.anchoredPosition = new Vector2(20f, 0f);
		}
	}

	public void DisableMask()
	{
		((Behaviour)image2).enabled = false;
	}

	public void Build()
	{
		//IL_002a: Unknown result type (might be due to invalid IL or missing references)
		RectTransform val = ((Component)(object)button1).Rect();
		if (count > 0)
		{
			val.sizeDelta = new Vector2((float)(count * -40 - 10 - 3), 0f);
		}
		built = true;
	}
}
