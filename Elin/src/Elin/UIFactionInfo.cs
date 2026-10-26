using System.Collections.Generic;
using System.Linq;
using DG.Tweening;
using UnityEngine;
using UnityEngine.UI;

public class UIFactionInfo : EMono
{
	public UINote note;

	public Image imageFull;

	public Anime imageIn;

	public Anime imageOut;

	public Tween tween;

	public Transform transImage;

	public Transform pivot;

	public UIButton buttonBuy;

	public UIButton buttonVisit;

	public UIButton buttonExplore;

	public int gx;

	public int gy;

	public Zone zone;

	public LayoutGroup layoutButtons;

	public EloMap elomap => EMono.scene.elomapActor.elomap;

	public EloMapActor actor => EMono.scene.elomapActor;

	private void Awake()
	{
		if (Object.op_Implicit((Object)(object)imageFull))
		{
			imageFull.SetAlpha(0f);
		}
	}

	public void SetFaction(Faction f)
	{
		//IL_008d: Unknown result type (might be due to invalid IL or missing references)
		note.Clear();
		note.AddHeader("HeaderNoteFaction", f.Name);
		note.AddTopic("relation", f.relation.GetTextRelation() ?? "");
		note.AddTopic("type", f.TextType ?? "");
		note.Build();
		if (!Object.op_Implicit((Object)(object)imageFull))
		{
			return;
		}
		transImage.SetPositionX(pivot.position.x);
		Sprite val = Resources.Load<Sprite>("Media/Graphics/Image/Faction/" + f.source.id + "_avatar");
		TweenUtil.KillTween(ref tween, false);
		if (Object.op_Implicit((Object)(object)val))
		{
			if ((Object)(object)val != (Object)(object)imageFull.sprite)
			{
				imageFull.SetAlpha(0f);
			}
			imageFull.sprite = val;
			((Graphic)imageFull).SetNativeSize();
			tween = imageIn.Play(((Component)imageFull).transform);
		}
		else
		{
			tween = imageOut.Play(((Component)imageFull).transform);
		}
	}

	public void SetReligion(Religion f)
	{
		//IL_014e: Unknown result type (might be due to invalid IL or missing references)
		note.Clear();
		UIItem c = note.AddHeader("HeaderFaction", "", f.GetSprite());
		((Component)(object)c).Find<UIText>("Name", true).SetText(f.Name);
		((Component)(object)c).Find<UIItem>("Topic1", true).SetTopic("relationGod", f.relation.ToString() ?? "");
		((Component)(object)c).Find<UIItem>("Topic2", true).SetTopic("type", f.source.GetText("textType") ?? "");
		((Component)(object)c).Find<UIItem>("Topic3", true).SetTopic("avatar", f.source.textAvatar ?? "");
		string lang = "GSSleep";
		if (f.id == "harmony")
		{
			lang = "GSWithdraw";
		}
		if (f.id == "oblivion")
		{
			lang = "GSStray";
		}
		((Component)(object)c).Find<UIItem>("Topic4", true).SetTopic("status", lang);
		note.AddText(f.source.GetDetail()).Hyphenate();
		note.Build();
		if (!Object.op_Implicit((Object)(object)imageFull))
		{
			return;
		}
		transImage.SetPositionX(pivot.position.x);
		Sprite val = Resources.Load<Sprite>("Media/Graphics/Image/Faction/" + f.source.id + "_avatar");
		TweenUtil.KillTween(ref tween, false);
		if (Object.op_Implicit((Object)(object)val))
		{
			if ((Object)(object)val != (Object)(object)imageFull.sprite)
			{
				imageFull.SetAlpha(0f);
			}
			imageFull.sprite = val;
			((Graphic)imageFull).SetNativeSize();
			tween = imageIn.Play(((Component)imageFull).transform);
		}
		else
		{
			tween = imageOut.Play(((Component)imageFull).transform);
		}
	}

	public void SetZone(Zone _zone)
	{
		zone = _zone;
		FactionBranch branch = zone.branch;
		bool isPCFaction = zone.IsPCFaction;
		RankedZone rankedZone = (from a in EMono.game.spatials.ranks.GetList()
			where a.z == zone
			select a).First();
		gx = zone.x;
		gy = zone.y;
		note.Clear();
		note.AddHeader("HeaderNoteFaction", zone.Name);
		note.AddTopic("mainFaction", zone.mainFaction.Name ?? "");
		note.AddTopic("influence", zone.influence.ToString() ?? "");
		if (isPCFaction)
		{
			note.AddTopic("branchLv", branch.TextLv);
		}
		note.AddTopic("wealth", (isPCFaction ? branch.resources.worth.value : rankedZone.value).ToFormat() ?? "");
		note.AddTopic("ranking", EMono.game.spatials.ranks.GetRankText(zone) ?? "");
		if (isPCFaction)
		{
			note.AddTopic("rank_income", "rank_income2".lang(EMono.game.spatials.ranks.GetIncome(zone).ToFormat()));
		}
		if (isPCFaction)
		{
			note.Space();
			note.AddHeaderTopic("landfeat".lang());
			List<Element> list = _zone.ListLandFeats();
			for (int num = 0; num < list.Count; num++)
			{
				note.AddText(list[num].Name + (((num == 1 && branch.lv < 4) || (num == 2 && branch.lv < 7)) ? "landfeat_locked".lang() : ""));
			}
			note.Space();
			note.AddHeaderTopic("listRoamers".lang());
			int num2 = 0;
			foreach (Chara value in EMono.game.cards.globalCharas.Values)
			{
				if (value.homeBranch == branch)
				{
					note.AddText(value.Name);
					num2++;
					if (num2 > 5)
					{
						break;
					}
				}
			}
			if (num2 == 0)
			{
				note.AddText("????????");
			}
			note.Space();
			note.AddHeaderTopic("listPolicies".lang());
			foreach (Element value2 in branch.elements.dict.Values)
			{
				if (value2.source.category == "policy")
				{
					note.AddText(value2.Name);
				}
			}
		}
		note.Build();
	}

	public void Clear()
	{
		note.Clear();
		note.Build();
	}
}
