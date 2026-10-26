using System;
using System.Linq;
using UnityEngine;

public class ListPeopleSelect : BaseListPeople
{
	public Action<UIDynamicList> onList;

	public Action<Chara> onClick;

	public Func<Chara, string> onShowSubText;

	public override void OnInstantiate(Chara a, ItemGeneral b)
	{
		string lang = a.job.GetName().ToTitleCase(wholeText: true);
		if (onShowSubText != null)
		{
			lang = onShowSubText(a);
		}
		b.SetSubText2(lang, FontColor.Default, (TextAnchor)5);
	}

	public override void OnClick(Chara c, ItemGeneral i)
	{
		onClick(c);
		layer.Close();
	}

	public override void OnList()
	{
		onList(list);
	}

	public HireInfo GetInfo(Chara c)
	{
		return EClass.Home.listReserve.First((HireInfo a) => a.chara == c);
	}
}
