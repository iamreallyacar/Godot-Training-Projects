using System;
using UnityEngine;

public class Msg : EClass
{
	public static ThirstPersonInfo thirdPerson1 = new ThirstPersonInfo();

	public static ThirstPersonInfo thirdPerson2 = new ThirstPersonInfo();

	public static Color currentColor = colors.Default;

	public static bool alwaysVisible;

	public static bool ignoreAll;

	public static WidgetMainText mainText => WidgetMainText.Instance;

	public static WidgetFeed feed => WidgetFeed.Instance;

	public static MsgColors colors => EClass.core.refs.msgColors;

	public static void SetColor()
	{
		//IL_0005: Unknown result type (might be due to invalid IL or missing references)
		//IL_000a: Unknown result type (might be due to invalid IL or missing references)
		currentColor = colors.Default;
	}

	public static void SetColor(Color color)
	{
		//IL_0000: Unknown result type (might be due to invalid IL or missing references)
		//IL_0001: Unknown result type (might be due to invalid IL or missing references)
		currentColor = color;
	}

	public static void SetColor(string id)
	{
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0010: Unknown result type (might be due to invalid IL or missing references)
		currentColor = colors.colors[id];
	}

	public static string GetRawText(string idLang, string ref1, string ref2 = null, string ref3 = null, string ref4 = null)
	{
		thirdPerson1.Set(ref1);
		thirdPerson2.Set(ref2);
		return GameLang.Parse(GetGameText(idLang), IsThirdPerson(ref1), ref1, ref2, ref3, ref4);
	}

	public static string GetRawText(string idLang, Card c1, Card c2, string ref1 = null, string ref2 = null)
	{
		thirdPerson1.Set(c1);
		thirdPerson2.Set(c2);
		return GameLang.Parse(GetGameText(idLang), IsThirdPerson(c1), GetName(c1), GetName(c2), ref1, ref2);
	}

	public static string GetRawText(string idLang, Card c1, string ref1 = null, string ref2 = null, string ref3 = null)
	{
		thirdPerson1.Set(c1);
		thirdPerson2.Set(ref1);
		return GameLang.Parse(GetGameText(idLang), IsThirdPerson(c1), GetName(c1), ref1, ref2, ref3);
	}

	public static string Say(string idLang, string ref1, string ref2 = null, string ref3 = null, string ref4 = null)
	{
		thirdPerson1.Set(ref1);
		thirdPerson2.Set(ref2);
		return SayRaw(GameLang.Parse(GetGameText(idLang), IsThirdPerson(ref1), ref1, ref2, ref3, ref4));
	}

	public static string Say(string idLang, Card c1, Card c2, string ref1 = null, string ref2 = null)
	{
		thirdPerson1.Set(c1);
		thirdPerson2.Set(c2);
		return SayRaw(GameLang.Parse(GetGameText(idLang), IsThirdPerson(c1), GetName(c1), GetName(c2), ref1, ref2));
	}

	public static string Say(string idLang, Card c1, string ref1 = null, string ref2 = null, string ref3 = null)
	{
		thirdPerson1.Set(c1);
		thirdPerson2.Set(ref1);
		return SayRaw(GameLang.Parse(GetGameText(idLang), IsThirdPerson(c1), GetName(c1), ref1, ref2, ref3));
	}

	public static string Say(string idLang, Card c1, int i, string ref1 = null)
	{
		thirdPerson1.Set(c1);
		thirdPerson2.Set(ref1);
		return SayRaw(GameLang.Parse(GetGameText(idLang), IsThirdPerson(i), GetName(c1), i.ToString() ?? "", ref1));
	}

	public static string Say(string idLang, int i, string ref1 = null, string ref2 = null)
	{
		return SayRaw(GameLang.Parse(GetGameText(idLang), IsThirdPerson(i), ref1, ref2));
	}

	public static string Say(string idLang)
	{
		return SayRaw(GetGameText(idLang));
	}

	public static string SayNothingHappen()
	{
		return Say("nothingHappens");
	}

	public static string SayCannotUseHere()
	{
		return Say("cannot_use_here");
	}

	public static string SayInvalidAction()
	{
		return Say("invalidAction");
	}

	public static void SayGod(string s, Card owner = null)
	{
		//IL_0005: Unknown result type (might be due to invalid IL or missing references)
		SetColor(colors.TalkGod);
		Say(s.Bracket());
		owner?.SayRaw("@1" + s);
	}

