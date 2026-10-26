using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class ContentHomeRanking : EContent
{
	public UIDynamicList listRanking;

	public Color[] colors;

	public override void OnSwitchContent(int idTab)
	{
		Refresh();
	}

	public void Refresh()
	{
		List<RankedZone> ranks = EClass.game.spatials.ranks.GetList();
		UIDynamicList list = listRanking;
		list.Clear();
		list.callbacks = new UIList.Callback<RankedZone, UIItem>
		{
			onClick = (RankedZone a, UIItem b) =>
			{
			},
			onRedraw = (RankedZone a, UIItem b, int i) =>
			{
				//IL_00d9: Unknown result type (might be due to invalid IL or missing references)
				((Text)b.text1).text = ((a.z.visitCount > 0) ? a.Name : "?????");
				((Text)b.text2).text = $"{a.Value:#,0}";
				((Text)b.text3).text = a.rank.ToString() ?? "";
				((Text)b.text4).text = a.GetFactionName();
				b.image1.sprite = a.GetSprite() ?? b.image1.sprite;
				((Graphic)b.image1).SetNativeSize();
				((Graphic)b.text3).color = colors[(a.rank > 3) ? ((a.rank <= 10) ? 1 : ((a.rank <= 100) ? 2 : 3)) : 0];
				((Component)(object)b.image2).SetActive(a.z.IsPCFaction);
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (RankedZone item in ranks)
				{
					list.Add(item);
				}
			},
			onRefresh = null
		};
		list.List();
		int num = -1;
		foreach (RankedZone item2 in ranks)
		{
			if (item2.z == EClass._zone)
			{
				num = list.objects.IndexOf(item2);
			}
		}
		if (num != -1)
		{
			list.dsv.scrollByItemIndex(num);
			list.Refresh();
		}
		((Component)(object)this).RebuildLayout(recursive: true);
	}
}
