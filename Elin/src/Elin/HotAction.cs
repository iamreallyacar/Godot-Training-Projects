using Newtonsoft.Json;
using UnityEngine;
using UnityEngine.UI;

public class HotAction : HotItem
{
	[JsonProperty]
	public int _bgColor;

	[JsonProperty]
	public string text;

	public Color bgColor
	{
		get
		{
			//IL_0006: Unknown result type (might be due to invalid IL or missing references)
			//IL_000b: Unknown result type (might be due to invalid IL or missing references)
			return Color32.op_Implicit(IntColor.FromInt(_bgColor));
		}
		set
		{
			_bgColor = IntColor.ToInt(ref value);
		}
	}

	public override Color SpriteColor
	{
		get
		{
			//IL_0011: Unknown result type (might be due to invalid IL or missing references)
			//IL_0018: Unknown result type (might be due to invalid IL or missing references)
			if (!CanChangeIconColor || _bgColor == 0)
			{
				return base.SpriteColor;
			}
			return bgColor;
		}
	}

	public virtual string Id => "";

	public virtual bool CanChangeIconColor => false;

	public virtual bool CanName => true;

	public override string Name => text.IsEmpty(("hotAction" + Id).lang());

	public override string pathSprite => "icon_hot" + Id;

	public override void OnClick(ButtonHotItem b, Hotbar h)
	{
		if (!EClass.player.CanAcceptInput())
		{
			SE.Beep();
		}
		else
		{
			Perform();
		}
	}

	public virtual void Perform()
	{
	}

	public override void OnShowContextMenu(UIContextMenu m)
	{
		base.OnShowContextMenu(m);
		if (CanName)
		{
			m.AddButton("changeName", () =>
			{
				Dialog.InputName("dialogChangeName", text.IsEmpty(""), (bool cancel, string t) =>
				{
					if (!cancel)
					{
						text = t;
					}
				});
			});
		}
		if (!CanChangeIconColor)
		{
			return;
		}
		m.AddButton("actChangeColor", () =>
		{
			//IL_001e: Unknown result type (might be due to invalid IL or missing references)
			//IL_0023: Unknown result type (might be due to invalid IL or missing references)
			//IL_0009: Unknown result type (might be due to invalid IL or missing references)
			if (_bgColor == 0)
			{
				bgColor = Color.white;
			}
			EClass.ui.AddLayer<LayerColorPicker>().SetColor(bgColor, Color.white, (PickerState state, Color _c) =>
			{
				//IL_0001: Unknown result type (might be due to invalid IL or missing references)
				//IL_0012: Unknown result type (might be due to invalid IL or missing references)
				bgColor = _c;
				((Graphic)button.icon).color = _c;
			});
		});
	}
}
