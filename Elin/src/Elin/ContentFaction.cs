using System.Collections.Generic;
using UnityEngine;

public class ContentFaction : EContent
{
	public UIList listFaction;

	public UIFactionInfo info;

	public Sprite spriteFaction;

	public Sprite spriteFaith;

	public UIText textHeader;

	public override void OnSwitchContent(int idTab)
	{
		if (idTab == 2)
		{
			RefreshZones();
		}
		else
		{
			RefreshFactions(idTab == 4);
		}
		LayerJournal componentInParent = ((Component)this).GetComponentInParent<LayerJournal>();
		textHeader.SetText(componentInParent.GetTextHeader(componentInParent.windows[0]));
	}

	public void RefreshFactions(bool religion)
	{
		UIList uIList = listFaction;
		uIList.Clear();
		if (religion)
		{
			uIList.callbacks = new UIList.Callback<Religion, ItemGeneral>
			{
				onClick = (Religion a, ItemGeneral b) =>
				{
					info.SetReligion(a);
				},
				onInstantiate = (Religion a, ItemGeneral b) =>
				{
					b.SetSound();
					b.SetMainText(a.Name, spriteFaith);
					b.SetSubText(a.TextType, 260, FontColor.Default, (TextAnchor)5);
					a.SetTextRelation(b.button1.subText);
					b.Build();
					b.button1.refStr = a.id;
				}
			};
			foreach (Religion value in EClass.game.religions.dictAll.Values)
			{
				if (!value.IsMinorGod)
				{
					uIList.Add(value);
				}
			}
		}
		else
		{
			uIList.callbacks = new UIList.Callback<Faction, ItemGeneral>
			{
				onClick = (Faction a, ItemGeneral b) =>
				{
					info.SetFaction(a);
				},
				onInstantiate = (Faction a, ItemGeneral b) =>
				{
					b.SetSound();
					b.SetMainText(a.name, spriteFaction);
					b.SetSubText(a.TextType, 260, FontColor.Default, (TextAnchor)5);
					a.relation.SetTextHostility(b.button1.subText);
					b.Build();
					b.button1.refStr = a.id;
				}
			};
			foreach (Faction value2 in EClass.game.factions.dictAll.Values)
			{
				uIList.Add(value2);
			}
		}
		uIList.Refresh();
	}

	public void RefreshZones()
	{
		UIList uIList = listFaction;
		uIList.Clear();
		uIList.callbacks = new UIList.Callback<Zone, ItemGeneral>
		{
			onClick = (Zone a, ItemGeneral b) =>
			{
				info.SetZone(a);
			},
			onInstantiate = (Zone a, ItemGeneral b) =>
			{
				b.SetSound();
				b.SetMainText(a.Name);
				ItemGeneral itemGeneral = b;
				string text = ((!a.IsPCFaction) ? "" : ((a == EClass.pc.homeZone) ? "★" : "☆"));
				itemGeneral.SetMainText(text + a.Name + ((a.influence == 0) ? "" : (" (" + a.influence + ")")));
				b.Build();
			}
		};
		List<Zone> list = new List<Zone>();
		foreach (Spatial value in EClass.game.spatials.map.Values)
		{
			if (value is Zone && value.parent == EClass.pc.currentZone.Region && (value.mainFaction == EClass.pc.faction || (value.visitCount != 0 && value is Zone_Town)))
			{
				list.Add(value as Zone);
			}
		}
		EClass.game.spatials.ranks.GetList();
		list.Sort((Zone a, Zone b) => GetSortVal(b) - GetSortVal(a));
		foreach (Zone item in list)
		{
			uIList.Add(item);
		}
		uIList.Refresh();
		if (uIList.items.Count == 0)
		{
			info.Clear();
		}
		static int GetSortVal(Zone z)
		{
			if (!z.IsPCFaction)
			{
				return -10000000 + z.source.dev;
			}
			return 10000000 - z.uid;
		}
	}
}