	public static string SayRaw(string text)
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		//IL_005b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0060: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		if (ignoreAll)
		{
			currentColor = colors.Default;
			return "";
		}
		ToUpperFirst(text);
		if (Object.op_Implicit((Object)(object)feed))
		{
			feed.System(text);
		}
		if (Object.op_Implicit((Object)(object)mainText))
		{
			mainText.Append(text, currentColor);
		}
		currentColor = colors.Default;
		alwaysVisible = false;
		EClass.game.log.Add(text);
		return text;
	}

	public static void Append(Sprite sprite)
	{
		mainText.Append(sprite);
	}

	public static void AquireItem(string itemName)
	{
		Say("getItem", itemName ?? "");
	}

	public static void Nerun(string lang, string idPortrait = "UN_nerun")
	{
		//IL_0042: Unknown result type (might be due to invalid IL or missing references)
		string text = GameLang.Convert(lang.lang());
		if (Object.op_Implicit((Object)(object)feed))
		{
			feed.Nerun(text, idPortrait);
		}
		else if (Object.op_Implicit((Object)(object)mainText))
		{
			mainText.Append(text.Bracket(1), colors.Talk);
		}
	}

	public static void SayHomeMember(string lang)
	{
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		string text = GameLang.Convert(lang.lang());
		if (Object.op_Implicit((Object)(object)feed))
		{
			feed.Nerun(text);
		}
		else if (Object.op_Implicit((Object)(object)mainText))
		{
			mainText.Append(text.Bracket(1), colors.Talk);
		}
	}

	public static void SayPic(Card c, string lang)
	{
		//IL_0047: Unknown result type (might be due to invalid IL or missing references)
		if (c != null)
		{
			string text = GameLang.Convert(lang.lang());
			if (Object.op_Implicit((Object)(object)feed))
			{
				feed.SayRaw(c, text);
			}
			else if (Object.op_Implicit((Object)(object)mainText))
			{
				mainText.Append(text.Bracket(1), colors.Talk);
			}
		}
	}

	public static void SayPic(string idPortrait, string lang, string _idPop = null)
	{
		//IL_0043: Unknown result type (might be due to invalid IL or missing references)
		string text = GameLang.Convert(lang.lang());
		if (Object.op_Implicit((Object)(object)feed))
		{
			feed.SayRaw(idPortrait, text, _idPop);
		}
		else if (Object.op_Implicit((Object)(object)mainText))
		{
			mainText.Append(text.Bracket(1), colors.Talk);
		}
	}

	public static PopItem Talk(Card c, string id)
	{
		//IL_0051: Unknown result type (might be due to invalid IL or missing references)
		PopItem result = null;
		if (c == null)
		{
			return null;
		}
		string text = GameLang.Convert(c.GetTalkText(id, stripPun: true));
		if (Object.op_Implicit((Object)(object)feed) && c != null)
		{
			result = feed.SayRaw(c, text);
		}
		else if (Object.op_Implicit((Object)(object)mainText))
		{
			mainText.Append(text.Bracket(1), colors.Talk);
		}
		return result;
	}

	public static PopItem TalkHomeMemeber(string id)
	{
		Chara chara = null;
		if (EClass.Branch != null)
		{
			for (int i = 0; i < 99; i++)
			{
				chara = EClass.Branch.members.RandomItem();
				if (chara != EClass.pc)
				{
					break;
				}
			}
		}
		if (chara == null)
		{
			chara = EClass.pc;
		}
		return Talk(chara, id);
	}

	public static PopItem TalkMaid(string id)
	{
		foreach (Chara chara in EClass._map.charas)
		{
			if (chara.uid == EClass.Branch?.uidMaid)
			{
				return Talk(chara, id);
			}
		}
		return TalkHomeMemeber(id);
	}

	public static string GetGameText(string idLang, Card card = null)
	{
		//IL_007f: Unknown result type (might be due to invalid IL or missing references)
		LangGame.Row row = EClass.core.sources.langGame.map.TryGetValue(idLang);
		if (row == null)
		{
			return idLang.lang();
		}
		if (!row.effect.IsEmpty() && row.effect == "destroy")
		{
			mainText.Append(mainText.spriteDestroy);
		}
		if (!row.color.IsEmpty() && colors.colors.TryGetValue(row.color, out var value))
		{
			SetColor(value);
		}
		if (!row.sound.IsEmpty())
		{
			EClass.Sound.Play(row.sound);
		}
		return row.GetText("text").Split(Environment.NewLine.ToCharArray()).RandomItem();
	}

	public static string GetName(Card c)
	{
		if (c == null)
		{
			return "null";
		}
		if (c.IsPC)
		{
			return "you".lang();
		}
		if (!alwaysVisible && (EClass.pc.isBlind || !EClass.pc.CanSee(c)) && c.parent == EClass._zone)
		{
			return (c.isChara ? "someone" : "something").lang();
		}
		return c.Name;
	}

	public static bool IsThirdPerson(Card c)
	{
		if (c == null)
		{
			return false;
		}
		if (c.IsPC || c.Num > 1)
		{
			return false;
		}
		return true;
	}

	public static bool IsThirdPerson(string n)
	{
		if (!int.TryParse(n, out var result))
		{
			if (n.IsEmpty() || !int.TryParse(n.Split(' ')[0], out var result2))
			{
				return true;
			}
			return IsThirdPerson(result2);
		}
		return IsThirdPerson(result);
	}

	public static bool IsThirdPerson(int i)
	{
		return i <= 1;
	}

	public static void NewLine()
	{
		if (Object.op_Implicit((Object)(object)mainText))
		{
			mainText.NewLine();
		}
	}

	public unsafe static void ToUpperFirst(string str)
	{
		if (str != null)
		{
			fixed (char* ptr = str)
			{
				*ptr = char.ToUpper(*ptr);
			}
		}
	}

	static Msg()
	{
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
	}
}
