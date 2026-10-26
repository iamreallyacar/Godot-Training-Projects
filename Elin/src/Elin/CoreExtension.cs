using System;
using System.Collections.Generic;
using UnityEngine;

public static class CoreExtension
{
	public static Color GetFixedColor(Color c, bool dark)
	{
		//IL_0037: Unknown result type (might be due to invalid IL or missing references)
		//IL_003d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0044: Unknown result type (might be due to invalid IL or missing references)
		//IL_0070: Unknown result type (might be due to invalid IL or missing references)
		//IL_0096: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e0: Unknown result type (might be due to invalid IL or missing references)
		float num = 0.5f;
		SkinColorProfile skinColorProfile = (dark ? SkinManager.Instance.skinDark.colors : SkinManager.CurrentSkin.colors)._default;
		float num2 = 1f + skinColorProfile.contrast;
		num = ((!(c.r + c.g + c.b > 1.5f)) ? (0.5f - skinColorProfile.strength) : (0.5f + skinColorProfile.strength));
		c.r = Mathf.Clamp((c.r - 0.5f) * num2 + num, 0f, 1f);
		c.g = Mathf.Clamp((c.g - 0.5f) * num2 + num, 0f, 1f);
		c.b = Mathf.Clamp((c.b - 0.5f) * num2 + num, 0f, 1f);
		return c;
	}

	public static string TagColorGoodBad(this string s, Func<bool> funcGood, bool dark = false)
	{
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_003d: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		SkinColorProfile skinColorProfile = (dark ? SkinManager.Instance.skinDark.colors : SkinManager.CurrentSkin.colors)._default;
		return "<color=" + GetFixedColor(funcGood() ? skinColorProfile.textGood : skinColorProfile.textBad, dark).ToHex() + ">" + s + "</color>";
	}

	public static string TagColorGoodBad(this string s, Func<bool> funcGood, Func<bool> funcBad, bool dark = false)
	{
		//IL_0056: Unknown result type (might be due to invalid IL or missing references)
		//IL_004e: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		SkinColorProfile skinColorProfile = (dark ? SkinManager.Instance.skinDark.colors : SkinManager.CurrentSkin.colors)._default;
		bool flag = funcGood();
		bool flag2 = funcBad();
		if (!flag && !flag2)
		{
			return s;
		}
		return "<color=" + GetFixedColor(flag ? skinColorProfile.textGood : skinColorProfile.textBad, dark).ToHex() + ">" + s + "</color>";
	}

	public static UICurrency AttachCurrency(this Window window)
	{
		return Util.Instantiate<UICurrency>("UI/Util/UICurrency", (Component)(object)((Component)window).transform);
	}

	public static string TagColor(this string s, FontColor c, SkinColorProfile colors = null)
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		return s.TagColor((colors ?? SkinManager.CurrentColors).GetTextColor(c));
	}

	public static string TagColor(this string text, Func<bool> funcGood, SkinColorProfile colors = null)
	{
		//IL_001d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0015: Unknown result type (might be due to invalid IL or missing references)
		SkinColorProfile skinColorProfile = colors ?? SkinManager.CurrentColors;
		return text.TagColor(funcGood() ? skinColorProfile.textGood : skinColorProfile.textBad);
	}

	public static string TagColor(this string text, Func<bool> funcGood, Func<bool> funcBad, SkinColorProfile colors = null)
	{
		//IL_0030: Unknown result type (might be due to invalid IL or missing references)
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		//IL_0028: Unknown result type (might be due to invalid IL or missing references)
		SkinColorProfile skinColorProfile = colors ?? SkinManager.CurrentColors;
		return text.TagColor(funcGood() ? skinColorProfile.textGood : ((funcBad != null && funcBad()) ? skinColorProfile.textBad : skinColorProfile.textDefault));
	}

	public static void Sort(this List<Thing> things, UIList.SortMode m, bool ascending = false, CurrencyType currency = CurrencyType.Money)
	{
		foreach (Thing thing in things)
		{
			thing.SetSortVal(m, currency);
		}
		things.Sort((Thing a, Thing b) =>
		{
			if (m == UIList.SortMode.ByName)
			{
				if (ascending)
				{
					return string.Compare(a.GetName(NameStyle.FullNoArticle, 1), b.GetName(NameStyle.FullNoArticle, 1));
				}
				return string.Compare(b.GetName(NameStyle.FullNoArticle, 1), a.GetName(NameStyle.FullNoArticle, 1));
			}
			if (a.sortVal == b.sortVal)
			{
				return b.SecondaryCompare(m, a);
			}
			return (!ascending) ? (a.sortVal - b.sortVal) : (b.sortVal - a.sortVal);
		});
	}
}
