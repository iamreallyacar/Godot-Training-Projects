using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class ContentConfigInput : ContentConfigGame
{
	public UIList listMovement;

	public UIList listGeneral;

	public UIList listMenu;

	public UIList listEtc;

	public UIList listAdvanced;

	public UIButton toggleAutorun;

	public UIButton toggleAltKeyAxis;

	public UIButton toggleKeepRunning;

	public UIButton toggleRightClickExitBuildMode;

	public UIButton toggleIgnoreNPCs;

	public UIButton toggleAltExamine;

	public UIButton toggleZoomToMouse;

	public UIButton toggleZoomMin;

	public UIButton toggleZoomMax;

	public UIButton toggleSmoothFollow;

	public UIButton toggleSmoothMove;

	public Slider sliderKeyboardScroll;

	public Slider sliderDragScroll;

	public Slider sliderEdgeScroll;

	public Slider sliderRunDistance;

	public Slider sliderMoveFrame;

	public UIButton toggleEdge;

	public UIButton toggleInvertX;

	public UIButton toggleInvertY;

	public UIButton toggleLinearZoom;

	public UIButton toggleAltChangeHeight;

	public UIDropdown ddMiddleClick;

	public UIDropdown ddMiddleClickLong;

	public UIDropdown ddMouse3Click;

	public UIDropdown ddMouse3Long;

	public UIDropdown ddMouse4Click;

	public UIDropdown ddMouse4Long;

	public UIDropdown b_ddMiddleClick;

	public UIDropdown b_ddMiddleClickLong;

	public UIDropdown b_ddMouse3Click;

	public UIDropdown b_ddMouse3Long;

	public UIDropdown b_ddMouse4Click;

	public UIDropdown b_ddMouse4Long;

	public override void OnInstantiate()
	{
		toggleAutorun.SetToggle(config.input.autorun, (bool on) =>
		{
			config.input.autorun = on;
		});
		toggleAltKeyAxis.SetToggle(config.input.altKeyAxis, (bool on) =>
		{
			config.input.altKeyAxis = on;
		});
		toggleIgnoreNPCs.SetToggle(config.input.ignoreNPCs, (bool on) =>
		{
			config.input.ignoreNPCs = on;
		});
		toggleKeepRunning.SetToggle(config.input.keepRunning, (bool on) =>
		{
			config.input.keepRunning = on;
		});
		toggleRightClickExitBuildMode.SetToggle(config.input.rightClickExitBuildMode, (bool on) =>
		{
			config.input.rightClickExitBuildMode = on;
		});
		toggleAltExamine.SetToggle(config.input.altExamine, (bool on) =>
		{
			config.input.altExamine = on;
		});
		toggleAltChangeHeight.SetToggle(config.input.altChangeHeight, (bool on) =>
		{
			config.input.altChangeHeight = on;
		});
		toggleSmoothFollow.SetToggle(config.camera.smoothFollow, (bool on) =>
		{
			config.camera.smoothFollow = on;
		});
		toggleSmoothMove.SetToggle(config.camera.smoothMove, (bool on) =>
		{
			config.camera.smoothMove = on;
			((Component)(object)sliderMoveFrame).SetActive(!on);
		});
		toggleZoomToMouse.SetToggle(config.camera.zoomToMouse, (bool on) =>
		{
			config.camera.zoomToMouse = on;
		});
		toggleZoomMin.SetToggle(config.camera.extendZoomMin, (bool on) =>
		{
			config.camera.extendZoomMin = on;
		});
		toggleZoomMax.SetToggle(config.camera.extendZoomMax, (bool on) =>
		{
			config.camera.extendZoomMax = on;
		});
		toggleEdge.SetToggle(config.camera.edgeScroll, (bool on) =>
		{
			config.camera.edgeScroll = on;
		});
		toggleInvertX.SetToggle(config.camera.invertX, (bool on) =>
		{
			config.camera.invertX = on;
		});
		toggleInvertY.SetToggle(config.camera.invertY, (bool on) =>
		{
			config.camera.invertY = on;
		});
		toggleLinearZoom.SetToggle(config.camera.linearZoom, (bool on) =>
		{
			config.camera.linearZoom = on;
		});
		SetSlider(sliderMoveFrame, config.camera.moveframe, (float a) =>
		{
			config.camera.moveframe = (int)a;
			return Lang.Get("moveframe") + "(" + (int)a + ")";
		});
		((Component)(object)sliderMoveFrame).SetActive(!config.camera.smoothMove);
		SetSlider(sliderKeyboardScroll, config.camera.senseKeyboard, (float a) =>
		{
			config.camera.senseKeyboard = a;
			return Lang.Get("speed") + "(" + (int)(a * 100f) + ")";
		});
		SetSlider(sliderDragScroll, config.camera.sensDrag, (float a) =>
		{
			config.camera.sensDrag = a;
			return Lang.Get("speed") + "(" + (int)(a * 100f) + ")";
		});
		SetSlider(sliderEdgeScroll, config.camera.sensEdge, (float a) =>
		{
			config.camera.sensEdge = a;
			return Lang.Get("speed") + "(" + (int)(a * 100f) + ")";
		});
		List<CoreConfig.GameFunc> list = Util.EnumToList<CoreConfig.GameFunc>();
		ddMiddleClick.SetList((int)config.input.middleClick, list, (CoreConfig.GameFunc a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFunc b) =>
		{
			config.input.middleClick = b;
		});
		ddMiddleClickLong.SetList((int)config.input.middlePressLong, list, (CoreConfig.GameFunc a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFunc b) =>
		{
			config.input.middlePressLong = b;
		});
		ddMouse3Click.SetList((int)config.input.mouse3Click, list, (CoreConfig.GameFunc a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFunc b) =>
		{
			config.input.mouse3Click = b;
		});
		ddMouse3Long.SetList((int)config.input.mouse3PressLong, list, (CoreConfig.GameFunc a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFunc b) =>
		{
			config.input.mouse3PressLong = b;
		});
		ddMouse4Click.SetList((int)config.input.mouse4Click, list, (CoreConfig.GameFunc a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFunc b) =>
		{
			config.input.mouse4Click = b;
		});
		ddMouse4Long.SetList((int)config.input.mouse4PressLong, list, (CoreConfig.GameFunc a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFunc b) =>
		{
			config.input.mouse4PressLong = b;
		});
		List<CoreConfig.GameFuncBuild> list2 = Util.EnumToList<CoreConfig.GameFuncBuild>();
		b_ddMiddleClick.SetList((int)config.input.b_middleClick, list2, (CoreConfig.GameFuncBuild a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFuncBuild b) =>
		{
			config.input.b_middleClick = b;
		});
		b_ddMiddleClickLong.SetList((int)config.input.b_middlePressLong, list2, (CoreConfig.GameFuncBuild a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFuncBuild b) =>
		{
			config.input.b_middlePressLong = b;
		});
		b_ddMouse3Click.SetList((int)config.input.b_mouse3Click, list2, (CoreConfig.GameFuncBuild a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFuncBuild b) =>
		{
			config.input.b_mouse3Click = b;
		});
		b_ddMouse3Long.SetList((int)config.input.b_mouse3PressLong, list2, (CoreConfig.GameFuncBuild a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFuncBuild b) =>
		{
			config.input.b_mouse3PressLong = b;
		});
		b_ddMouse4Click.SetList((int)config.input.b_mouse4Click, list2, (CoreConfig.GameFuncBuild a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFuncBuild b) =>
		{
			config.input.b_mouse4Click = b;
		});
		b_ddMouse4Long.SetList((int)config.input.b_mouse4PressLong, list2, (CoreConfig.GameFuncBuild a, int b) => a.ToString().lang(), (int a, CoreConfig.GameFuncBuild b) =>
		{
			config.input.b_mouse4PressLong = b;
		});
		listMovement.callbacks = new UIList.Callback<EInput.KeyMap, ItemKeymap>
		{
			onInstantiate = (EInput.KeyMap a, ItemKeymap b) =>
			{
				_onInstantiate(a, b);
			},
			onList = (UIList.SortMode m) =>
			{
				EInput.KeyMapManager keys = config.input.keys;
				UIList uIList = listMovement;
				uIList.Add(keys.axisUp);
				uIList.Add(keys.axisDown);
				uIList.Add(keys.axisLeft);
				uIList.Add(keys.axisRight);
				uIList.Add(keys.axisUpLeft);
				uIList.Add(keys.axisUpRight);
				uIList.Add(keys.axisDownLeft);
				uIList.Add(keys.axisDownRight);
				uIList.Add(keys.wait);
			}
		};
		listGeneral.callbacks = new UIList.Callback<EInput.KeyMap, ItemKeymap>
		{
			onInstantiate = (EInput.KeyMap a, ItemKeymap b) =>
			{
				_onInstantiate(a, b);
			},
			onList = (UIList.SortMode m) =>
			{
				EInput.KeyMapManager keys = config.input.keys;
				UIList uIList = listGeneral;
				uIList.Add(keys.mouseLeft);
				uIList.Add(keys.mouseMiddle);
				uIList.Add(keys.mouseRight);
				uIList.Add(keys.fire);
				uIList.Add(keys.autoCombat);
				uIList.Add(keys.emptyHand);
			}
		};
		listMenu.callbacks = new UIList.Callback<EInput.KeyMap, ItemKeymap>
		{
			onInstantiate = (EInput.KeyMap a, ItemKeymap b) =>
			{
				_onInstantiate(a, b);
			},
			onList = (UIList.SortMode m) =>
			{
				EInput.KeyMapManager keys = config.input.keys;
				UIList uIList = listMenu;
				uIList.Add(keys.chara);
				uIList.Add(keys.inventory);
				uIList.Add(keys.ability);
				uIList.Add(keys.journal);
				uIList.Add(keys.log);
				uIList.Add(keys.report);
				uIList.Add(keys.search);
			}
		};
		listEtc.callbacks = new UIList.Callback<EInput.KeyMap, ItemKeymap>
		{
			onInstantiate = (EInput.KeyMap a, ItemKeymap b) =>
			{
				_onInstantiate(a, b);
			},
			onList = (UIList.SortMode m) =>
			{
				EInput.KeyMapManager keys = config.input.keys;
				UIList uIList = listEtc;
				uIList.Add(keys.switchHotbar);
				uIList.Add(keys.quickSave);
				uIList.Add(keys.quickLoad);
			}
		};
		listAdvanced.callbacks = new UIList.Callback<EInput.KeyMap, ItemKeymap>
		{
			onInstantiate = (EInput.KeyMap a, ItemKeymap b) =>
			{
				_onInstantiate(a, b);
			},
			onList = (UIList.SortMode m) =>
			{
				EInput.KeyMapManager keys = config.input.keys;
				UIList uIList = listAdvanced;
				uIList.Add(keys.examine);
				uIList.Add(keys.getAll);
				uIList.Add(keys.dump);
				uIList.Add(keys.mute);
				uIList.Add(keys.meditate);
				uIList.Add(keys.chat);
				uIList.Add(keys.console);
			}
		};
		_refreshList();
		void _onInstantiate(EInput.KeyMap a, ItemKeymap b)
		{
			((Text)b.text).text = ("key_" + a.action).lang();
			string text = ((object)a.key/*cast due to constrained. prefix*/).ToString() ?? "";
			((Text)b.buttonKey.mainText).text = text;
			((Button)(object)b.buttonKey).SetOnClick(() =>
			{
				Dialog.Keymap(a).SetOnKill(_refreshList);
			});
		}
		void _refreshList()
		{
			listMovement.List();
			listGeneral.List();
			listMenu.List();
			listEtc.List();
			listAdvanced.List();
		}
	}
}
