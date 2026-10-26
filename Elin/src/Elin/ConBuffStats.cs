using System.Collections.Generic;
using UnityEngine;

public class ConBuffStats : Condition
{
	public override string Name => (IsDebuff ? "debuff" : "buff").lang();

	public override ConditionType Type
	{
		get
		{
			if (!IsDebuff)
			{
				return ConditionType.Buff;
			}
			return ConditionType.Debuff;
		}
	}

	public bool IsDebuff => refVal2 == 222;

	public override int MaxDuration
	{
		get
		{
			if (!IsDebuff)
			{
				return 0;
			}
			return base.MaxDuration;
		}
	}

	public override bool AllowMultipleInstance => true;

	public override bool UseElements => true;

	public override bool IsOverrideConditionMet(Condition c, int turn)
	{
		if ((c as ConBuffStats).IsDebuff == IsDebuff)
		{
			return base.IsOverrideConditionMet(c, turn);
		}
		return true;
	}

	public override int EvaluateTurn(int p)
	{
		if (refVal2 == 268)
		{
			return 7;
		}
		return base.EvaluateTurn(p) * ((refVal == 79) ? 50 : 100) / 100;
	}

	public override bool ShouldOverride(Condition c)
	{
		return true;
	}

	public override int GetPhase()
	{
		return 0;
	}

	public override Color GetColor(SkinColorProfile c)
	{
		//IL_0010: Unknown result type (might be due to invalid IL or missing references)
		//IL_0009: Unknown result type (might be due to invalid IL or missing references)
		if (!IsDebuff)
		{
			return c.textGood;
		}
		return c.textBad;
	}

	public override string GetPhaseStr()
	{
		return GetText();
	}

	public override string GetText()
	{
		string[] list = Lang.GetList("buff_" + EClass.sources.elements.map[refVal].alias);
		if (list != null)
		{
			if (!IsDebuff)
			{
				return list[0];
			}
			return list[1];
		}
		return base.GetPhaseStr();
	}

	public override void PlayEffect()
	{
		//IL_0050: Unknown result type (might be due to invalid IL or missing references)
		//IL_0056: Unknown result type (might be due to invalid IL or missing references)
		if (!Condition.ignoreEffect)
		{
			owner.PlaySound(IsDebuff ? "debuff" : "buff");
			owner.PlayEffect(IsDebuff ? "debuff" : "buff");
			owner.Say(IsDebuff ? "buffStats_curse" : "buffStats", owner, EClass.sources.elements.map[refVal].GetName().ToLower());
		}
	}

	public override bool CanStack(Condition c)
	{
		if (c is ConBuffStats conBuffStats)
		{
			return conBuffStats.refVal == refVal;
		}
		return true;
	}

	public override void SetOwner(Chara _owner, bool onDeserialize = false)
	{
		base.SetOwner(_owner);
		elements.SetBase(refVal, CalcValue() * ((!IsDebuff) ? 1 : (-1)));
		elements.SetParent(owner);
	}

	public int CalcValue()
	{
		if (refVal2 == 268)
		{
			return 100 + (int)Mathf.Sqrt((float)power) * 2;
		}
		if (refVal == 79)
		{
			return (int)Mathf.Max(5f, Mathf.Sqrt((float)power) * 1.5f + 20f);
		}
		return (int)Mathf.Max(5f, Mathf.Sqrt((float)power) * 2f - 15f);
	}

	public override void OnWriteNote(List<string> list)
	{
		list.Add((IsDebuff ? "hintDebuffStats" : "hintBuffStats").lang(sourceElement.GetName(), CalcValue().ToString() ?? ""));
	}
}
