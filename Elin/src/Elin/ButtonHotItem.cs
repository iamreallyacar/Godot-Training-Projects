using System;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class ButtonHotItem : ButtonGridDrag
{
	[NonSerialized]
	public new int index;

	public WidgetHotbar widget;

	public override float extFixY => 10f;

	public override void RefreshItem()
	{
		//IL_010a: Unknown result type (might be due to invalid IL or missing references)
		//IL_023e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0248: Expected Obj, but got Unknown
		//IL_0149: Unknown result type (might be due to invalid IL or missing references)
		//IL_0153: Expected Obj, but got Unknown
		//IL_0199: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b6: Unknown result type (might be due to invalid IL or missing references)
		//IL_01bb: Unknown result type (might be due to invalid IL or missing references)
		HotItem item = base.item as HotItem;
		bool flag = item != null;
		instantClick = !widget.hotbar.IsUserHotbar;
		((UnityEventBase)((Button)this).onClick).RemoveAllListeners();
		dragParent = ((flag && widget.CanRegisterItem) ? widget : null);
		((Behaviour)icon).enabled = flag;
		((Selectable)this).interactable = flag || widget.CanRegisterItem || !widget.IsSealed;
		if (flag && item.Hidden)
		{
			((Behaviour)icon).enabled = false;
			((Selectable)this).interactable = false;
		}
		((Component)(object)mainText).SetActive(widget.extra.showShortcut);
		((Selectable)this).image.sprite = Core.Instance.refs.spritesHighlight[0];
		HotItem hotItem = item;
		((Selectable)this).transition = (Transition)((hotItem == null) ? 2 : ((int)hotItem.Transition));
		if (flag)
		{
			item.button = this;
			item.hotbar = widget.hotbar;
			((UnityEvent)((Button)this).onClick).AddListener((UnityAction)(() =>
			{
				//IL_0052: Unknown result type (might be due to invalid IL or missing references)
				//IL_0057: Unknown result type (might be due to invalid IL or missing references)
				//IL_005c: Unknown result type (might be due to invalid IL or missing references)
				if (EClass.ui.BlockInput)
				{
					SE.BeepSmall();
				}
				else if (WidgetHotbar.registering)
				{
					RegisterHotbar();
				}
				else
				{
					if (!widget.Visible)
					{
						widget.ToggleVisible();
					}
					UIButton.buttonPos = Vector2.op_Implicit(((Component)this).transform.position);
					item.OnClick(this, widget.hotbar);
					EInput.Consume(0);
				}
			}));
			onRightClick = () =>
			{
				item.OnRightClick(this);
			};
			tooltip.enable = !item.TextTip.IsEmpty();
			tooltip.offset = new Vector3(0f, (float)((((Component)widget).transform.position.y < 200f) ? 70 : (-20)), 0f);
			tooltip.onShowTooltip = (UITooltip t) =>
			{
				string textTip = item.TextTip;
				((Text)t.textMain).text = textTip;
			};
			((Graphic)icon).material = (item.UseUIObjMaterial ? EClass.core.refs.matUIObj : null);
			item.SetImage(icon);
			Refresh();
			return;
		}
		((Component)(object)subText).SetActive(enable: false);
		tooltip.enable = false;
		((UnityEvent)((Button)this).onClick).AddListener((UnityAction)(() =>
		{
			if (EClass.ui.BlockInput)
			{
				SE.BeepSmall();
			}
			else if (WidgetHotbar.registering)
			{
				RegisterHotbar();
			}
			else
			{
				widget.OnClickEmptyItem(this);
			}
		}));
		onRightClick = null;
	}

	public void Refresh()
	{
		if (item != null)
		{
			HotItem hotItem = item as HotItem;
			if (Object.op_Implicit((Object)(object)subText))
			{
				hotItem.SetSubText(subText);
			}
			if (hotItem.Thing != null)
			{
				card = hotItem.Thing;
			}
		}
	}

	public void RegisterHotbar()
	{
		SE.SelectHotitem();
		widget.SetItem(this, WidgetHotbar.registeringItem);
		Core.Instance.ui.RemoveLayer<LayerRegisterHotbar>();
	}

	public override void OnHover()
	{
		if (!WidgetHotbar.registering)
		{
			base.OnHover();
		}
	}
}
