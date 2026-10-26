using System;
using System.Collections.Generic;
using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using UnityEngine;
using UnityEngine.UI;

public class WidgetHotbar : Widget, IDragParent
{
	public class Extra
	{
		public int iconSize = 2;

		public int width = 1;

		public int rows;

		public bool showShortcut;

		public bool vertical;

		public bool visible;

		public bool alwaysShow;

		public bool reverse;

		public bool autoSize;
	}

	public static bool registering;

	public static bool dirtyCurrentItem;

	public static HotItem registeringItem;

	public static WidgetHotbar HotbarBuild;

	public static WidgetHotbar HotBarMainMenu;

	public static WidgetHotbar HotbarExtra;

	public int idHotbar;

	public GridLayoutGroup layout;

	public ButtonHotItem mold;

	public RawImage imageGrid;

	public Image imageSelect;

	public Hotbar.Type type;

	public bool useMask;

	[NonSerialized]
	public List<ButtonHotItem> buttons = new List<ButtonHotItem>();

	private bool showThisWidget;

	private float timeSinceBecomeVisible;

	public Extra extra => config.extra as Extra;

	public Hotbar hotbar => EMono.player.hotbars.bars[idHotbar];

	public bool Visible
	{
		get
		{
			return extra.visible;
		}
		set
		{
			extra.visible = value;
		}
	}

	public override bool ShowInBuildMode => extra.alwaysShow;

	public bool IsHotbarSpeed => idHotbar == 7;

	public bool CanRegisterItem => hotbar.IsUserHotbar;

	public override object CreateExtra()
	{
		return new Extra();
	}

	public override bool CanShowContextMenu()
	{
		if (hotbar.IsUserHotbar)
		{
			ButtonHotItem componentOf = InputModuleEX.GetComponentOf<ButtonHotItem>();
			if (Object.op_Implicit((Object)(object)componentOf) && componentOf.item != null)
			{
				return true;
			}
		}
		return base.CanShowContextMenu();
	}

	public override void OnActivate()
	{
		mold = ((Component)(object)layout).CreateMold<ButtonHotItem>((string)null);
		if (idHotbar == 2)
		{
			HotBarMainMenu = this;
		}
		if (idHotbar == 3)
		{
			HotbarBuild = this;
		}
		if (idHotbar == 5)
		{
			HotbarExtra = this;
		}
		if (extra.rows == 0)
		{
			extra.rows = hotbar.itemsPerPage;
		}
		hotbar.actor = this;
		Rebuild();
	}

	public override void OnChangeActionMode()
	{
		base.OnChangeActionMode();
		if (hotbar.dirty)
		{
			hotbar.dirty = false;
			Rebuild();
		}
		RefreshHighlight();
	}

	public void Rebuild()
	{
		//IL_002b: Unknown result type (might be due to invalid IL or missing references)
		//IL_013d: Unknown result type (might be due to invalid IL or missing references)
		buttons.Clear();
		layout.cellSize = EMono.setting.ui.iconSizes[extra.iconSize];
		layout.constraintCount = extra.width;
		layout.constraint = (Constraint)(extra.vertical ? 1 : 2);
		layout.startCorner = (Corner)(extra.reverse ? 3 : 0);
		int num = extra.rows;
		if (extra.autoSize)
		{
			num = 0;
			for (int i = 0; i < hotbar.CurrentPage.items.Count && hotbar.CurrentPage.items[i] != null; i++)
			{
				num++;
			}
		}
		int num2 = (num - 1) / extra.width + 1;
		int num3 = (extra.vertical ? extra.width : num2);
		int num4 = (extra.vertical ? num2 : extra.width);
		imageGrid.uvRect = new Rect(1f, 1f, (float)num3, (float)num4);
		((Component)(object)layout).DestroyChildren();
		for (int j = 0; j < num; j++)
		{
			ButtonHotItem buttonHotItem = Util.Instantiate<ButtonHotItem>(mold, (Component)(object)layout);
			buttonHotItem.index = j;
			((Text)buttonHotItem.mainText).text = ((j > 10) ? "" : ((j + 1).ToString() ?? ""));
			buttonHotItem.widget = this;
			buttons.Add(buttonHotItem);
			if (useMask)
			{
				((Component)buttonHotItem).gameObject.AddComponent<RectMask2D>();
			}
		}
		((Component)(object)layout).RebuildLayout();
		((Component)(object)this).RebuildLayout();
		RebuildPage();
	}

