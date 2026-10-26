using System;
using System.Collections.Generic;
using Newtonsoft.Json;
using UnityEngine;

public class BaseStats : EClass
{
	public static Chara CC;

	[JsonProperty]
	public int id;

	public SourceStat.Row _source;

	public SourceStat.Row source
	{
		get
		{
			SourceStat.Row row = _source;
			if (row == null)
			{
				SourceStat.Row row2 = EClass.sources.stats.map.TryGetValue(id) ?? EClass.sources.stats.alias["ConWet"];
				SourceStat.Row row3 = row2;
				_source = row2;
				row = row3;
			}
			return row;
		}
	}

	public virtual Emo2 EmoIcon => Emo2.none;

	public virtual ConditionType Type => source.group.ToEnum<ConditionType>();

	public virtual string idSprite => source.element.IsEmpty(source.alias);

	public virtual bool ShowInWidget => true;

	public virtual Chara Owner => CC;

	public virtual Color GetColor(Gradient gradient)
	{
		//IL_0000: Unknown result type (might be due to invalid IL or missing references)
		return Color.white;
	}

	public virtual Color GetColor(SkinColorProfile c)
	{
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		return GetColor(c.gradients[source.colors.IsEmpty("default")]);
	}

	public Color GetColor()
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		return GetColor(SkinManager.CurrentColors);
	}

	public virtual string GetText()
	{
		return null;
	}

	public virtual string GetPhaseStr()
	{
		return GetText();
	}

	public virtual int GetValue()
	{
		return 0;
	}

	public virtual int GetSortVal()
	{
		return source.id;
	}

	public virtual Sprite GetSprite()
	{
		return SpriteSheet.Get("Media/Graphics/Icon/Element/icon_elements", idSprite) ?? EClass.core.refs.spriteDefaultCondition;
	}

	public virtual void SetText(UIText t, SkinColorProfile cols = null)
	{
		//IL_002d: Unknown result type (might be due to invalid IL or missing references)
		if ((Object)(object)cols == (Object)null)
		{
			cols = EClass.ui.skins.currentSkin.colors._default;
		}
		t.SetText(GetText(), GetColor(cols));
	}

	public virtual int GetPhase()
	{
		return 0;
	}

	public void PopText()
	{
		//IL_004c: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0066: Unknown result type (might be due to invalid IL or missing references)
		//IL_006b: Unknown result type (might be due to invalid IL or missing references)
		//IL_009d: Unknown result type (might be due to invalid IL or missing references)
		if (EClass.core.IsGameStarted && Owner.ShouldShowMsg)
		{
			string phaseStr = GetPhaseStr();
			if (!phaseStr.IsEmpty() && !(phaseStr == "#"))
			{
				Popper popper = EClass.scene.popper.Pop(Owner.renderer.PositionCenter(), "Condition");
				Color c = GetColor() * 1.3f;
				c.r += 0.3f;
				c.g += 0.3f;
				c.b += 0.3f;
				popper.SetText(phaseStr, c);
			}
		}
	}

	public virtual void WriteNote(UINote n, Action<UINote> onWriteNote = null)
	{
		n.Clear();
		n.AddHeader(source.GetName());
		string text = (Lang.Has("contype_" + Type) ? ("(" + ("contype_" + Type).lang() + ") ") : "");
		n.AddText("NoteText_flavor_element", text + source.GetDetail());
		_WriteNote(n);
		n.Build();
	}

	public virtual void _WriteNote(UINote n, bool asChild = false)
	{
		List<string> list = new List<string>();
		string[] nullify = source.nullify;
		foreach (string key in nullify)
		{
			list.Add("hintNullify".lang(EClass.sources.stats.alias[key].GetName()));
		}
		if (list.Count <= 0)
		{
			return;
		}
		if (!asChild)
		{
			n.Space(8);
		}
		foreach (string item in list)
		{
			n.AddText("_bullet".lang() + item);
		}
	}
}
