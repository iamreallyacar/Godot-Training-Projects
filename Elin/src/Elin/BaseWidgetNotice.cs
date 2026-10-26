using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class BaseWidgetNotice : Widget
{
	public Sprite[] sprites;

	public List<BaseNotification> list = new List<BaseNotification>();

	public VerticalLayoutGroup layout;

	public VerticalLayoutGroup layout2;

	public ItemNotice mold;

	private bool activating = true;

	protected bool dirty;

	public sealed override void OnActivate()
	{
		if (!Object.op_Implicit((Object)(object)mold))
		{
			mold = ((Component)(object)layout).CreateMold<ItemNotice>((string)null);
		}
		_OnActivate();
		RefreshLayout();
		((Component)(object)layout).RebuildLayout(recursive: true);
		if (Object.op_Implicit((Object)(object)layout2))
		{
			((Component)(object)layout2).RebuildLayout(recursive: true);
		}
		activating = false;
		_RefreshAll();
	}

	public virtual void _OnActivate()
	{
	}

	private void OnEnable()
	{
		((MonoBehaviour)this).InvokeRepeating("_RefreshAll", 0.1f, 0.2f);
	}

	private void OnDisable()
	{
		((MonoBehaviour)this).CancelInvoke();
	}

	public void _RefreshAll()
	{
		//IL_0012: Unknown result type (might be due to invalid IL or missing references)
		((LayoutGroup)layout).childAlignment = RectPositionToTextAnchor(config.pivot);
		OnRefresh();
		foreach (BaseNotification n in list)
		{
			n.Refresh();
			((Component)(object)n.item).SetActive(n.Visible, (bool enabled) =>
			{
				if (enabled)
				{
					((Component)(object)n.item.button).RebuildLayout(recursive: true);
				}
				dirty = true;
			});
		}
		Sort();
		if (dirty)
		{
			((Component)(object)layout).RebuildLayout();
			if (Object.op_Implicit((Object)(object)layout2))
			{
				((Component)(object)layout2).RebuildLayout(recursive: true);
			}
			dirty = false;
		}
	}

	public void Sort()
	{
		IList<BaseNotification> list = this.list.Copy();
		list.Sort((BaseNotification a, BaseNotification b) => b.GetSortVal() - a.GetSortVal());
		for (int num = 0; num < list.Count; num++)
		{
			((Component)list[num].item).transform.SetSiblingIndex(4 + num);
		}
	}

	public virtual void OnRefresh()
	{
	}

	public ItemNotice Add(BaseNotification n, Transform parent = null)
	{
		//IL_006c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0076: Expected Obj, but got Unknown
		list.Add(n);
		LayoutGroup val = (LayoutGroup)(((object)n.GetLayoutGroup()) ?? ((object)layout));
		ItemNotice itemNotice = Util.Instantiate<ItemNotice>(n.GetMold() ?? mold, (Component)(object)(parent ?? ((Component)val).transform));
		((UnityEvent)((Button)itemNotice.button).onClick).AddListener((UnityAction)(() =>
		{
			if (EMono.scene.actionMode == ActionMode.NoMap)
			{
				BaseCore.Instance.WaitForEndOfFrame(n.OnClick);
			}
			else
			{
				n.OnClick();
			}
		}));
		Sprite val2 = n.Sprite;
		if (n.idSprite != -1)
		{
			val2 = sprites[n.idSprite];
		}
		if (Object.op_Implicit((Object)(object)val2))
		{
			itemNotice.button.icon.sprite = val2;
		}
		((Graphic)((Selectable)itemNotice.button).image).raycastTarget = n.Interactable;
		itemNotice.button.tooltip.enable = n.onShowTooltip != null;
		itemNotice.button.tooltip.onShowTooltip = n.onShowTooltip;
		n.item = itemNotice;
		n.Refresh();
		n.OnInstantiate();
		if (!activating)
		{
			((Component)(object)val).RebuildLayout(recursive: true);
			Sort();
		}
		return itemNotice;
	}

	public void Remove(BaseNotification n)
	{
		list.Remove(n);
		if (Object.op_Implicit((Object)(object)n.item))
		{
			Object.DestroyImmediate((Object)(object)((Component)n.item).gameObject);
		}
	}

	public override void OnSetContextMenu(UIContextMenu m)
	{
		m.AddChild("style").AddSlider("toggleButtonBG", (float a) => a.ToString() ?? "", config.skin.button, (float a) =>
		{
			config.skin.button = (int)a;
			ApplySkin();
		}, 0f, config.skin.Skin.buttons.Count - 1, isInt: true);
		SetBaseContextMenu(m);
	}

	public void RefreshLayout()
	{
		//IL_003d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0049: Unknown result type (might be due to invalid IL or missing references)
		SkinAsset_Button button = ((Component)this).GetComponent<SkinRoot>().Config.Button;
		int y = button.size.y;
		foreach (BaseNotification item in list)
		{
			RectTransform val = ((Component)(object)item.item).Rect();
			val.sizeDelta = new Vector2(val.sizeDelta.x, (float)y);
		}
		((HorizontalOrVerticalLayoutGroup)layout).spacing = button.spacing.y;
	}

	public override void OnApplySkin()
	{
		RefreshLayout();
	}
}
