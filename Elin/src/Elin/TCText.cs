using System;
using UnityEngine;
using UnityEngine.UI;

public class TCText : TCUI
{
	public static string[] popIDs = new string[4] { "PopTextSys", "PopTextGod", "PopTextASMR", "PopTextOPA" };

	public PopManager pop;

	[NonSerialized]
	public PopItemText lastEmo;

	public override Vector3 FixPos
	{
		get
		{
			//IL_0005: Unknown result type (might be due to invalid IL or missing references)
			return TC._setting.textPos;
		}
	}

	public void Say(string s, float duration = 0f)
	{
		//IL_0128: Unknown result type (might be due to invalid IL or missing references)
		//IL_012e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0132: Unknown result type (might be due to invalid IL or missing references)
		//IL_0138: Unknown result type (might be due to invalid IL or missing references)
		//IL_0177: Unknown result type (might be due to invalid IL or missing references)
		//IL_017d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0181: Unknown result type (might be due to invalid IL or missing references)
		//IL_0187: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d6: Unknown result type (might be due to invalid IL or missing references)
		//IL_00dc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e6: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ac: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b2: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b6: Unknown result type (might be due to invalid IL or missing references)
		//IL_01bc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00aa: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ae: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b4: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01fe: Unknown result type (might be due to invalid IL or missing references)
		//IL_0202: Unknown result type (might be due to invalid IL or missing references)
		//IL_0208: Unknown result type (might be due to invalid IL or missing references)
		if (s.IsEmpty())
		{
			return;
		}
		string id;
		float chance;
		while (ExtractSoundTag(ref s, out id, out chance))
		{
			if (Rand.rndf(1f) <= chance)
			{
				owner.PlaySound(id);
			}
		}
		PopItem p;
		switch (s[0])
		{
		case '(':
			p = pop.PopText(s, null, EMono.core.config.ui.balloonBG ? "PopText_alt" : "PopTextThinking", default, default, duration);
			break;
		case '*':
			p = pop.PopText(s, null, "PopTextOno", default, default, duration);
			break;
		case '@':
		{
			int num = int.Parse(s[1].ToString());
			p = pop.PopText(s.Substring(2), null, popIDs[num], default, default, duration);
			if (num == 3)
			{
				Shaker.ShakeCam("opa");
			}
			break;
		}
		case '^':
			p = pop.PopText(s.Substring(1), null, "PopTextBroadcast", default, default, duration);
			break;
		case '|':
			p = pop.PopText(s.Substring(1), null, "PopTextAbility", default, default, duration);
			break;
		default:
			p = pop.PopText(s, null, EMono.core.config.ui.balloonBG ? "PopText_alt" : "PopText", default, default, duration);
			break;
		}
		if (!Object.op_Implicit((Object)(object)p))
		{
			return;
		}
		EMono.core.actionsNextFrame.Add(() =>
		{
			if ((Object)(object)p != (Object)null && (Object)(object)((Component)p).gameObject != (Object)null)
			{
				((Component)(object)p).RebuildLayout(recursive: true);
				ContentSizeFitter[] componentsInChildren = ((Component)p).GetComponentsInChildren<ContentSizeFitter>();
				for (int i = 0; i < componentsInChildren.Length; i++)
				{
					((Behaviour)componentsInChildren[i]).enabled = false;
				}
				LayoutGroup[] componentsInChildren2 = ((Component)p).GetComponentsInChildren<LayoutGroup>();
				for (int i = 0; i < componentsInChildren2.Length; i++)
				{
					((Behaviour)componentsInChildren2[i]).enabled = false;
				}
			}
		});
	}

	public void ShowEmo(Emo emo, float duration)
	{
		//IL_0056: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_005f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0065: Unknown result type (might be due to invalid IL or missing references)
		Sprite sprite = SpriteSheet.Get("Media/Graphics/Icon/icons_32", "emo_" + emo);
		if ((Object)(object)lastEmo != (Object)null)
		{
			pop.Kill(lastEmo);
		}
		lastEmo = pop.PopText("", sprite, "PopTextEmo", default, default, duration);
	}

	public override void OnDraw(ref Vector3 pos)
	{
		//IL_001b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_0028: Unknown result type (might be due to invalid IL or missing references)
		if (!((Behaviour)pop).enabled)
		{
			render.RemoveTC(this);
			return;
		}
		Vector3 pos2 = pos;
		lastPos = pos;
		base.OnDraw(ref pos2);
	}

	public override void OnKill()
	{
		DrawImmediate(ref lastPos);
		pop.CopyAll(EMono.ui.rectDynamic);
		pop.KillAll(instant: true);
	}

	private static bool ExtractSoundTag(ref string text, out string id, out float chance)
	{
		id = null;
		chance = 1f;
		int num = text.IndexOf("<sound=", StringComparison.Ordinal);
		if (num == -1)
		{
			return false;
		}
		int num2 = text.IndexOf('>', num);
		if (num2 == -1)
		{
			return false;
		}
		int num3 = num + 7;
		string text2 = text.Substring(num3, num2 - num3);
		int num4 = text2.IndexOf(',');
		if (num4 == -1)
		{
			id = text2;
		}
		else
		{
			id = text2[..num4];
			float.TryParse(text2[(num4 + 1)..], out chance);
		}
		text = text.Remove(num, num2 - num + 1);
		chance = Mathf.Clamp01(chance);
		return true;
	}
}
