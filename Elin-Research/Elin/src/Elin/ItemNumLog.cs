using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class ItemNumLog : EMono
{
	public UIText textTitle;

	public UIText textCurrent;

	public UIText textLastDay;

	public UIText textLastMonth;

	public UIText textLastYear;

	public LayoutGroup layout;

	public void SetLog(NumLog log)
	{
		((Text)textTitle).text = log.Name;
		((Text)textCurrent).text = log.Value.ToString() ?? "";
		((Text)textLastDay).text = log.lastDay.ToString() ?? "";
		((Text)textLastMonth).text = log.lastMonth.ToString() ?? "";
		((Text)textLastYear).text = log.lastYear.ToString() ?? "";
		if (!Object.op_Implicit((Object)(object)layout))
		{
			return;
		}
		UIItem mold = ((Component)(object)layout).CreateMold<UIItem>((string)null);
		List<Gross.Mod> mods = log.gross.GetMods();
		Action<string> action = (string a) =>
		{
			((Text)Util.Instantiate<UIItem>(mold, (Component)(object)layout).text1).text = a;
		};
		if (mods.Count == 0)
		{
			action(Lang.Get("noMod"));
			return;
		}
		foreach (Gross.Mod item in mods)
		{
			_ = item;
			action("");
		}
	}
}