	public void RebuildPage(int page = -1)
	{
		hotbar.SetPage((page == -1) ? hotbar.currentPage : page);
		foreach (ButtonHotItem button in buttons)
		{
			HotItem item = hotbar.GetItem(button.index);
			button.SetItem(item);
		}
		SetVisible();
		RefreshHighlight();
	}

	public static void RebuildPages()
	{
		foreach (Widget item in EMono.ui.widgets.list)
		{
			WidgetHotbar widgetHotbar = item as WidgetHotbar;
			if (Object.op_Implicit((Object)(object)widgetHotbar))
			{
				widgetHotbar.RebuildPage();
			}
		}
	}

	public void SwitchPage()
	{
		SE.ClickGeneral();
		RebuildPage((hotbar.currentPage == 0) ? 1 : 0);
	}

	public HotItem GetItem(int index)
	{
		return hotbar.CurrentPage.items.TryGet(index, returnNull: true);
	}

	public void TryUse(int index)
	{
		HotItem item = GetItem(index);
		if (item == null)
		{
			SE.BeepSmall();
		}
		else
		{
			item.OnClick(item.button, hotbar);
		}
	}

	public void OnClickEmptyItem(ButtonHotItem b)
	{
		UIContextMenu uIContextMenu = EMono.ui.CreateContextMenu();
		SetShortcutMenu(b, uIContextMenu);
		uIContextMenu.Show();
	}

	public override void OnSetContextMenu(UIContextMenu m)
	{
		ButtonHotItem b = InputModuleEX.GetComponentOf<ButtonHotItem>();
		if (showThisWidget || !Object.op_Implicit((Object)(object)b) || b.item == null || IsSealed || b.widget.hotbar.IsLocked)
		{
			showThisWidget = false;
			_ = config.skin.Skin;
			UIContextMenu uIContextMenu = m.AddChild("setting");
			UIContextMenu uIContextMenu2 = m.AddChild("style");
			if (!IsSealed)
			{
				uIContextMenu.AddSlider("numSlot", (float n) => n.ToString() ?? "", extra.rows, (float a) =>
				{
					extra.rows = (int)a;
					hotbar.SetSlotNum((int)a);
					Rebuild();
					ClampToScreen();
				}, 1f, 20f, isInt: true, hideOther: false);
			}
			uIContextMenu2.AddSlider("iconSize", (float n) => n.ToString() ?? "", extra.iconSize, (float a) =>
			{
				extra.iconSize = (int)a;
				Rebuild();
				ClampToScreen();
			}, 0f, EMono.setting.ui.iconSizes.Count - 1, isInt: true);
			SetGridContextMenu(uIContextMenu2);
			uIContextMenu.AddToggle("vertical", extra.vertical, (bool a) =>
			{
				extra.vertical = a;
				Rebuild();
				ClampToScreen();
			});
			uIContextMenu.AddToggle("doubleBar", extra.width == 2, (bool a) =>
			{
				extra.width = ((!a) ? 1 : 2);
				Rebuild();
				ClampToScreen();
			});
			uIContextMenu.AddToggle("reverseOrder", extra.reverse, (bool a) =>
			{
				extra.reverse = a;
				Rebuild();
				ClampToScreen();
			});
			if (!IsSealed)
			{
				uIContextMenu.AddToggle("alwaysShow2", extra.alwaysShow, (bool a) =>
				{
					extra.alwaysShow = a;
				});
			}
			SetBaseContextMenu(m);
			if (IsSealed)
			{
				return;
			}
			m.AddButton("resetHotbar", () =>
			{
				Dialog.YesNo("dialogResetHotbar", () =>
				{
					EMono.player.hotbars.ResetHotbar(hotbar.id);
					SE.Trash();
				});
			});
			return;
		}
		m.AddButton("removeHotItem", () =>
		{
			hotbar.SetItem(null, b.index);
			RebuildPage();
		});
		b.item.OnShowContextMenu(m);
		m.AddToggle("alwaysShow", b.item.always, (bool on) =>
		{
			b.item.always = on;
		});
		m.AddButton("thisWidget", () =>
		{
			showThisWidget = true;
			EMono.core.actionsNextFrame.Add(() =>
			{
				ShowContextMenu();
			});
		});
	}

