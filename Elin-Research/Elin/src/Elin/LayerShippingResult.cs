using System.Collections.Generic;
using DG.Tweening;
using DG.Tweening.Core;
using UnityEngine;
using UnityEngine.UI;

public class LayerShippingResult : ELayer
{
	public UIList list;

	public UIButton buttonNext;

	public UIButton buttonPrev;

	public Image gaugeGold;

	public Image gaugeHearth;

	public Image gaugeDebt;

	public Image imageBG;

	public UIText textGold;

	public UIText textGold2;

	public UIText textHearth;

	public UIText textHearth2;

	public UIText textHome;

	public UIText textIncome;

	public UIText textIncomeTotal;

	public UIText textTitle;

	public UIText textDebt;

	public bool showEffect = true;

	public float duration;

	public int update;

	public int maxUpdate;

	public ShippingResult result;

	public Sprite[] spriteBG;

	private int lastBonus;

	private new void Awake()
	{
		Rand.SetSeed(ELayer.game.seed + ELayer.player.stats.days);
		List<int> list = new List<int> { 0, 1 };
		Add("corgon", 2);
		Add("loytel", 3);
		Add("farris", 4);
		if (ELayer.game.quests.IsCompleted("negotiation_darkness") && !ELayer.player.flags.killedDuponne)
		{
			Add("demitas", 6);
		}
		else
		{
			Add("demitas", 5);
		}
		Add("kettle", 7);
		int num = list.RandomItem();
		imageBG.sprite = spriteBG[num];
		Rand.SetSeed();
		base.Awake();
		void Add(string id, int index)
		{
			Chara chara = ELayer.game.cards.globalCharas.Find(id);
			if (chara != null && chara.IsPCFaction)
			{
				list.Add(index);
			}
		}
	}

	public void Show()
	{
		Show(ELayer.player.shippingResults.LastItem() ?? new ShippingResult());
		SE.Play("money_shipping");
		((MonoBehaviour)this).InvokeRepeating("UpdateRepeating", 0f, duration / (float)maxUpdate);
	}

	public void UpdateRepeating()
	{
		if (showEffect)
		{
			Refresh();
		}
	}

	public void Refresh()
	{
		//IL_01a4: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d4: Unknown result type (might be due to invalid IL or missing references)
		//IL_0210: Unknown result type (might be due to invalid IL or missing references)
		if (update == 0)
		{
			lastBonus = 0;
		}
		if (!showEffect)
		{
			if (update != maxUpdate)
			{
				DOTweenAnimation[] componentsInChildren = ((Component)this).GetComponentsInChildren<DOTweenAnimation>();
				foreach (DOTweenAnimation val in componentsInChildren)
				{
					if (((ABSAnimationComponent)val).tween != null)
					{
						TweenExtensions.Kill(((ABSAnimationComponent)val).tween, true);
					}
				}
			}
			update = maxUpdate;
		}
		FactionBranch branch = (ELayer.game.spatials.Find(result.uidZone) ?? ELayer.pc.homeZone).branch;
		float num = (float)update / (float)maxUpdate;
		long income = result.GetIncome();
		income = (long)((float)income * num);
		long num2 = result.total + income;
		((Text)textIncome).text = Lang._currency(income, showUnit: true);
		((Text)textIncomeTotal).text = Lang._currency(num2, showUnit: true);
		int shippingBonus = ELayer.player.stats.GetShippingBonus(result.total);
		int shippingBonus2 = ELayer.player.stats.GetShippingBonus(num2);
		int lastShippingExp = ELayer.player.stats.lastShippingExp;
		int lastShippingExpMax = ELayer.player.stats.lastShippingExpMax;
		int hearthLv = result.hearthLv;
		int num3 = (int)((float)result.hearthExpGained * num);
		int nextExp = branch.GetNextExp(hearthLv);
		int num4 = result.hearthExp + num3;
		((Graphic)gaugeGold).rectTransform.sizeDelta = new Vector2((float)Mathf.Min(300, 300 * lastShippingExp / lastShippingExpMax), 50f);
		((Graphic)gaugeHearth).rectTransform.sizeDelta = new Vector2((float)Mathf.Min(300, 300 * num4 / nextExp), 50f);
		((Graphic)gaugeDebt).rectTransform.sizeDelta = new Vector2(Mathf.Min(300f, 300f * ((float)result.debt / 20000000f)), 50f);
		((Text)textGold).text = "shipping_nextGold".lang(lastShippingExp.ToFormat(), lastShippingExpMax.ToFormat());
		int num5 = shippingBonus2 - shippingBonus;
		((Text)textGold2).text = ((num5 == 0) ? "" : ("+" + num5));
		((Text)textHearth).text = "shipping_hearth".lang(hearthLv.ToString() ?? "", (100f * (float)num4 / (float)nextExp).ToString("F1"));
		float num6 = 100f * (float)num3 / (float)nextExp;
		((Text)textHearth2).text = ((num6 == 0f) ? "" : ("+" + num6.ToString("F1") + "%"));
		((Text)textDebt).text = (ELayer.game.quests.IsStarted<QuestDebt>() ? (Lang._currency(result.debt, showUnit: true) ?? "") : "???");
		((Component)(object)gaugeDebt).SetActive(ELayer.game.quests.IsStarted<QuestDebt>());
		if (shippingBonus2 - shippingBonus != lastBonus)
		{
			lastBonus = shippingBonus2 - shippingBonus;
			if (showEffect)
			{
				SE.Play("ore_drop");
			}
		}
		update++;
		if (showEffect && update > maxUpdate)
		{
			SE.Play("regi");
			showEffect = false;
		}
	}

	public void Show(ShippingResult _result)
	{
		result = _result;
		Zone zone = ELayer.game.spatials.Find(result.uidZone) ?? ELayer.pc.homeZone;
		_ = zone.branch;
		list.callbacks = new UIList.Callback<ShippingResult.Item, UIItem>
		{
			onInstantiate = (ShippingResult.Item a, UIItem b) =>
			{
				b.text1.SetText(a.text);
				b.text2.SetText(a.income.ToFormat());
			}
		};
		list.Clear();
		foreach (ShippingResult.Item item in result.items)
		{
			list.Add(item);
		}
		list.Refresh();
		Date date = Date.ToDate(result.rawDate);
		((Text)textTitle).text = date.month + "/" + date.day + " " + date.year;
		((Text)textHome).text = "shipping_home".lang(zone.Name);
		Refresh();
		int count = ELayer.player.shippingResults.Count;
		int index = ELayer.player.shippingResults.IndexOf(result);
		((Component)(object)buttonNext).SetActive(index != -1 && count > index + 1);
		((Component)(object)buttonPrev).SetActive(index > 0);
		((Button)(object)buttonNext).SetOnClick(() =>
		{
			showEffect = false;
			Show(ELayer.player.shippingResults[index + 1]);
		});
		((Button)(object)buttonPrev).SetOnClick(() =>
		{
			showEffect = false;
			Show(ELayer.player.shippingResults[index - 1]);
		});
		((Component)(object)this).RebuildLayout(recursive: true);
	}
}
