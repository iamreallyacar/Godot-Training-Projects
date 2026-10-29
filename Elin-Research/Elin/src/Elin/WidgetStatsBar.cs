using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class WidgetStatsBar : Widget
{
	public class Item
	{
		public UIItem component;

		public Element ele;

		public string id;

		public Sprite sprite;

		public Func<string> func;

		public Func<FontColor> funcCol;

		public Func<bool> funcShow;

		public FontColor lastColor;
	}

	public class Extra
	{
		public bool attributes;

		public bool money;

		public bool money2;

		public bool plat;

		public bool medal;

		public bool karma;

		public bool mood;

		public bool weight;

		public bool influence;

		public bool maxAlly;

		public bool maxMinion;

		public bool hearthLv;

		public bool tourism_value;

		public bool fame;

		public bool dv;

		public bool fertility;

		public bool elec;
	}

	public static WidgetStatsBar Instance;

	public LayoutGroup layout;

	public List<Item> items = new List<Item>();

	public Sprite iconMoney;

	public Sprite iconMoney2;

	public Sprite iconPlat;

	public Sprite iconMedal;

	public Sprite iconKarma;

	public Sprite iconWeight;

	public Sprite iconInfluence;

	public Sprite iconMaxAlly;

	public Sprite iconGodMood;

	public Sprite iconHearth;

	public Sprite iconTourismValue;

	public Sprite iconFame;

	public Sprite iconDvPv;

	public Sprite iconMaxMinion;

	public Sprite iconFertility;

	public Sprite iconElec;

	private UIItem mold;

	public Extra extra => config.extra as Extra;

	public Color colorDefault
	{
		get
		{
			//IL_0015: Unknown result type (might be due to invalid IL or missing references)
			return config.skin.BG.colors.textDefault;
		}
	}

	public Color colorBad
	{
		get
		{
			//IL_0015: Unknown result type (might be due to invalid IL or missing references)
			return config.skin.BG.colors.textBad;
		}
	}

	public Color colorVeryBad
	{
		get
		{
			//IL_0015: Unknown result type (might be due to invalid IL or missing references)
			return config.skin.BG.colors.textBad;
		}
	}

	public override object CreateExtra()
	{
		return new Extra();
	}

	public override void OnActivate()
	{
		Instance = this;
		mold = ((Component)(object)layout).CreateMold<UIItem>((string)null);
		if (extra == null)
		{
			config.extra = CreateExtra();
		}
		Build();
		((MonoBehaviour)this).InvokeRepeating("Refresh", 0.2f, 0.2f);
	}

	public void Build()
	{
		items.Clear();
		((Component)(object)layout).DestroyChildren();
		if (extra.attributes)
		{
			foreach (Element item in EMono.pc.elements.ListElements((Element e) => e.HasTag("primary")))
			{
				Add(item);
			}
			Add(EMono.pc.elements.GetElement(79));
		}
		if (extra.dv)
		{
			Add(null, "dvpv", iconDvPv, () => EMono.pc.DV + "/" + EMono.pc.PV);
		}
		if (extra.maxAlly)
		{
			Add(null, "maxAlly", iconMaxAlly, () => EMono.pc.party.Count() - 1 + "/" + EMono.player.MaxAlly, () => (EMono.player.lastEmptyAlly >= 0) ? FontColor.Default : FontColor.Bad);
		}
		if (extra.maxMinion)
		{
			Add(null, "maxMinion", iconMaxMinion, () => EMono._zone.CountMinions(EMono.pc) + "/" + EMono.pc.MaxSummon, () => (EMono.pc.MaxSummon - EMono._zone.CountMinions(EMono.pc) >= 0) ? FontColor.Default : FontColor.Bad);
		}
		if (extra.money)
		{
			Add(null, "money", iconMoney, () => EMono.pc.GetCurrency().ToString("#,0") ?? "");
		}
		if (extra.money2)
		{
			Add(null, "money2", iconMoney2, () => EMono.pc.GetCurrency("money2").ToString("#,0") ?? "");
		}
		if (extra.plat)
		{
			Add(null, "plat", iconPlat, () => EMono.pc.GetCurrency("plat").ToString("#,0") ?? "");
		}
		if (extra.medal)
		{
			Add(null, "medal", iconMedal, () => EMono.pc.GetCurrency("medal").ToString("#,0") ?? "");
		}
		if (extra.karma)
		{
			Add(null, "karma", iconKarma, () => EMono.player.karma.ToString() ?? "");
		}
		if (extra.mood)
		{
			Add(null, "mood", iconGodMood, () => EMono.pc.faith.TextMood ?? "");
		}
		if (extra.fame)
		{
			Add(null, "fame", iconFame, () => EMono.player.fame.ToFormat());
		}
		if (extra.influence)
		{
			Add(null, "influence", iconInfluence, () => EMono._zone.influence.ToFormat(), null, () => EMono._zone.influence != 0);
		}
		if (extra.tourism_value)
		{
			Add(null, "tourism_value", iconTourismValue, () => (EMono.Branch != null) ? EMono.Branch.tourism.ToFormat() : "", null, () => EMono._zone.IsPCFaction);
		}
		if (extra.hearthLv)
		{
			Add(null, "hearth_lv", iconHearth, () => (EMono.Branch != null) ? EMono.Branch.TextLv : "", () => (EMono.Branch != null && EMono.Branch.exp < EMono.Branch.GetNextExp()) ? FontColor.Default : FontColor.Good, () => EMono._zone.IsPCFaction);
		}
		if (extra.fertility)
		{
			Add(null, "fertility", iconFertility, () =>
			{
				string text;
				if (EMono.Branch != null || EMono._zone is Zone_Tent)
				{
					text = (EMono._zone.MaxSoil - EMono._zone.GetSoilCost()).ToString();
					if (text == null)
					{
						return "";
					}
				}
				else
				{
					text = "";
				}
				return text;
			}, () => ((EMono.Branch == null && !(EMono._zone is Zone_Tent)) || EMono._zone.MaxSoil - EMono._zone.GetSoilCost() >= 0) ? FontColor.Default : FontColor.Bad, () => EMono._zone.IsPCFaction || EMono._zone is Zone_Tent);
		}
		if (extra.elec)
		{
			Add(null, "elec", iconElec, () => (EMono.Branch != null || EMono._zone is Zone_Tent) ? (EMono._zone.GetElectricity(cost: true) + " / " + EMono._zone.GetElectricity()) : "", () => ((EMono.Branch == null && !(EMono._zone is Zone_Tent)) || EMono._zone.GetElectricity() - EMono._zone.GetElectricity(cost: true) >= 0) ? FontColor.Default : FontColor.Bad, () => EMono._zone.IsPCFaction || EMono._zone is Zone_Tent);
		}
		if (extra.weight)
		{
			Add(null, "weight", iconWeight, () => ((float)EMono.pc.ChildrenWeight / 1000f).ToString("F1") + " / " + ((float)EMono.pc.WeightLimit / 1000f).ToString("F1"), () => EMono.pc.burden.GetPhase() switch
			{
				1 => FontColor.Warning, 
				0 => FontColor.Default, 
				_ => FontColor.Bad, 
			});
		}
		Refresh();
	}

	public UIItem Add(Element ele, string id = "", Sprite sprite = null, Func<string> func = null, Func<FontColor> funcCol = null, Func<bool> funcShow = null)
	{
		UIItem uIItem = Util.Instantiate<UIItem>(mold, (Component)(object)layout);
		Item item = new Item
		{
			ele = ele,
			component = uIItem,
			id = id,
			func = func,
			funcCol = funcCol,
			funcShow = funcShow
		};
		if (Object.op_Implicit((Object)(object)sprite))
		{
			uIItem.image1.sprite = sprite;
		}
		else
		{
			uIItem.image1.sprite = ele.GetIcon("_m");
		}
		((Graphic)uIItem.image1).SetNativeSize();
		uIItem.text1.skinRoot = skinRoot;
		Shadow component = ((Component)uIItem.text1).GetComponent<Shadow>();
		if (Object.op_Implicit((Object)(object)component))
		{
			((Behaviour)component).enabled = config.skin.BG.textShadow;
		}
		items.Add(item);
		return uIItem;
	}

	public void Refresh()
	{
		bool flag = false;
		foreach (Item item in items)
		{
			string text = ((Text)item.component.text1).text;
			string text2 = "";
			FontColor fontColor = FontColor.Default;
			if (!item.id.IsEmpty())
			{
				text2 = item.func();
				if (item.funcCol != null)
				{
					fontColor = item.funcCol();
				}
			}
			else
			{
				Element ele = item.ele;
				text2 = ele.DisplayValue.ToString() ?? "";
				if (ele.DisplayValue < ele.ValueWithoutLink)
				{
					text2 = text2 + " (" + ele.ValueWithoutLink + ")";
				}
				int num = ((EMono.pc.tempElements != null) ? EMono.pc.tempElements.Value(ele.id) : 0);
				foreach (Condition condition in EMono.pc.conditions)
				{
					num += (condition.GetElementContainer()?.GetElement(ele.id)?.Value).GetValueOrDefault();
				}
				if (ele.DisplayValue < ele.ValueWithoutLink || num < 0)
				{
					fontColor = FontColor.Bad;
				}
				else if (num > 0)
				{
					fontColor = FontColor.Good;
				}
			}
			if (text2 != text || item.lastColor != fontColor)
			{
				item.component.text1.SetText(text2, fontColor);
				((Component)(object)item.component).RebuildLayout();
				flag = true;
				item.lastColor = fontColor;
			}
			if (item.funcShow != null)
			{
				((Component)(object)item.component).SetActive(item.funcShow());
			}
		}
		if (flag)
		{
			((Component)(object)layout).RebuildLayout();
			((Component)(object)this).RebuildLayout();
		}
	}

	public override void OnSetContextMenu(UIContextMenu m)
	{
		UIContextMenu uIContextMenu = m.AddChild("setting");
		uIContextMenu.AddToggle("attributes", extra.attributes, (bool a) =>
		{
			extra.attributes = a;
			Build();
		});
		uIContextMenu.AddToggle("dvpv", extra.dv, (bool a) =>
		{
			extra.dv = a;
			Build();
		});
		uIContextMenu.AddToggle("maxAlly", extra.maxAlly, (bool a) =>
		{
			extra.maxAlly = a;
			Build();
		});
		uIContextMenu.AddToggle("maxMinion", extra.maxMinion, (bool a) =>
		{
			extra.maxMinion = a;
			Build();
		});
		uIContextMenu.AddToggle("money", extra.money, (bool a) =>
		{
			extra.money = a;
			Build();
		});
		uIContextMenu.AddToggle("money2", extra.money2, (bool a) =>
		{
			extra.money2 = a;
			Build();
		});
		uIContextMenu.AddToggle("plat", extra.plat, (bool a) =>
		{
			extra.plat = a;
			Build();
		});
		uIContextMenu.AddToggle("medal", extra.medal, (bool a) =>
		{
			extra.medal = a;
			Build();
		});
		uIContextMenu.AddToggle("karma", extra.karma, (bool a) =>
		{
			extra.karma = a;
			Build();
		});
		uIContextMenu.AddToggle("fame", extra.fame, (bool a) =>
		{
			extra.fame = a;
			Build();
		});
		uIContextMenu.AddToggle("influence", extra.influence, (bool a) =>
		{
			extra.influence = a;
			Build();
		});
		if (Object.op_Implicit((Object)(object)EMono.debug))
		{
			uIContextMenu.AddToggle("godMood", extra.mood, (bool a) =>
			{
				extra.mood = a;
				Build();
			});
		}
		uIContextMenu.AddToggle("tourism_value", extra.tourism_value, (bool a) =>
		{
			extra.tourism_value = a;
			Build();
		});
		uIContextMenu.AddToggle("hearth_lv", extra.hearthLv, (bool a) =>
		{
			extra.hearthLv = a;
			Build();
		});
		uIContextMenu.AddToggle("fertility", extra.fertility, (bool a) =>
		{
			extra.fertility = a;
			Build();
		});
		uIContextMenu.AddToggle("elec", extra.elec, (bool a) =>
		{
			extra.elec = a;
			Build();
		});
		uIContextMenu.AddToggle("invWeight", extra.weight, (bool a) =>
		{
			extra.weight = a;
			Build();
		});
		SetBaseContextMenu(m);
	}

	public override void OnApplySkin()
	{
		base.OnApplySkin();
		Build();
	}
}