	public void SetShortcutMenu(ButtonHotItem b, UIContextMenu m)
	{
		Action<UIContextMenu, HotItem> action = (UIContextMenu _m, HotItem i) =>
		{
			_m.AddButton(i.Name, () =>
			{
				SetItem(b, i);
			});
		};
		UIContextMenu arg = m.AddChild("layerShortcuts");
		action(arg, new HotItemLayer
		{
			id = "LayerHelp"
		});
		action(arg, new HotItemLayer
		{
			id = "stash"
		});
		action(arg, new HotItemLayer
		{
			id = "LayerAbility"
		});
		action(arg, new HotItemLayer
		{
			id = "LayerChara"
		});
		action(arg, new HotItemLayer
		{
			id = "LayerJournal"
		});
		action(arg, new HotItemWidget
		{
			id = "Roster"
		});
		action(arg, new HotItemWidget
		{
			id = "Codex"
		});
		action(arg, new HotItemWidget
		{
			id = "Search"
		});
		action(arg, new HotItemWidget
		{
			id = "Tracker"
		});
		action(arg, new HotItemWidget
		{
			id = "Memo"
		});
		action(arg, new HotItemWidget
		{
			id = "QuestTracker"
		});
		arg = m.AddChild("utilShortcuts");
		action(arg, new HotItemToggle
		{
			type = HotItemToggle.Type.ToggleNoRoof
		});
		action(arg, new HotItemToggle
		{
			type = HotItemToggle.Type.muteBGM
		});
		action(arg, new HotItemToggle
		{
			type = HotItemToggle.Type.showBalloon
		});
		action(arg, new HotItemActionAudoDump());
		arg.AddButton("hotActionWidgetSet".lang(), () =>
		{
			SetItem(b, new HotItemWidgetSet().Register());
		});
		if (EMono.core.config.test.unsealWidgets)
		{
			arg = m.AddChild("menuShortcuts");
			action(arg, new HotItemContext
			{
				id = "system"
			});
			if (Object.op_Implicit((Object)(object)this) == IsHotbarSpeed)
			{
				arg = m.AddChild("uniqueShortcuts");
				action(arg, new HotItemSpeed
				{
					id = 0
				});
				action(arg, new HotItemSpeed
				{
					id = 1
				});
				action(arg, new HotItemSpeed
				{
					id = 2
				});
				action(arg, new HotItemSpeed
				{
					id = 3
				});
			}
		}
		arg = m.AddChild("specialShortcuts");
		action(arg, new HotItemTogglePage());
		action(arg, new HotItemToggleVisible());
		m.AddButton("registerPos".lang(), () =>
		{
			SetItem(b, new HotItemFocusPos
			{
				zone = EMono.game.activeZone,
				x = EMono.pc.pos.x,
				y = EMono.pc.pos.z
			});
		});
		m.AddButton("hotActionEQSet".lang(), () =>
		{
			SetItem(b, new HotItemEQSet().Register());
		});
		m.AddButton("hotActionSleep".lang(), () =>
		{
			SetItem(b, new HotItemActionSleep());
		});
		m.AddButton("hotActionBinocular".lang(), () =>
		{
			SetItem(b, new HotItemActionBinocular());
		});
	}

	public void SetItem(ButtonHotItem b, HotItem item)
	{
		item = hotbar.SetItem(item, b.index);
		b.SetItem(item);
		RefreshHighlight();
		SetVisible();
	}

	public static void RefreshHighlights()
	{
		foreach (Widget item in EMono.ui.widgets.list)
		{
			WidgetHotbar widgetHotbar = item as WidgetHotbar;
			if (Object.op_Implicit((Object)(object)widgetHotbar))
			{
				widgetHotbar.RefreshHighlight();
			}
		}
	}

