using System;
using System.Collections.Generic;
using System.Runtime.CompilerServices;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class UIInventory : EMono
{
	public class Transaction
	{
		public Thing thing;

		public int num;

		public int price;

		public Mode mode;

		public Card from;
	}

	public enum Mode
	{
		Default,
		Equip,
		Buy,
		Sell,
		Gear,
		Other,
		Select,
		Food,
		Item,
		Resource,
		Read,
		Hold,
		Tool,
		Put,
		Take,
		Give,
		Trade,
		All,
		Offer,
		Identify,
		Drink,
		Deliver,
		HoldFurniture,
		HoldBlock,
		Recycle
	}

	public enum SubMode
	{
		Default,
		IdentifyScroll,
		DeliverTax
	}

	public enum InteractMode
	{
		Auto,
		Hold,
		Drop
	}

	public class Tab
	{
		public Card dest;

		public InvOwner owner;

		public Mode mode;

		public SubMode subMode;

		public string textTab;

		public bool smallTab;
	}

	[Serializable]
	[CompilerGenerated]
	private sealed class _003C_003Ec
	{
		public static readonly _003C_003Ec _003C_003E9 = new _003C_003Ec();

		public static Func<float, string> _003C_003E9__72_14;

		public static UnityAction<bool> _003C_003E9__72_34;

		public static Func<float, string> _003C_003E9__72_6;

		public static Func<float, string> _003C_003E9__72_8;

		public static UnityAction<bool> _003C_003E9__72_42;

		public static Func<float, string> _003C_003E9__72_43;

		public static UnityAction _003C_003E9__72_2;

		public static Action<Thing> _003C_003E9__72_49;

		internal string _003CRefreshMenu_003Eb__72_14(float a)
		{
			return a.ToString() ?? "";
		}

		internal void _003CRefreshMenu_003Eb__72_34(bool a)
		{
			EMono.player.openContainerCenter = a;
			SE.ClickOk();
		}

		internal string _003CRefreshMenu_003Eb__72_6(float a)
		{
			return a.ToString() ?? "";
		}

		internal string _003CRefreshMenu_003Eb__72_8(float a)
		{
			return a.ToString() ?? "";
		}

		internal void _003CRefreshMenu_003Eb__72_42(bool a)
		{
			EMono.core.config.game.useGrid = a;
			foreach (LayerInventory item in LayerInventory.listInv)
			{
				item.invs[0].RefreshWindow();
				item.invs[0].RefreshGrid();
			}
		}

		internal string _003CRefreshMenu_003Eb__72_43(float a)
		{
			return a.ToString() ?? "";
		}

		internal void _003CRefreshMenu_003Eb__72_2()
		{
			TaskDump.TryPerform();
		}

		internal void _003CRefreshMenu_003Eb__72_49(Thing t)
		{
			if (!EMono.pc.things.IsFull(t))
			{
				EMono.pc.Pick(t, msg: false);
			}
		}
	}

	public UIList list;

	public BodySlot bodySlot;

	public LayerInventory layer;

	public Transform headerRow;

	public Transform transOverflow;

	public string idMold;

	public Func<Thing, bool> funcList;

	public Action<Thing> actionClick;

	public Window window;

	public UIContent content;

	public Tab currentTab;

	public AIAct currentAct;

	public InteractMode interactMode;

	public bool floatMode;

	public bool dirty;

	public bool isList;

	public bool sortDirty = true;

	public Transaction lastTransaction;

	public Image imageHighlight;

	public Image imageHighlightGrid;

	public UIButton moldSmallTab;

	public ButtonGrid moldButtonGrid;

	public ButtonGrid moldButtonGridless;

	public UIButton buttonTakeAll;

	public UIMagicChest uiMagic;

	private int destNum;

	private int lastNum;

	private bool firstMouseRightDown;

	public List<Tab> tabs = new List<Tab>();

	public bool wasDirty;

	public InvOwner owner => (currentTab ?? tabs[0]).owner;

	public Card dest => currentTab.dest;

	public bool UseBG
	{
		get
		{
			if (!window.saveData.useBG)
			{
				return !UseGrid;
			}
			return true;
		}
	}

	public bool UseGrid => EMono.core.config.game.useGrid;

	public bool IsMagicChest => owner.Container.trait is TraitMagicChest;

	public bool IsToolbelt => owner.Container.trait is TraitToolBelt;

	public bool IsShop => owner.Container.trait is TraitChestMerchant;

	public bool IsAdvSort => EMono.core.config.game.sortEach;

	public CoreRef.InventoryStyle InvStyle => EMono.core.refs.invStyle[(UseBG || IsToolbelt) ? owner.Container.trait.IDInvStyle : "transparent"];

	public bool IsMainMode
	{
		get
		{
			switch (currentTab.mode)
			{
			case Mode.Gear:
			case Mode.Food:
			case Mode.Item:
			case Mode.Resource:
			case Mode.Read:
			case Mode.Hold:
			case Mode.Tool:
			case Mode.All:
			case Mode.Drink:
			case Mode.HoldFurniture:
			case Mode.HoldBlock:
				return true;
			default:
				return false;
			}
		}
	}

	public CurrencyType CurrencyType => currentTab.owner.currency;

	public string IDCurrency => CurrencyType switch
	{
		CurrencyType.Medal => "medal", 
		CurrencyType.Ecopo => "ecopo", 
		CurrencyType.Money3 => "money3", 
		_ => "money", 
	};

	public static void RefreshAllList()
	{
		UIInventory[] componentsInChildren = ((Component)EMono.ui.rectLayers).GetComponentsInChildren<UIInventory>();
		for (int i = 0; i < componentsInChildren.Length; i++)
		{
			componentsInChildren[i].list.Redraw();
		}
	}

	public void SetHeader(string s)
	{
		window.SetCaption(s.lang());
	}

	public Tab AddTab(Card c, Mode mode, Thing container = null)
	{
		return AddTab(new InvOwner(c, container), mode);
	}

	public Tab AddTab(InvOwner owner, Mode mode = Mode.All)
	{
		owner.Init();
		Tab tab = new Tab
		{
			mode = mode,
			owner = owner
		};
		tabs.Add(tab);
		return tab;
	}

	public void OnInit()
	{
		interactMode = EMono.player.pref.interactMode;
		foreach (Tab t in tabs)
		{
			string text = t.textTab.IsEmpty("inv" + t.mode);
			if (!floatMode)
			{
				text = text.lang() + " - " + (t.owner.owner.IsPC ? "you".lang().ToTitleCase() : (t.owner.Chara?.Name ?? t.owner.Container.Name));
			}
			Window.Setting.Tab tab = window.AddTab(text, content, () =>
			{
				SwitchTab(t);
			}, EMono.core.refs.icons.invTab.TryGetValue(t.mode), text);
			if (t.smallTab)
			{
				tab.customTab = moldSmallTab;
			}
		}
		if (Object.op_Implicit((Object)(object)layer.mini))
		{
			((Component)(object)layer.mini).SetActive(owner.Container.isChara);
			if (owner.Container.isChara)
			{
				layer.mini.SetChara(owner.Container.Chara);
			}
		}
		if (Object.op_Implicit((Object)(object)uiMagic))
		{
			((Component)(object)uiMagic).SetActive(IsMagicChest);
			if (IsMagicChest)
			{
				uiMagic.Init();
			}
		}
		if (IsMagicChest)
		{
			TooltipManager.Instance.disableTimer = 0.1f;
		}
	}

	public void RefreshWindow()
	{
		//IL_0118: Unknown result type (might be due to invalid IL or missing references)
		//IL_0133: Unknown result type (might be due to invalid IL or missing references)
		//IL_0191: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b5: Unknown result type (might be due to invalid IL or missing references)
		if (window.saveData == null)
		{
			window.saveData = Window.dictData.TryGetValue(window.idWindow) ?? new Window.SaveData
			{
				useBG = EMono.core.config.game.showInvBG
			};
		}
		window.setting.allowMove = !window.saveData.fixedPos;
		((Graphic)window.bgCollider).raycastTarget = !window.saveData.fixedPos || window.saveData.useBG;
		((Component)(object)window.imageBG).SetActive(UseBG);
		CoreRef.InventoryStyle inventoryStyle = EMono.core.refs.invStyle[owner.Container.trait.IDInvStyle];
		if (UseBG)
		{
			((Image)window.imageBG).sprite = inventoryStyle.bg;
			((Graphic)window.imageBG).rectTransform.anchoredPosition = inventoryStyle.posFix;
			((Graphic)window.imageBG).rectTransform.sizeDelta = inventoryStyle.sizeDelta;
			((Image)window.imageBG).alphaHitTestMinimumThreshold = 1f;
		}
		if (IsToolbelt)
		{
			((Component)(object)window.cgFloatMenu).SetActive(enable: false);
			window.cgFloatMenu = null;
			((Graphic)window.bgCollider).rectTransform.anchoredPosition = new Vector2(-2.5f, 0f);
			((Graphic)window.bgCollider).rectTransform.sizeDelta = new Vector2(-20f, -20f);
		}
		if (EMono.core.config.ui.showFloatButtons && Object.op_Implicit((Object)(object)window.cgFloatMenu))
		{
			window.cgFloatMenu.alpha = 1f;
			((Behaviour)window.cgFloatMenu).enabled = false;
			((Component)(object)window.cgFloatMenu).SetActive(enable: true);
		}
	}

	public void Close()
	{
		if (!floatMode)
		{
			layer.Close();
		}
	}

	public void SwitchTab(Tab tab)
	{
		if (currentTab == tab)
		{
			return;
		}
		currentTab = tab;
		RefreshWindow();
		destNum = (lastNum = (DestNumIsMax() ? (-1) : 0));
		if (isList)
		{
			RefreshList();
		}
		else
		{
			RefreshGrid();
		}
		if (IsShop || window.saveData.alwaysSort)
		{
			Sort();
		}
		if (Object.op_Implicit((Object)(object)layer.uiCurrency))
		{
			tab.owner.BuildUICurrency(layer.uiCurrency, tab.owner.owner.trait.CostRerollShop != 0 || EMono.debug.enable);
		}
		if (Object.op_Implicit((Object)(object)headerRow))
		{
			UIHeader[] componentsInChildren = ((Component)headerRow).GetComponentsInChildren<UIHeader>(true);
			componentsInChildren[0].SetText("headerItem");
			switch (tab.mode)
			{
			case Mode.Buy:
			case Mode.Sell:
			case Mode.Identify:
				componentsInChildren[1].SetText("headerPrice".lang(IDCurrency.lang()));
				break;
			default:
				componentsInChildren[1].SetText("headerWeight");
				break;
			case Mode.Recycle:
				componentsInChildren[1].SetText("headerRecycle");
				break;
			}
		}
	}

	public void DoAct(Act act)
	{
		if (!EMono.pc.HasNoGoal || (act.LocalAct && EMono._zone.IsRegion))
		{
			SE.Beep();
			return;
		}
		EMono.player.hotItemToRestore = EMono.player.currentHotItem;
		if (act.IsAct)
		{
			act.Perform(EMono.pc);
			return;
		}
		currentAct = act as AIAct;
		EMono.pc.SetAI(currentAct);
		ActionMode.Adv.SetTurbo();
		if (!floatMode)
		{
			Close();
		}
	}

	private void Update()
	{
		if (owner.Container.isDestroyed)
		{
			Close();
			return;
		}
		((Component)(object)imageHighlightGrid).SetActive(LayerInventory.highlightInv == owner);
		CheckDirty();
		if (EInput.action == EAction.GetAll && Object.op_Implicit((Object)(object)buttonTakeAll) && !IsMagicChest)
		{
			((UnityEvent)((Button)buttonTakeAll).onClick).Invoke();
		}
		if ((IsMagicChest || window.saveData.alwaysSort) && wasDirty && (Input.GetMouseButtonUp(1) || Input.GetKeyUp((KeyCode)304) || Input.GetKeyUp((KeyCode)303)))
		{
			list.Redraw();
			if (!Input.GetMouseButton(1) && !Input.GetKey((KeyCode)304) && !Input.GetKey((KeyCode)303))
			{
				wasDirty = false;
				UIButton.TryShowTip();
			}
		}
		if (Input.GetMouseButtonDown(1))
		{
			firstMouseRightDown = true;
		}
	}

	public void CheckDirty()
	{
		if (dirty)
		{
			wasDirty = true;
			if (UseGrid)
			{
				list.Redraw();
			}
			else
			{
				list.List();
			}
			UIButton.TryShowTip();
		}
	}

	public void RefreshDestNum()
	{
		if (destNum <= 0)
		{
			destNum = ((!DestNumIsMax()) ? (EInput.isShiftDown ? (-1) : 0) : ((!EInput.isShiftDown) ? (-1) : 0));
			if (destNum != lastNum)
			{
				lastNum = destNum;
				list.Redraw();
			}
		}
	}

	public bool DestNumIsMax()
	{
		Mode mode = currentTab.mode;
		if ((uint)(mode - 2) <= 1u)
		{
			return false;
		}
		return true;
	}

	public void RefreshMenu()
	{
		//IL_005e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0068: Expected Obj, but got Unknown
		//IL_00a8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b2: Expected Obj, but got Unknown
		//IL_011a: Unknown result type (might be due to invalid IL or missing references)
		//IL_011f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0125: Expected Obj, but got Unknown
		UIButton b = window.buttonSort;
		Window.SaveData data = window.saveData;
		if (Object.op_Implicit((Object)(object)b))
		{
			((UnityEventBase)((Button)b).onClick).RemoveAllListeners();
			((UnityEvent)((Button)b).onClick).AddListener((UnityAction)(() =>
			{
				UIContextMenu uIContextMenu = EMono.ui.CreateContextMenuInteraction();
				((LayoutGroup)uIContextMenu.layoutGroup).childAlignment = (TextAnchor)0;
				uIContextMenu.alwaysPopLeft = true;
				UIContextMenu uIContextMenu2 = uIContextMenu.AddChild("sort", (TextAnchor)2);
				UIList.SortMode[] sorts = list.sorts;
				foreach (UIList.SortMode sortMode in sorts)
				{
					UIList.SortMode _sort = sortMode;
					uIContextMenu2.AddButton((((IsShop ? EMono.player.pref.sortInvShop : (IsAdvSort ? data.sortMode : EMono.player.pref.sortInv)) == _sort) ? "context_checker".lang() : "") + _sort.ToString().lang(), () =>
					{
						if (IsShop)
						{
							EMono.player.pref.sortInvShop = _sort;
						}
						else
						{
							EMono.player.pref.sortInv = _sort;
						}
						data.sortMode = _sort;
						Sort();
						SE.Click();
					});
				}
				UIContextMenu uIContextMenu3 = uIContextMenu2;
				bool isOn = (IsShop ? EMono.player.pref.sort_ascending_shop : (IsAdvSort ? data.sort_ascending : EMono.player.pref.sort_ascending));
				uIContextMenu3.AddToggle("sort_ascending", isOn, (bool a) =>
				{
					if (IsShop)
					{
						EMono.player.pref.sort_ascending_shop = a;
					}
					else
					{
						EMono.player.pref.sort_ascending = a;
					}
					data.sort_ascending = a;
					Sort();
					SE.Click();
				});
				if (!IsMagicChest)
				{
					uIContextMenu2.AddToggle("sort_always", data.alwaysSort, (bool a) =>
					{
						data.alwaysSort = a;
						if (data.alwaysSort)
						{
							Sort();
						}
						SE.Click();
					});
				}
				if (IsMagicChest)
				{
					UIContextMenu uIContextMenu4 = uIContextMenu.AddChild("catFilterType", (TextAnchor)2);
					foreach (Window.SaveData.CategoryType item in Util.EnumToList<Window.SaveData.CategoryType>())
					{
						Window.SaveData.CategoryType _c = item;
						uIContextMenu4.AddButton(((data.category == item) ? "context_checker".lang() : "") + ("catFilterType_" + _c).lang(), () =>
						{
							data.category = _c;
							uiMagic.idCat = "";
							list.Redraw();
							SE.Click();
						});
					}
				}
				Card con2 = owner.Container;
				bool flag2 = (!con2.isNPCProperty && !con2.isChara && (con2.trait is TraitShippingChest || (con2.GetRoot() is Zone && EMono._zone.IsPCFaction) || con2.GetRootCard() == EMono.pc)) || EMono._zone is Zone_Tent;
				if (con2.IsPC)
				{
					flag2 = false;
				}
				if (con2.trait is TraitChestMerchant)
				{
					flag2 = false;
				}
				UIContextMenu dis;
				Transform dist;
				Transform distAdv;
				if (flag2)
				{
					dis = uIContextMenu.AddChild("distribution", (TextAnchor)2);
					dis.AddSlider("priority_hint", (float a) => a.ToString() ?? "", data.priority, (float a) =>
					{
						data.priority = (int)a;
					}, -5f, 20f, isInt: true, hideOther: false);
					dist = ShowDistribution(dis, data);
					distAdv = ShowAdvDistribution(dis, data);
					RefreshDist();
					if (con2.trait.IsFridge || EMono.core.config.game.advancedMenu)
					{
						dis.AddToggle("onlyRottable", data.onlyRottable, (bool a) =>
						{
							data.onlyRottable = a;
							SE.ClickOk();
						});
					}
					dis.AddToggle("noRotten", data.noRotten, (bool a) =>
					{
						data.noRotten = a;
						SE.ClickOk();
					});
					dis.AddToggle("advDistribution", data.advDistribution, (bool a) =>
					{
						data.advDistribution = a;
						RefreshDist();
						SE.ClickOk();
					});
					if (EMono.core.config.game.advancedMenu)
					{
						dis.AddButton(data.filter.IsEmpty() ? "distFilter" : "distFilter2".lang(data.filter), () =>
						{
							Dialog.InputName("distFilter3", data.filter.IsEmpty(""), (bool cancel, string s) =>
							{
								if (!cancel)
								{
									data._filterStrs = null;
									data.filter = s;
								}
							}, Dialog.InputType.DistributionFilter);
						});
					}
				}
				Window.SaveData data2;
				UIContextMenu dis2;
				Transform dist2;
				Transform distAdv2;
				if (con2.IsPC && EMono.core.config.game.advancedMenu)
				{
					data2 = EMono.player.dataPick;
					dis2 = uIContextMenu.AddChild("autopick", (TextAnchor)2);
					dist2 = ShowDistribution(dis2, data2);
					distAdv2 = ShowAdvDistribution(dis2, data2);
					RefreshDist2();
					dis2.AddToggle("noRotten", data2.noRotten, (bool a) =>
					{
						data2.noRotten = a;
						SE.ClickOk();
					});
					dis2.AddToggle("advDistribution", data2.advDistribution, (bool a) =>
					{
						data2.advDistribution = a;
						RefreshDist2();
						SE.ClickOk();
					});
					if (EMono.core.config.game.advancedMenu)
					{
						dis2.AddButton(data2.filter.IsEmpty() ? "distFilter" : "distFilter2".lang(data2.filter), () =>
						{
							Dialog.InputName("distFilter3", data2.filter.IsEmpty(""), (bool cancel, string s) =>
							{
								if (!cancel)
								{
									data2._filterStrs = null;
									data2.filter = s;
								}
							}, Dialog.InputType.DistributionFilter);
						});
					}
				}
				if (con2.trait is TraitShippingChest || (con2.IsInstalled && (EMono._zone.IsPCFaction || EMono._zone is Zone_Tent)))
				{
					UIContextMenu uIContextMenu5 = uIContextMenu.AddChild("autodump", (TextAnchor)2);
					foreach (AutodumpFlag item2 in new List<AutodumpFlag>
					{
						AutodumpFlag.existing,
						AutodumpFlag.sameCategory,
						AutodumpFlag.distribution,
						AutodumpFlag.none
					})
					{
						string text = ((data.autodump == item2) ? "context_checker".lang() : "");
						AutodumpFlag _e = item2;
						UIButton uIButton = uIContextMenu5.AddButton(text + ("dump_" + item2).lang(), () =>
						{
							SE.Click();
							data.autodump = _e;
						});
						if (item2 != AutodumpFlag.none)
						{
							uIButton.SetTooltipLang("dump_" + item2.ToString() + "_tip");
						}
					}
				}
				if (con2.IsPC || (con2.isThing && !(con2.trait is TraitChestMerchant) && !con2.isNPCProperty))
				{
					UIContextMenu uIContextMenu6 = uIContextMenu.AddChild("config", (TextAnchor)2);
					uIContextMenu6.AddToggle("toggleExcludeCraft", data.excludeCraft, (bool a) =>
					{
						data.excludeCraft = a;
						SE.ClickOk();
					});
					if (con2.GetRootCard() == EMono.pc)
					{
						uIContextMenu6.AddToggle("toggleDump", data.excludeDump, (bool a) =>
						{
							data.excludeDump = a;
							SE.ClickOk();
						});
					}
					if (EMono.core.config.game.advancedMenu)
					{
						if (!con2.IsPC)
						{
							uIContextMenu6.AddToggle("noRightClickClose", data.noRightClickClose, (bool a) =>
							{
								data.noRightClickClose = a;
								SE.ClickOk();
							});
						}
						uIContextMenu6.AddToggle("fixedPos", data.fixedPos, (bool a) =>
						{
							data.fixedPos = a;
							RefreshWindow();
							SE.ClickOk();
						});
						uIContextMenu6.AddToggle("toggleItemCompress", data.compress, (bool a) =>
						{
							data.compress = a;
							SE.ClickOk();
						});
						if (!con2.IsPC)
						{
							uIContextMenu6.AddToggle("toggleShiftToShowMenu", data.shiftToShowMenu, (bool a) =>
							{
								data.shiftToShowMenu = a;
								SE.ClickOk();
							});
						}
					}
					if (con2.IsPC)
					{
						uIContextMenu6.AddToggle("placeContainerCenter", EMono.player.openContainerCenter, (bool a) =>
						{
							EMono.player.openContainerCenter = a;
							SE.ClickOk();
						});
					}
					if (!con2.isChara && (IsMagicChest || !con2.trait.IsSpecialContainer))
					{
						uIContextMenu6.AddButton("changeName", () =>
						{
							Dialog.InputName("dialogChangeName", con2.c_altName.IsEmpty(""), (bool cancel, string c_altName) =>
							{
								if (!cancel)
								{
									con2.c_altName = c_altName;
								}
							}, Dialog.InputType.Item);
						});
					}
					if (EMono.core.config.game.advancedMenu)
					{
						uIContextMenu6.AddButton("copyContainer", () =>
						{
							SE.ClickOk();
							EMono.player.windowDataCopy = IO.DeepCopy(data);
							EMono.player.windowDataName = con2.Name;
						});
						if (EMono.player.windowDataCopy != null && !con2.IsPC)
						{
							uIContextMenu6.AddButton("pasteContainer".lang(EMono.player.windowDataName), () =>
							{
								SE.ClickOk();
								window.saveData.CopyFrom(EMono.player.windowDataCopy);
								RefreshWindow();
								RefreshGrid();
							});
						}
					}
				}
				UIContextMenu uIContextMenu7 = uIContextMenu.AddChild("appearanceWindow", (TextAnchor)2);
				uIContextMenu7.AddToggle("toggleBG", data.useBG, (bool a) =>
				{
					//IL_001d: Unknown result type (might be due to invalid IL or missing references)
					//IL_0022: Unknown result type (might be due to invalid IL or missing references)
					data.useBG = a;
					data.color = Color32.op_Implicit(InvStyle.gridColor);
					RefreshWindow();
					RefreshGrid();
					SE.ClickOk();
				});
				uIContextMenu7.AddSlider("size", (float a) => a.ToString() ?? "", data.size, (float num) =>
				{
					data.size = (int)num;
					RefreshGrid();
				}, -25f, 25f, isInt: true, hideOther: false);
				if (EMono.core.config.game.advancedMenu && !IsMagicChest)
				{
					uIContextMenu7.AddSlider("columns", (float a) => a.ToString() ?? "", data.columns, (float num) =>
					{
						data.columns = (int)num;
						RefreshGrid();
					}, 0f, EMono.core.config.ui.maxInvColumn, isInt: true, hideOther: false);
				}
				uIContextMenu7.AddButton("colorGrid", () =>
				{
					//IL_0010: Unknown result type (might be due to invalid IL or missing references)
					//IL_0015: Unknown result type (might be due to invalid IL or missing references)
					//IL_0025: Unknown result type (might be due to invalid IL or missing references)
					EMono.ui.AddLayer<LayerColorPicker>().SetColor(Color32.op_Implicit(data.color), InvStyle.gridColor, (PickerState state, Color val3) =>
					{
						//IL_0006: Unknown result type (might be due to invalid IL or missing references)
						//IL_0007: Unknown result type (might be due to invalid IL or missing references)
						//IL_0021: Unknown result type (might be due to invalid IL or missing references)
						//IL_002d: Unknown result type (might be due to invalid IL or missing references)
						//IL_0054: Unknown result type (might be due to invalid IL or missing references)
						data.color = Color32.op_Implicit(val3);
						((Graphic)list.bgGrid).color = val3;
						if (data.color.a == 0)
						{
							((Graphic)list.bgGrid).color = InvStyle.gridColor;
						}
					});
				});
				if (!con2.isChara)
				{
					uIContextMenu7.AddButton("changeIcon", () =>
					{
						EMono.ui.contextMenu.currentMenu.Hide();
						UIContextMenu uIContextMenu10 = EMono.ui.CreateContextMenuInteraction();
						GridLayoutGroup parent = uIContextMenu10.AddGridLayout();
						int num = 0;
						foreach (Sprite item3 in EMono.core.refs.spritesContainerIcon)
						{
							_ = item3;
							UIButton uIButton2 = Util.Instantiate<UIButton>("UI/Element/Button/ButtonContainerIcon", (Component)(object)parent);
							int _i = num;
							uIButton2.icon.sprite = EMono.core.refs.spritesContainerIcon[_i];
							((Button)(object)uIButton2).SetOnClick(() =>
							{
								SE.Click();
								owner.Container.c_indexContainerIcon = _i;
								LayerInventory.SetDirty(owner.Container.Thing);
								EMono.ui.contextMenu.currentMenu.Hide();
							});
							num++;
						}
						uIContextMenu10.Show();
					});
				}
				if (EMono.core.config.game.advancedMenu)
				{
					UIContextMenu uIContextMenu8 = uIContextMenu.AddChild("anchor");
					foreach (RectPosition p in Util.EnumToList<RectPosition>())
					{
						uIContextMenu8.AddButton(((data.customAnchor == p) ? "★ " : "") + p.ToString().lang(), () =>
						{
							data.customAnchor = p;
							window.UpdateSaveData();
							SE.ClickGeneral();
						});
					}
				}
				if (EMono.debug.enable)
				{
					UIContextMenu uIContextMenu9 = uIContextMenu.AddChild("debug", (TextAnchor)2);
					uIContextMenu9.AddToggle("toggleGrid", EMono.core.config.game.useGrid, (bool a) =>
					{
						EMono.core.config.game.useGrid = a;
						foreach (LayerInventory item4 in LayerInventory.listInv)
						{
							item4.invs[0].RefreshWindow();
							item4.invs[0].RefreshGrid();
						}
					});
					uIContextMenu9.AddSlider("iconSize", (float a) => a.ToString() ?? "", EMono.game.config.gridIconSize, (float num) =>
					{
						EMono.game.config.gridIconSize = (int)num;
						RefreshGrid();
					}, 100f, 150f, isInt: true, hideOther: false);
				}
				uIContextMenu.Show();
				uIContextMenu.hideOnMouseLeave = false;
				void RefreshDist()
				{
					((Component)(object)dist).SetActive(!data.advDistribution);
					((Component)(object)distAdv).SetActive(data.advDistribution);
					((Component)(object)dis.layoutGroup).RebuildLayout();
				}
				void RefreshDist2()
				{
					((Component)(object)dist2).SetActive(!data2.advDistribution);
					((Component)(object)distAdv2).SetActive(data2.advDistribution);
					((Component)(object)dis2.layoutGroup).RebuildLayout();
				}
			}));
		}
		b = window.buttonQuickSort;
		if (Object.op_Implicit((Object)(object)b))
		{
			((UnityEventBase)((Button)b).onClick).RemoveAllListeners();
			((UnityEvent)((Button)b).onClick).AddListener((UnityAction)(() =>
			{
				Sort();
				SE.Click();
			}));
		}
		b = window.buttonExtra;
		if (Object.op_Implicit((Object)(object)b))
		{
			((Component)(object)b).SetActive(owner.Container.IsPC);
			((UnityEventBase)((Button)b).onClick).RemoveAllListeners();
			ButtonClickedEvent onClick = ((Button)b).onClick;
			UnityAction val = _003C_003Ec._003C_003E9__72_2;
			if (val == null)
			{
				UnityAction val2 = () =>
				{
					TaskDump.TryPerform();
				};
				_003C_003Ec._003C_003E9__72_2 = val2;
				val = val2;
			}
			((UnityEvent)onClick).AddListener(val);
		}
		b = window.buttonShared;
		if (Object.op_Implicit((Object)(object)b))
		{
			Card con = owner.Container;
			bool flag = !con.isChara && ((con.IsInstalled && EMono._zone.IsPCFaction) || owner.owner.IsPC);
			((Component)(object)b).SetActive(flag);
			if (flag)
			{
				RefreshShareButton();
				((Button)(object)b).SetOnClick(() =>
				{
					bool flag2 = data.sharedType == ContainerSharedType.Shared;
					SE.ClickOk();
					Msg.Say("changePermission", con, (flag2 ? "stPersonal" : "stShared").lang());
					data.sharedType = ((!flag2) ? ContainerSharedType.Shared : ContainerSharedType.Personal);
					RefreshShareButton();
				});
			}
		}
		Mode mode = currentTab.mode;
		WindowMenu menuBottom = window.menuBottom;
		menuBottom.Clear();
		switch (mode)
		{
		case Mode.Take:
			if (owner.Container.isNPCProperty || owner.Container.isChara || IsMagicChest)
			{
				break;
			}
			buttonTakeAll = menuBottom.AddButton("takeAll".lang(((object)EInput.keys.getAll.key/*cast due to constrained. prefix*/).ToString().ToLower()), (UIButton uIButton) =>
			{
				owner.Container.things.ForeachReverse((Thing t) =>
				{
					if (!EMono.pc.things.IsFull(t))
					{
						EMono.pc.Pick(t, msg: false);
					}
				});
				if (owner.Container.things.Count > 0)
				{
					SE.Beep();
				}
				else
				{
					SE.Play("pick_thing");
					Close();
				}
			});
			break;
		case Mode.Buy:
		{
			Card _owner = owner.owner;
			int cost = _owner.trait.CostRerollShop;
			if (cost <= 0)
			{
				break;
			}
			((Component)(object)menuBottom.AddButton("rerollShop".lang(cost.ToString() ?? "", (_owner.trait.CurrencyRerollShop == CurrencyType.BlueCapsule) ? EMono.sources.things.map["drug_blue"].GetName() : "influence".lang()), (UIButton uIButton) =>
			{
				if (_owner.trait.CurrencyRerollShop == CurrencyType.BlueCapsule)
				{
					if (!EMono.debug.enable && EMono.pc.GetCurrency("drug_blue") < cost)
					{
						SE.Beep();
						Msg.Say("notEnoughSomething", EMono.sources.things.map["drug_blue"].GetName());
						return;
					}
					EMono.pc.ModCurrency(-1, "drug_blue");
				}
				else
				{
					if (EMono._zone.influence < cost)
					{
						SE.Beep();
						Msg.Say("notEnoughInfluence");
						return;
					}
					EMono._zone.influence -= cost;
				}
				SE.Dice();
				_owner.c_dateStockExpire = 0;
				_owner.trait.OnBarter(reroll: true);
				RefreshGrid();
				Sort();
				SE.Play("shop_open");
				TooltipManager.Instance.HideTooltips(immediate: true);
			}, null, "DefaultContentFit")).RebuildLayout();
			break;
		}
		}
		void RefreshShareButton()
		{
			bool flag2 = data.sharedType == ContainerSharedType.Shared;
			((Selectable)b).image.sprite = (flag2 ? EMono.core.refs.icons.shared : EMono.core.refs.icons.personal);
			b.tooltip.lang = (flag2 ? "hintShared" : "hintPrivate");
			b.ShowTooltipForced();
		}
	}

	public Transform ShowDistribution(UIContextMenu dis, Window.SaveData data)
	{
		List<UIContextMenuItem> items = new List<UIContextMenuItem>();
		UIContextMenuItem itemAll = null;
		List<ContainerFlag> list = Util.EnumToList<ContainerFlag>();
		list.Remove(ContainerFlag.none);
		GridLayoutGroup val = dis.AddGridLayout("Context_LayoutDistribution");
		itemAll = dis.AddToggle("all", isOn: false, (bool a) =>
		{
			foreach (UIContextMenuItem item in items)
			{
				item.toggle.isOn = a;
			}
			Refresh();
			SE.ClickOk();
		});
		foreach (ContainerFlag f in list)
		{
			SourceCategory.Row row = EMono.sources.categories.map[f.ToString()];
			items.Add(dis.AddToggle(row.GetName(), !data.flag.HasFlag(f), (bool a) =>
			{
				SetOn(f, !a);
				Refresh();
				SE.ClickOk();
			}));
		}
		((Component)itemAll).transform.SetParent(((Component)val).transform);
		((Component)itemAll).GetComponentInChildren<UIText>().SetText("all".lang(), FontColor.Topic);
		foreach (UIContextMenuItem item2 in items)
		{
			((Component)item2).transform.SetParent(((Component)val).transform);
		}
		Refresh();
		return ((Component)val).transform;
		void Refresh()
		{
			bool isOnWithoutNotify = true;
			foreach (UIContextMenuItem item3 in items)
			{
				if (!item3.toggle.isOn)
				{
					isOnWithoutNotify = false;
				}
			}
			itemAll.toggle.SetIsOnWithoutNotify(isOnWithoutNotify);
		}
		void SetOn(ContainerFlag containerFlag, bool on)
		{
			if (!on && data.flag.HasFlag(containerFlag))
			{
				data.flag &= ~containerFlag;
			}
			else if (on && !data.flag.HasFlag(containerFlag))
			{
				data.flag |= containerFlag;
			}
		}
	}

	public Transform ShowAdvDistribution(UIContextMenu dis, Window.SaveData data)
	{
		UIDistribution uIDistribution = Util.Instantiate<UIDistribution>("UI/Layer/UIDistribution", (Component)null);
		uIDistribution.SetContainer(owner.Container, data);
		return ((Component)dis.AddGameObject<UIDistribution>(uIDistribution)).transform;
	}

	public void Sort(bool redraw = true)
	{
		//IL_0266: Unknown result type (might be due to invalid IL or missing references)
		//IL_026b: Unknown result type (might be due to invalid IL or missing references)
		//IL_02c6: Unknown result type (might be due to invalid IL or missing references)
		//IL_02e3: Unknown result type (might be due to invalid IL or missing references)
		//IL_02f9: Unknown result type (might be due to invalid IL or missing references)
		UIList.SortMode sortMode;
		if (IsShop)
		{
			sortMode = EMono.player.pref.sortInvShop;
		}
		else
		{
			sortMode = (IsAdvSort ? window.saveData.sortMode : EMono.player.pref.sortInv);
		}
		LayerDragGrid instance = LayerDragGrid.Instance;
		bool flag = true;
		while (flag)
		{
			flag = false;
			Dictionary<string, List<Thing>> dict = new Dictionary<string, List<Thing>>();
			foreach (Thing t in owner.Container.things.Copy())
			{
				if (t.invY == 1 || (Object.op_Implicit((Object)(object)instance) && Object.op_Implicit((Object)(object)instance.buttons.Find((ButtonGrid b) => b.card == t))))
				{
					continue;
				}
				List<Thing> orCreate = dict.GetOrCreate(t.id + t.GetStr(53));
				bool flag2 = false;
				for (int num = 0; num < orCreate.Count; num++)
				{
					if (orCreate[num].TryStackTo(t))
					{
						orCreate[num] = t;
						flag2 = true;
						break;
					}
					if (t.TryStackTo(orCreate[num]))
					{
						flag2 = true;
						break;
					}
				}
				if (flag2)
				{
					flag = true;
				}
				else
				{
					orCreate.Add(t);
				}
			}
		}
		int num2 = 0;
		foreach (Thing thing in owner.Container.things)
		{
			if (thing.invY != 1)
			{
				thing.invY = 0;
				thing.invX = -1;
			}
			num2++;
		}
		ThingContainer things = owner.Container.things;
		UIList.SortMode m = sortMode;
		bool flag3;
		if (IsShop)
		{
			flag3 = EMono.player.pref.sort_ascending_shop;
		}
		else
		{
			flag3 = (IsAdvSort ? window.saveData.sort_ascending : EMono.player.pref.sort_ascending);
		}
		things.Sort(m, flag3, owner.currency);
		if (!UseGrid)
		{
			int num3 = 0;
			int num4 = 0;
			Vector2 sizeDelta = ((Component)(object)list).Rect().sizeDelta;
			sizeDelta.x -= 60f;
			sizeDelta.y -= 60f;
			foreach (Thing thing2 in owner.Container.things)
			{
				if (thing2.invY != 0)
				{
					continue;
				}
				thing2.posInvX = num3 + 30;
				thing2.posInvY = (int)sizeDelta.y - num4 + 30;
				num3 += 40;
				if ((float)num3 > sizeDelta.x)
				{
					num3 = 0;
					num4 += 40;
					if ((float)num4 > sizeDelta.y)
					{
						num4 = 20;
					}
				}
			}
		}
		sortDirty = false;
		if (redraw)
		{
			list.Redraw();
		}
	}

	public void RefreshList()
	{
		Mode mode = currentTab.mode;
		_ = currentTab.subMode;
		RefreshMenu();
		list.Clear();
		UIList.Callback<Thing, ButtonGrid> callbacks = new UIList.Callback<Thing, ButtonGrid>
		{
			onClick = (Thing a, ButtonGrid b) =>
			{
				if (destNum != 0)
				{
					if (destNum != -1)
					{
						_ = destNum;
					}
					else
					{
						_ = a.Num;
					}
				}
				if (actionClick != null)
				{
					actionClick(a);
					Close();
				}
				else
				{
					EMono.pc.HoldCard(a);
					SE.SelectHotitem();
				}
			},
			onInstantiate = (Thing a, ButtonGrid b) =>
			{
				_ = a.Name;
				bool flag = mode == Mode.Buy || mode == Mode.Sell || mode == Mode.Identify;
				int num = ((destNum != -1) ? 1 : a.Num);
				int cost = (flag ? (a.GetPrice(CurrencyType, mode == Mode.Sell) * num) : 0);
				bool canPay = cost < EMono.pc.GetCurrency(IDCurrency);
				if (mode == Mode.Identify)
				{
					cost = 100;
				}
				b.SetCard(a, ButtonGrid.Mode.Default, (UINote n) =>
				{
					Mode mode2 = mode;
					if ((uint)(mode2 - 2) <= 1u)
					{
						n.Space(8);
						UIItem uIItem = n.AddExtra<UIItem>("costPrice");
						uIItem.text1.SetText(Lang._currency(cost), canPay ? FontColor.Good : FontColor.Bad);
						uIItem.image1.sprite = SpriteSheet.Get("icon_" + IDCurrency);
					}
				});
				if (flag && Object.op_Implicit((Object)(object)b.subText))
				{
					b.subText.SetText((cost.ToString() ?? "").TagColorGoodBad(() => mode == Mode.Sell || cost <= EMono.pc.GetCurrency(IDCurrency)));
				}
			},
			onList = (UIList.SortMode m) =>
			{
				dirty = false;
				List<Thing> list = new List<Thing>();
				foreach (Thing thing in owner.Things)
				{
					if (thing != null && (funcList == null || funcList(thing)) && !thing.HasTag(CTAG.noDrop) && (thing.c_equippedSlot == 0 || mode == Mode.Equip || mode == Mode.Identify) && (!(thing.category.id == "currency") || (mode != Mode.Buy && mode != Mode.Sell)))
					{
						list.Add(thing);
					}
				}
				int num = 0;
				_ = this.list;
				foreach (Thing item in list)
				{
					num += item.ChildrenAndSelfWeight;
					this.list.Add(item);
				}
				string text = "";
				text = "statsInv".lang(owner.Container.things.Count.ToString() ?? "", this.list.ItemCount.ToString() ?? "", Lang._weight(num));
				layer.windows[0].textStats.SetText(text);
			},
			onSort = null
		};
		list.callbacks = callbacks;
		list.List();
	}

	public void RefreshHighlight()
	{
		if (!Object.op_Implicit((Object)(object)imageHighlight))
		{
			return;
		}
		((Component)(object)imageHighlight).SetActive(enable: false);
		if (EMono.game.altInv)
		{
			Thing thing = EMono.player.currentHotItem.Thing;
			if (currentTab.mode == Mode.All && thing != null && !thing.isDestroyed)
			{
				_ = thing.parent;
				_ = owner.Container;
			}
		}
	}

	public void RefreshGrid()
	{
		//IL_011f: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d8: Unknown result type (might be due to invalid IL or missing references)
		//IL_02dc: Unknown result type (might be due to invalid IL or missing references)
		//IL_02f1: Unknown result type (might be due to invalid IL or missing references)
		//IL_020c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0211: Unknown result type (might be due to invalid IL or missing references)
		//IL_0313: Unknown result type (might be due to invalid IL or missing references)
		//IL_0318: Unknown result type (might be due to invalid IL or missing references)
		//IL_0236: Unknown result type (might be due to invalid IL or missing references)
		//IL_0250: Unknown result type (might be due to invalid IL or missing references)
		_ = currentTab.mode;
		_ = currentTab.subMode;
		CoreRef.InventoryStyle style = InvStyle;
		RefreshMenu();
		GridLayoutGroup g = ((Component)list).GetComponent<GridLayoutGroup>();
		ContentSizeFitter component = ((Component)list).GetComponent<ContentSizeFitter>();
		if (UseGrid)
		{
			g.constraintCount = ((window.saveData.columns == 0) ? owner.Container.things.width : window.saveData.columns);
			Vector2 cellSize = style.gridSize * (float)(100 + window.saveData.size) / 100f;
			g.cellSize = cellSize;
			GridLayoutGroup val = g;
			bool enabled = (((Behaviour)component).enabled = true);
			((Behaviour)val).enabled = enabled;
		}
		else
		{
			GridLayoutGroup val2 = g;
			bool enabled = (((Behaviour)component).enabled = false);
			((Behaviour)val2).enabled = enabled;
			((Component)(object)list).Rect().sizeDelta = style.sizeContainer;
		}
		list.Clear();
		int maxCapacity = (IsMagicChest ? owner.Container.things.MaxCapacity : 0);
		UIList.Callback<Thing, ButtonGrid> callback = new UIList.Callback<Thing, ButtonGrid>
		{
			onRedraw = (Thing a, ButtonGrid b, int i) =>
			{
				//IL_00e5: Unknown result type (might be due to invalid IL or missing references)
				//IL_0100: Unknown result type (might be due to invalid IL or missing references)
				//IL_00b2: Unknown result type (might be due to invalid IL or missing references)
				//IL_0137: Unknown result type (might be due to invalid IL or missing references)
				//IL_013c: Unknown result type (might be due to invalid IL or missing references)
				b.index = i;
				bool flag3 = i >= owner.Things.Count;
				if (IsMagicChest)
				{
					flag3 = uiMagic.page * uiMagic.GridSize + i >= maxCapacity;
				}
				if (UseGrid)
				{
					b.SetCardGrid(a, flag3 ? null : owner);
				}
				else
				{
					b.SetCardGrid(a, owner);
					if (a != null)
					{
						((Component)(object)b).Rect().anchoredPosition = new Vector2((float)a.posInvX, (float)a.posInvY);
					}
					float num = 0.01f * (float)EMono.game.config.gridIconSize;
					((Transform)((Component)(object)b.icon).Rect()).localScale = new Vector3(num, num, 1f);
					((Component)(object)b).Rect().sizeDelta = ((Graphic)b.icon).rectTransform.sizeDelta;
				}
				if (flag3)
				{
					((Selectable)b).interactable = false;
					((Selectable)b).image.sprite = null;
					((Graphic)((Selectable)b).image).color = Color32.op_Implicit(new Color32(byte.MaxValue, byte.MaxValue, byte.MaxValue, (byte)120));
					((Graphic)((Selectable)b).image).raycastTarget = true;
				}
				else
				{
					((Graphic)((Selectable)b).image).raycastTarget = true;
				}
			},
			onList = (UIList.SortMode m) =>
			{
				//IL_0071: Unknown result type (might be due to invalid IL or missing references)
				//IL_008b: Unknown result type (might be due to invalid IL or missing references)
				//IL_00b7: Unknown result type (might be due to invalid IL or missing references)
				//IL_00bc: Unknown result type (might be due to invalid IL or missing references)
				//IL_022a: Unknown result type (might be due to invalid IL or missing references)
				//IL_022f: Unknown result type (might be due to invalid IL or missing references)
				//IL_027d: Unknown result type (might be due to invalid IL or missing references)
				//IL_0297: Unknown result type (might be due to invalid IL or missing references)
				list.bgType = (UseGrid ? UIList.BGType.grid : UIList.BGType.none);
				if (Object.op_Implicit((Object)(object)list.bgGrid))
				{
					((Component)(object)list.bgGrid).SetActive(UseGrid);
					((Graphic)list.bgGrid).color = style.gridColor;
					if (window.saveData.color.a != 0)
					{
						((Graphic)list.bgGrid).color = Color32.op_Implicit(window.saveData.color);
					}
				}
				if (IsMagicChest)
				{
					owner.Container.things.RefreshGrid(uiMagic, window.saveData);
				}
				else
				{
					owner.Container.things.RefreshGrid();
				}
				if (UseGrid)
				{
					if (IsMagicChest)
					{
						for (int i = 0; i < owner.Container.things.GridSize; i++)
						{
							list.Add(owner.Things[i]);
						}
					}
					else
					{
						int count = owner.Things.Count;
						int num = (int)Mathf.Ceil((float)(count / g.constraintCount + ((count % g.constraintCount != 0) ? 1 : 0))) * g.constraintCount;
						for (int j = 0; j < num; j++)
						{
							list.Add((j < count) ? owner.Things[j] : null);
						}
					}
				}
				else
				{
					Vector2 sizeDelta2 = ((Component)(object)list).Rect().sizeDelta;
					foreach (Thing thing2 in owner.Things)
					{
						if (thing2 != null)
						{
							list.Add(thing2);
							if (thing2.posInvX == 0 && thing2.posInvY == 0)
							{
								thing2.posInvX = EMono.rnd((int)sizeDelta2.x - 60) + 30;
								thing2.posInvY = EMono.rnd((int)sizeDelta2.y - 60) + 30;
							}
						}
					}
				}
				if (floatMode)
				{
					window.setting.tabs[0].idLang = "captionInvFloat".lang(owner.Container.IsPC ? "" : owner.Container.Name, ((float)owner.Container.ChildrenWeight / 1000f).ToString("F1") + "/" + ((float)owner.Container.WeightLimit / 1000f).ToString("F1"));
				}
			}
		};
		bool sorted = false;
		list.callbacks = callback;
		list.onBeforeRedraw = () =>
		{
			if (IsMagicChest)
			{
				if (firstMouseRightDown || (!Input.GetMouseButton(1) && !Input.GetKey((KeyCode)304) && !Input.GetKey((KeyCode)303)))
				{
					if (sortDirty)
					{
						Sort(redraw: false);
					}
					firstMouseRightDown = false;
					owner.Container.things.RefreshGrid(uiMagic, window.saveData);
				}
			}
			else
			{
				if (window.saveData.alwaysSort && sortDirty && !sorted && (firstMouseRightDown || (!Input.GetMouseButton(1) && !Input.GetKey((KeyCode)304) && !Input.GetKey((KeyCode)303))))
				{
					sorted = true;
					Sort();
					sorted = false;
					firstMouseRightDown = false;
				}
				owner.Container.things.RefreshGrid();
			}
			dirty = false;
			if (UseGrid)
			{
				UIList uIList = list;
				for (int i = 0; i < uIList.buttons.Count; i++)
				{
					UIList.ButtonPair value = uIList.buttons[i];
					value.obj = ((i < owner.Container.things.grid.Count) ? owner.Container.things.grid[i] : null);
					uIList.buttons[i] = value;
				}
			}
		};
		list.onAfterRedraw = () =>
		{
			if (!layer.floatInv)
			{
				int num = 0;
				foreach (UIList.ButtonPair button in list.buttons)
				{
					if ((button.component as ButtonGrid).card is Thing thing)
					{
						num += thing.ChildrenAndSelfWeight;
					}
				}
				string text = "";
				text = "statsInv2".lang(owner.Container.things.Count.ToString() ?? "", list.ItemCount.ToString() ?? "", Lang._weight(num) + "/" + Lang._weight(owner.Container.WeightLimit));
				layer.windows[0].textStats.SetText(text);
			}
			if (owner.Container.things.IsOverflowing())
			{
				if (!Object.op_Implicit((Object)(object)transOverflow))
				{
					transOverflow = Util.Instantiate("UI/Element/Other/InvOverflow", (Component)(object)((Component)window).transform);
				}
			}
			else if (Object.op_Implicit((Object)(object)transOverflow))
			{
				Object.Destroy((Object)(object)((Component)transOverflow).gameObject);
			}
			LayerInventory.TryShowGuide(list);
			if (Object.op_Implicit((Object)(object)layer.mini))
			{
				layer.mini.Refresh(layer.mini.window.idTab);
			}
			if (Object.op_Implicit((Object)(object)uiMagic))
			{
				uiMagic.OnAfterRedraw();
			}
			UIButton.TryShowTip();
		};
		callback.mold = (UseGrid ? moldButtonGrid : moldButtonGridless);
		if (!UseGrid && !window.saveData.firstSorted)
		{
			Vector2 sizeDelta = ((Component)(object)list).Rect().sizeDelta;
			foreach (Thing thing3 in owner.Things)
			{
				if (thing3 != null)
				{
					thing3.posInvX = EMono.rnd((int)sizeDelta.x - 60) + 30;
					thing3.posInvY = EMono.rnd((int)sizeDelta.y - 60) + 30;
				}
			}
			window.saveData.firstSorted = true;
		}
		list.List();
		((Component)(object)g).RebuildLayoutTo<Layer>();
		list.onAfterRedraw();
		if (Object.op_Implicit((Object)(object)list.bgGrid))
		{
			((Graphic)list.bgGrid).color = style.gridColor;
			if (window.saveData.color.a != 0)
			{
				((Graphic)list.bgGrid).color = Color32.op_Implicit(window.saveData.color);
			}
		}
		if (owner == InvOwner.Trader && owner.UseGuide)
		{
			LayerInventory.SetDirtyAll();
		}
	}
}
