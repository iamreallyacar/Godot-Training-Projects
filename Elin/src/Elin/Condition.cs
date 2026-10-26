using System;
using UnityEngine;

public class Condition : BaseCondition
{
	public static bool ignoreEffect;

	public virtual bool IsKilled => value <= 0;

	public virtual string TextDuration
	{
		get
		{
			string text;
			if (!isPerfume)
			{
				text = value.ToString();
				if (text == null)
				{
					return "";
				}
			}
			else
			{
				text = "";
			}
			return text;
		}
	}

	public override BaseNotification CreateNotification()
	{
		return new NotificationCondition
		{
			condition = this
		};
	}

	public static T Create<T>(int power = 100, Action<T> onCreate = null) where T : Condition
	{
		return (T)Create(typeof(T).Name, power, (Condition c) =>
		{
			onCreate(c as T);
		});
	}

	public static Condition Create(string alias, int power = 100, Action<Condition> onCreate = null)
	{
		SourceStat.Row row = EClass.sources.stats.alias.TryGetValue(alias);
		if (row == null)
		{
			row = EClass.sources.stats.alias["ConWet"];
			Debug.LogError((object)("#source can't create condition from alias '" + alias + "'"));
		}
		string text = row.type.IsEmpty(alias);
		Condition condition = ClassCache.Create<Condition>(text, "Elin");
		if (condition == null)
		{
			condition = new ConWet();
			row = EClass.sources.stats.alias["ConWet"];
			ModUtil.LogModError("source condition row '" + alias + "' has invalid type '" + text + "'", row);
		}
		condition.power = power;
		condition.id = row.id;
		condition._source = row;
		onCreate?.Invoke(condition);
		return condition;
	}

	public virtual void OnStacked(int p)
	{
		value += EvaluateTurn(p);
		if (MaxDuration != 0 && value > MaxDuration)
		{
			value = MaxDuration;
		}
		SetPhase();
	}

	public Condition SetPerfume(int duration = 3)
	{
		isPerfume = true;
		value = duration;
		return this;
	}

	public override void Tick()
	{
		Mod(-1);
	}

	public virtual void OnCalculateFov(Fov fov, ref int radius, ref float power)
	{
	}

	public virtual void OnCreateFov(Fov fov)
	{
	}

	public override void OnValueChanged()
	{
		if (value <= 0)
		{
			Kill();
		}
	}

	public void Kill(bool silent = false)
	{
		value = 0;
		owner.conditions.Remove(this);
		if (!silent && !owner.isDead && !source.textEnd.IsEmpty())
		{
			owner.Say(source.GetText("textEnd"), owner, RefString1);
		}
		PlayEndEffect();
		if (elements != null)
		{
			elements.SetParent();
		}
		OnRemoved();
		if (EmoIcon != Emo2.none && owner.emoIcon == EmoIcon)
		{
			owner.emoIcon = Emo2.none;
			foreach (Condition condition in owner.conditions)
			{
				condition.RefreshEmoIcon();
			}
			owner.renderer?.orbit?.RefreshAll();
		}
		owner.SetDirtySpeed();
		if (ShouldRefresh)
		{
			owner.Refresh();
		}
	}
}