	public static void RefreshButtons()
	{
		foreach (Widget item in EMono.ui.widgets.list)
		{
			WidgetHotbar widgetHotbar = item as WidgetHotbar;
			if (!Object.op_Implicit((Object)(object)widgetHotbar))
			{
				continue;
			}
			foreach (ButtonHotItem button in widgetHotbar.buttons)
			{
				button.RefreshItem();
			}
		}
	}

	public bool RefreshHighlight()
	{
		bool result = false;
		foreach (ButtonHotItem button in buttons)
		{
			if (button.item == null)
			{
				continue;
			}
			if (button.item.UseIconForHighlight)
			{
				if (button.item.ShouldHighlight())
				{
					result = true;
					button.icon.sprite = button.item.GetSprite(highlight: true);
				}
				else
				{
					button.icon.sprite = button.item.GetSprite();
				}
			}
			else if (button.item.ShouldHighlight())
			{
				result = true;
				((Selectable)button).image.sprite = button.item.SpriteHighlight;
				if (!Visible && button.item.KeepVisibleWhenHighlighted)
				{
					ToggleVisible();
				}
			}
			else
			{
				((Selectable)button).image.sprite = EMono.core.refs.spritesHighlight[0];
			}
		}
		return result;
	}

	public void _OnDirtyInventory()
	{
		foreach (ButtonHotItem button in buttons)
		{
			if (button.item != null)
			{
				button.Refresh();
			}
		}
	}

	public void SetVisible()
	{
		UIButton componentOf = InputModuleEX.GetComponentOf<UIButton>();
		int num = 0;
		bool flag = false;
		foreach (ButtonHotItem button in buttons)
		{
			bool flag2 = button.item is HotItemToggleVisible;
			bool flag3 = (Visible | flag2) || (button.item != null && button.item.always);
			((Behaviour)((Selectable)button).image).enabled = flag3;
			((Behaviour)button.mainText).enabled = flag3;
			((Component)(object)button.icon).SetActive(flag3);
			if (!flag2 && (Object)(object)button != (Object)(object)componentOf)
			{
				button.DoNormalTransition();
			}
			if (flag3)
			{
				num++;
			}
			if (flag2)
			{
				flag = true;
			}
		}
		if (num == 0 && !Visible)
		{
			Visible = true;
			SetVisible();
		}
		((MonoBehaviour)this).CancelInvoke("CheckAutoHide");
		if (flag)
		{
			timeSinceBecomeVisible = 0f;
			((MonoBehaviour)this).InvokeRepeating("CheckAutoHide", 0.1f, 0.2f);
		}
		Image val = imageBG;
		bool enabled = (((Behaviour)imageGrid).enabled = extra.visible);
		((Behaviour)val).enabled = enabled;
		((Component)(object)dragPanel).SetActive(extra.visible);
	}

	public void ToggleVisible()
	{
		//IL_0044: Unknown result type (might be due to invalid IL or missing references)
		//IL_0089: Unknown result type (might be due to invalid IL or missing references)
		//IL_0173: Unknown result type (might be due to invalid IL or missing references)
		//IL_0196: Unknown result type (might be due to invalid IL or missing references)
		//IL_0101: Unknown result type (might be due to invalid IL or missing references)
		extra.visible = !extra.visible;
		SetVisible();
		if (!Visible)
		{
			return;
		}
		((Component)imageBG).transform.localScale = new Vector3(0.6f, 0.6f, 1f);
		TweenSettingsExtensions.SetEase<TweenerCore<Vector3, Vector3, VectorOptions>>(ShortcutExtensions.DOScale(((Component)imageBG).transform, 1f, 0.12f), (Ease)1);
		((Component)imageGrid).transform.localScale = new Vector3(0.6f, 0.6f, 1f);
		TweenSettingsExtensions.SetEase<TweenerCore<Vector3, Vector3, VectorOptions>>(ShortcutExtensions.DOScale(((Component)imageGrid).transform, 1f, 0.12f), (Ease)1);
		foreach (ButtonHotItem button in buttons)
		{
			if (!(button.item is HotItemToggleVisible) && (button.item == null || !button.item.always))
			{
				((Component)button).transform.localScale = new Vector3(0.6f, 0.6f, 1f);
				TweenSettingsExtensions.SetEase<TweenerCore<Vector3, Vector3, VectorOptions>>(ShortcutExtensions.DOScale(((Component)button).transform, 1f, 0.12f), (Ease)1);
			}
		}
		imageBG.SetAlpha(0f);
		imageGrid.SetAlpha(0f);
		SkinConfig skin = config.skin;
		TweenSettingsExtensions.SetEase<TweenerCore<Color, Color, ColorOptions>>(DOTweenModuleUI.DOFade(imageBG, skin.bgColor.a, 0.4f), (Ease)15);
		TweenSettingsExtensions.SetEase<TweenerCore<Color, Color, ColorOptions>>(DOTweenModuleUI.DOFade((Graphic)(object)imageGrid, skin.gridColor.a, 0.4f), (Ease)15);
	}

