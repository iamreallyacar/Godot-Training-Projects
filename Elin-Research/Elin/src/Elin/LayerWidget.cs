using System.Linq;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerWidget : ELayer
{
	public static LayerWidget Instance;

	public UIList list;

	public UIList list2;

	public override void OnInit()
	{
		//IL_01a0: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ab: Expected Obj, but got Unknown
		//IL_01c4: Unknown result type (might be due to invalid IL or missing references)
		//IL_01cf: Expected Obj, but got Unknown
		//IL_01e8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f3: Expected Obj, but got Unknown
		ELayer.ui.HideFloats();
		WidgetManager widgets = ELayer.ui.widgets;
		Instance = this;
		UIList uIList = list;
		UIList uIList2 = list2;
		UIList.Callback<Widget.Config, ItemWidget> callback = new UIList.Callback<Widget.Config, ItemWidget>
		{
			onClick = (Widget.Config a, ItemWidget b) =>
			{
			},
			onInstantiate = (Widget.Config a, ItemWidget b) =>
			{
				//IL_006b: Unknown result type (might be due to invalid IL or missing references)
				//IL_0075: Expected Obj, but got Unknown
				//IL_0087: Unknown result type (might be due to invalid IL or missing references)
				//IL_0091: Expected Obj, but got Unknown
				((Text)b.buttonActivate.mainText).text = Lang.Get("Widget" + a.id);
				((Component)(object)b.buttonActivate.subText).SetActive(a.IsSystem);
				((UnityEvent)((Button)b.buttonActivate).onClick).AddListener((UnityAction)(() =>
				{
					if (a.IsSealed)
					{
						SE.Beep();
					}
					else
					{
						if (a.id == "QuestTracker")
						{
							if ((Object)(object)ELayer.ui.widgets.GetWidget("QuestTracker") != (Object)null)
							{
								ELayer.player.questTracker = false;
							}
							else
							{
								ELayer.player.questTracker = true;
							}
							WidgetHotbar.RefreshButtons();
						}
						widgets.Toggle(a)?.SoundActivate();
						Refresh();
					}
				}));
				((UnityEvent)((Button)b.buttonLock).onClick).AddListener((UnityAction)(() =>
				{
					widgets.ToggleLock(a);
					Refresh();
				}));
				b.config = a;
			},
			onRefresh = Refresh
		};
		UIList.ICallback callbacks = callback;
		uIList2.callbacks = callback;
		uIList.callbacks = callbacks;
		foreach (Widget.Meta widgetMeta in ELayer.setting.ui.widgetMetas)
		{
			Widget.Config config = widgets.configs[widgetMeta.id];
			if (config.IsInRightMode() && !widgetMeta.debugOnly)
			{
				if (config.id.Contains("Hotbar"))
				{
					list2.Add(config);
				}
				else
				{
					list.Add(config);
				}
			}
		}
		list.Refresh();
		list2.Refresh();
		foreach (Widget item in widgets.list)
		{
			item.OnManagerActivate();
		}
		windows[0].AddBottomSpace();
		windows[0].AddBottomButton("resetWidget", () =>
		{
			Dialog.YesNo("dialogResetWidget", () =>
			{
				Close();
				ELayer.ui.widgets.Load(ELayer.player.useSubWidgetTheme);
				ELayer.ui.widgets.Reset(toggleTheme: false);
				ELayer.ui.AddLayer<LayerWidget>();
			});
		});
		windows[0].AddBottomButton("loadTheme", () =>
		{
			widgets.DialogLoad(() =>
			{
				Close();
				ELayer.ui.AddLayer<LayerWidget>();
			});
		});
		windows[0].AddBottomButton("saveTheme", () =>
		{
			widgets.DialogSave(() =>
			{
				Dialog.Ok("dialogSaveTheme");
			});
		});
	}

	public override void OnUpdateInput()
	{
		if (EInput.leftMouse.clicked && !EInput.leftMouse.dragging)
		{
			Widget componentOf = InputModuleEX.GetComponentOf<Widget>();
			if (Object.op_Implicit((Object)(object)componentOf))
			{
				componentOf.ShowContextMenu();
			}
		}
	}

	public void Refresh()
	{
		foreach (UIList.ButtonPair item in list.buttons.Concat(list2.buttons))
		{
			ItemWidget itemWidget = item.component as ItemWidget;
			((Component)(object)itemWidget.imageLock).SetActive(itemWidget.config.locked);
			((Component)(object)itemWidget.imageActive).SetActive(itemWidget.config.state == Widget.State.Active);
			((Text)itemWidget.buttonLock.mainText).text = Lang.Get(itemWidget.config.locked ? "unlockWidget" : "lockWidget");
		}
	}

	public override void OnKill()
	{
		foreach (Widget item in ELayer.ui.widgets.list)
		{
			item.OnManagerDeactivate();
		}
		ELayer.ui.ShowFloats();
	}
}