	public void CheckAutoHide()
	{
		if (!Visible)
		{
			return;
		}
		timeSinceBecomeVisible += 0.2f;
		if (timeSinceBecomeVisible < 1f)
		{
			return;
		}
		if (Input.GetMouseButton(0) || (Object)(object)EMono.ui.contextMenu.currentMenu != (Object)null || registering)
		{
			timeSinceBecomeVisible = 0f;
			return;
		}
		if (InputModuleEX.IsPointerOver((Component)(object)((Component)this).transform))
		{
			timeSinceBecomeVisible = 0f;
			return;
		}
		foreach (ButtonHotItem button in buttons)
		{
			if (button.item != null && button.item.KeepVisibleWhenHighlighted && button.item.ShouldHighlight())
			{
				return;
			}
		}
		ToggleVisible();
	}

	public void OnStartDrag(UIButton b)
	{
		EMono.ui.hud.SetDragImage(b.icon);
	}

	public void OnDrag(UIButton b)
	{
		string text = "";
		if (Object.op_Implicit((Object)(object)GetSwapButton(b)))
		{
			text = "hotitemSwap";
		}
		else if (!EMono.ui.isPointerOverUI)
		{
			text = "hotitemTrash";
		}
		EMono.ui.hud.SetDragText(text);
	}

	public ButtonHotItem GetSwapButton(UIButton b)
	{
		foreach (Widget item in EMono.ui.widgets.list)
		{
			WidgetHotbar widgetHotbar = item as WidgetHotbar;
			if ((Object)(object)widgetHotbar == (Object)null)
			{
				continue;
			}
			foreach (ButtonHotItem button in widgetHotbar.buttons)
			{
				if (InputModuleEX.IsPointerOver((Component)(object)button) && (Object)(object)b != (Object)(object)button)
				{
					return button;
				}
			}
		}
		return null;
	}

	public void OnEndDrag(UIButton b, bool cancel = false)
	{
		((Component)(object)EMono.ui.hud.imageDrag).SetActive(enable: false);
		ButtonHotItem swapButton = GetSwapButton(b);
		if (Object.op_Implicit((Object)(object)swapButton))
		{
			SE.SelectHotitem();
			ButtonHotItem buttonHotItem = b as ButtonHotItem;
			HotItem hotItem = (HotItem)swapButton.item;
			HotItem hotItem2 = (HotItem)buttonHotItem.item;
			Hotbar hotbar = swapButton.widget.hotbar;
			Hotbar hotbar2 = buttonHotItem.widget.hotbar;
			hotbar.actor.SetItem(swapButton, hotItem2);
			hotbar2.actor.SetItem(buttonHotItem, hotItem);
			if (hotItem != null)
			{
				hotItem.button = buttonHotItem;
				hotItem.hotbar = hotbar2;
			}
			if (hotItem2 != null)
			{
				hotItem2.button = swapButton;
				hotItem2.hotbar = hotbar;
			}
			UIInventory.RefreshAllList();
		}
		else if (EMono.ui.isPointerOverUI)
		{
			SE.Beep();
		}
		else
		{
			SE.Trash();
			SetItem(b as ButtonHotItem, null);
			UIInventory.RefreshAllList();
		}
	}
}
