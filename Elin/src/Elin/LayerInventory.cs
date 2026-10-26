using System;
using System.Collections.Generic;
using UnityEngine;

public class LayerInventory : ELayer
{
	public static List<LayerInventory> listInv = new List<LayerInventory>();

	public static InvOwner highlightInv;

	public List<UIInventory> invs = new List<UIInventory>();

	public UICurrency uiCurrency;

	public bool floatInv;

	public bool mainInv;

	public WindowCharaMini mini;

	[NonSerialized]
	public bool wasInventoryOpen;

	public InvOwner Inv => invs[0].tabs[0].owner;

	public static LayerInventory GetTopLayer(Thing t, bool includePlayer = false, InvOwner exclude = null)
	{
		LayerInventory result = null;
		int num = -1;
		foreach (LayerInventory item in listInv)
		{
			if (item.IsPlayerContainer(includePlayer) && item.Inv != exclude && !item.Inv.Container.IsToolbelt && !item.Inv.Container.things.IsFull(t, recursive: false))
			{
				int siblingIndex = ((Component)item).transform.GetSiblingIndex();
				if (siblingIndex > num)
				{
					num = siblingIndex;
					result = item;
				}
			}
		}
		return result;
	}

	public static LayerInventory GetLayer(Card t)
	{
		LayerInventory result = null;
		foreach (LayerInventory item in listInv)
		{
			if (item.Inv.Container == t)
			{
				return item;
			}
		}
		return result;
	}

	public static LayerInventory GetPCLayer()
	{
		return GetLayer(ELayer.pc);
	}

	public static void Close(Thing t)
	{
		foreach (LayerInventory item in listInv)
		{
			if (item.invs[0].owner.Container == t)
			{
				item.Close();
				break;
			}
		}
	}

	public static bool IsOpen(Thing t)
	{
		foreach (LayerInventory item in listInv)
		{
			if (item.invs[0].owner.Container == t)
			{
				return true;
			}
		}
		return false;
	}

	public static void SetDirty(Thing t)
	{
		if (!ELayer.game.altInv || t == null)
		{
			return;
		}
		foreach (LayerInventory item in listInv)
		{
			if (item.invs[0].owner.Container == t.parent || (Object.op_Implicit((Object)(object)item.mini) && ((Component)item.mini).gameObject.activeInHierarchy))
			{
				item.invs[0].dirty = (item.invs[0].sortDirty = true);
			}
		}
		if (t.invY == 1 || ELayer.pc.held == t)
		{
			WidgetCurrentTool.dirty = true;
		}
		if (t.isEquipped)
		{
			WidgetEquip.dirty = true;
		}
	}

	public static void SetDirtyAll(bool immediate = false)
	{
		foreach (LayerInventory item in listInv)
		{
			item.invs[0].dirty = true;
			if (immediate)
			{
				item.invs[0].CheckDirty();
			}
		}
		if (Object.op_Implicit((Object)(object)WidgetEquip.Instance))
		{
			WidgetEquip.dirty = true;
			if (immediate)
			{
				WidgetEquip.Instance.CheckDirty();
			}
		}
		WidgetCurrentTool.dirty = true;
		if (immediate)
		{
			WidgetCurrentTool.Instance.CheckDirty();
		}
	}

	public static void TryShowGuide(UIList list)
	{
		List<ButtonGrid> list2 = new List<ButtonGrid>();
		foreach (UIList.ButtonPair button in list.buttons)
		{
			ButtonGrid buttonGrid = button.component as ButtonGrid;
			if (Object.op_Implicit((Object)(object)buttonGrid))
			{
				list2.Add(buttonGrid);
			}
		}
		TryShowGuide(list2);
	}

	public static void TryShowGuide(List<ButtonGrid> list)
	{
		bool flag = InvOwner.HasTrader && InvOwner.Trader.UseGuide;
		if (flag)
		{
			WidgetSearch.selected = null;
		}
		bool flag2 = Object.op_Implicit((Object)(object)WidgetSearch.Instance) && WidgetSearch.selected != null && !ELayer.ui.IsDragging;
		if (!flag2 && WidgetEquip.dragEquip == null && (Object)(object)LayerAbility.hotElement == (Object)null && !flag)
		{
			return;
		}
		foreach (ButtonGrid item in list)
		{
			Thing thing = item.card as Thing;
			if ((Object)(object)LayerAbility.hotElement != (Object)null)
			{
				if (Object.op_Implicit((Object)(object)item) && item.invOwner != null && (thing == null || thing.trait is TraitAbility) && item.invOwner.owner == ELayer.pc && !(item.invOwner is InvOwnerEquip))
				{
					item.Attach("guide", rightAttach: false);
				}
			}
			else if (WidgetEquip.dragEquip != null && !flag)
			{
				if (item.invOwner is InvOwnerEquip invOwnerEquip && invOwnerEquip.slot.elementId == WidgetEquip.dragEquip.category.slot)
				{
					item.Attach("guide", rightAttach: false);
				}
			}
			else if (flag2)
			{
				if (item.card == WidgetSearch.selected || item.card == WidgetSearch.selected.parent)
				{
					item.Attach("guide", rightAttach: false);
				}
			}
			else
			{
				if (thing == null)
				{
					continue;
				}
				bool show = InvOwner.Trader.ShouldShowGuide(thing);
				if (!show && thing.CanSearchContents)
				{
					thing.things.Foreach((Thing _t) =>
					{
						if (!show && InvOwner.Trader.ShouldShowGuide(_t))
						{
							show = true;
						}
					});
				}
				if (show)
				{
					item.Attach("guide", rightAttach: false);
				}
			}
		}
	}

	public bool IsPlayerContainer(bool includePlayer = false)
	{
		if (invs[0].tabs[0].mode != UIInventory.Mode.All)
		{
			return false;
		}
		if (!includePlayer && invs[0].owner.Container == ELayer.pc)
		{
			return false;
		}
		return invs[0].owner.Container.GetRootCard() == ELayer.pc;
	}

	public Card GetPlayerContainer()
	{
		UIInventory.Tab tab = invs[0].tabs[0];
		if (!IsPlayerContainer())
		{
			return null;
		}
		return tab.owner.Container;
	}

	public override bool HeaderIsListOf(int id)
	{
		return false;
	}

	public override void OnInit()
	{
		foreach (UIInventory inv in invs)
		{
			inv.OnInit();
		}
		listInv.Add(this);
		if (Inv.Container == ELayer.pc)
		{
			InvOwner.Main = Inv;
		}
		if (!floatInv)
		{
			InvOwner.Trader = Inv;
			wasInventoryOpen = ELayer.ui.IsInventoryOpen;
			if (!wasInventoryOpen)
			{
				ELayer.ui.OpenFloatInv(ignoreSound: true);
			}
		}
	}

	public override void OnAfterInit()
	{
		ELayer.core.actionsNextFrame.Add(() =>
		{
			ELayer.core.actionsNextFrame.Add(() =>
			{
				if (Object.op_Implicit((Object)(object)invs[0]) && Object.op_Implicit((Object)(object)((Component)invs[0]).gameObject))
				{
					invs[0].RefreshHighlight();
				}
			});
		});
	}

	public UIInventory SetInv(int idWindow = 0)
	{
		UIInventory uIInventory = invs[idWindow];
		uIInventory.window = windows[idWindow];
		uIInventory.layer = this;
		return uIInventory;
	}

	public override void OnUpdateInput()
	{
		if (EInput.action == EAction.MenuInventory || Input.GetKeyDown((KeyCode)9))
		{
			Close();
			EInput.WaitReleaseKey();
			return;
		}
		if (EInput.action == EAction.Dump)
		{
			TaskDump.TryPerform();
		}
		base.OnUpdateInput();
	}

	public override void OnKill()
	{
		listInv.Remove(this);
		EInput.haltInput = false;
		if (Inv == InvOwner.Trader)
		{
			if (Inv.UseGuide)
			{
				SetDirtyAll();
			}
			InvOwner.Trader = null;
			if (!wasInventoryOpen && ELayer.ui.IsInventoryOpen)
			{
				ELayer.ui.ToggleInventory();
			}
		}
		if (Inv.Container == ELayer.pc)
		{
			InvOwner.Main = null;
		}
		if (!ELayer.game.isKilling && Inv.owner == ELayer.pc)
		{
			SE.Play("pop_inventory_deactivate");
		}
	}

	private void OnDestroy()
	{
		if (invs.Count > 0)
		{
			SetDirty(invs[0].owner.Container.Thing);
		}
		listInv.Remove(this);
	}

	public override void OnRightClick()
	{
		if (invs[0].isList)
		{
			base.OnRightClick();
		}
		if (!invs[0].floatMode && (Object)(object)InputModuleEX.GetComponentOf<ButtonGrid>() == (Object)null)
		{
			Close();
		}
	}

	public static LayerInventory _Create(string path = "")
	{
		if (ELayer.game.altInv && path.IsEmpty())
		{
			path = "LayerInventoryGrid";
		}
		return Layer.Create(path.IsEmpty() ? "LayerInventory" : ("LayerInventory/" + path)) as LayerInventory;
	}

	public static LayerInventory CreatePCBackpack(bool mousePos = false)
	{
		LayerInventory layerInventory = _Create("LayerInventoryFloatMain");
		Window window = layerInventory.windows[0];
		layerInventory.mainInv = true;
		window.setting.saveWindow = true;
		UIInventory uIInventory = layerInventory.SetInv();
		uIInventory.AddTab(new InvOwner(ELayer.pc));
		uIInventory.SetHeader("stash");
		uIInventory.floatMode = true;
		return layerInventory;
	}

	public static bool CloseAllyInv(Chara c)
	{
		foreach (LayerInventory item in listInv.Copy())
		{
			if (item.Inv.owner == c)
			{
				ELayer.ui.layerFloat.RemoveLayer(item);
				return true;
			}
		}
		return false;
	}

	public static void CloseAllyInv()
	{
		foreach (LayerInventory item in listInv.Copy())
		{
			if (!item.IsPlayerContainer(includePlayer: true))
			{
				ELayer.ui.layerFloat.RemoveLayer(item);
			}
		}
	}

	public static LayerInventory CreateContainerAlly(Chara owner, Card container)
	{
		//IL_0080: Unknown result type (might be due to invalid IL or missing references)
		//IL_0085: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b3: Unknown result type (might be due to invalid IL or missing references)
		SetDirty(container.Thing);
		CloseAllyInv();
		LayerInventory layerInventory = _Create("LayerInventoryFloat");
		UIInventory uIInventory = layerInventory.SetInv();
		Window window = layerInventory.windows[0];
		((Component)(object)window.buttonClose).SetActive(enable: true);
		uIInventory.AddTab(new InvOwnerAlly(owner, container.Thing));
		uIInventory.tabs[0].textTab = container.Name;
		uIInventory.floatMode = true;
		if (ELayer.player.windowAllyInv == null)
		{
			Vector2 sizeDelta = ((Component)(object)window).Rect().sizeDelta;
			ELayer.player.windowAllyInv = new Window.SaveData
			{
				x = 0f,
				y = 200f,
				w = sizeDelta.x,
				h = sizeDelta.y,
				anchor = RectPosition.Center,
				useBG = ELayer.core.config.game.showInvBG,
				advDistribution = false
			};
		}
		window.saveData = ELayer.player.windowAllyInv;
		window.saveData.open = true;
		ELayer.ui.layerFloat.AddLayer(layerInventory);
		window.ClampToScreen();
		window.UpdateSaveData();
		return layerInventory;
	}

	public static bool IsOpen(Card container)
	{
		foreach (LayerInventory item in listInv)
		{
			if (item.GetPlayerContainer() == container)
			{
				return true;
			}
		}
		return false;
	}

	public static LayerInventory CreateContainerPC(Card container)
	{
		//IL_0080: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f6: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fb: Unknown result type (might be due to invalid IL or missing references)
		//IL_0100: Unknown result type (might be due to invalid IL or missing references)
		//IL_0107: Unknown result type (might be due to invalid IL or missing references)
		//IL_010c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0115: Unknown result type (might be due to invalid IL or missing references)
		//IL_0121: Unknown result type (might be due to invalid IL or missing references)
		//IL_012d: Unknown result type (might be due to invalid IL or missing references)
		//IL_013a: Unknown result type (might be due to invalid IL or missing references)
		//IL_01fa: Unknown result type (might be due to invalid IL or missing references)
		//IL_0210: Unknown result type (might be due to invalid IL or missing references)
		//IL_0223: Unknown result type (might be due to invalid IL or missing references)
		//IL_0233: Unknown result type (might be due to invalid IL or missing references)
		//IL_042f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0294: Unknown result type (might be due to invalid IL or missing references)
		//IL_02a5: Unknown result type (might be due to invalid IL or missing references)
		//IL_0407: Unknown result type (might be due to invalid IL or missing references)
		//IL_041d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0427: Unknown result type (might be due to invalid IL or missing references)
		//IL_042c: Unknown result type (might be due to invalid IL or missing references)
		//IL_03a8: Unknown result type (might be due to invalid IL or missing references)
		//IL_03b6: Unknown result type (might be due to invalid IL or missing references)
		//IL_03c4: Unknown result type (might be due to invalid IL or missing references)
		//IL_03d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_03e3: Unknown result type (might be due to invalid IL or missing references)
		//IL_0332: Unknown result type (might be due to invalid IL or missing references)
		//IL_0340: Unknown result type (might be due to invalid IL or missing references)
		//IL_034e: Unknown result type (might be due to invalid IL or missing references)
		//IL_035a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0367: Unknown result type (might be due to invalid IL or missing references)
		//IL_0387: Unknown result type (might be due to invalid IL or missing references)
		//IL_02c5: Unknown result type (might be due to invalid IL or missing references)
		//IL_02d6: Unknown result type (might be due to invalid IL or missing references)
		SetDirty(container.Thing);
		foreach (LayerInventory item in listInv)
		{
			if (item.GetPlayerContainer() == container)
			{
				ELayer.ui.layerFloat.RemoveLayer(item);
				return null;
			}
		}
		LayerInventory layerInventory = _Create("LayerInventoryFloat");
		UIInventory uIInventory = layerInventory.SetInv();
		Window window = layerInventory.windows[0];
		Vector2 val = default;
		bool flag = container.c_windowSaveData == null;
		((Component)(object)window.buttonClose).SetActive(enable: true);
		uIInventory.AddTab(new InvOwner(ELayer.pc, container.Thing));
		uIInventory.tabs[0].textTab = container.Name;
		uIInventory.floatMode = true;
		if (container.c_windowSaveData == null)
		{
			val = ((Component)(object)window).Rect().anchoredPosition + new Vector2(-80f, -80f);
			Vector2 sizeDelta = ((Component)(object)window).Rect().sizeDelta;
			container.c_windowSaveData = new Window.SaveData
			{
				x = val.x,
				y = val.y,
				w = sizeDelta.x,
				h = sizeDelta.y,
				anchor = RectPosition.Auto,
				useBG = ELayer.core.config.game.showInvBG,
				advDistribution = false
			};
			if (container.trait.IsFridge)
			{
				container.c_windowSaveData.onlyRottable = true;
			}
		}
		if (container.IsToolbelt)
		{
			container.c_windowSaveData.useBG = false;
		}
		window.saveData = container.c_windowSaveData;
		window.saveData.open = true;
		if (container.IsToolbelt)
		{
			return layerInventory;
		}
		ELayer.ui.layerFloat.AddLayer(layerInventory);
		if (flag)
		{
			RectTransform val2 = ((Component)(object)window).Rect();
			if (ELayer.player.openContainerCenter)
			{
				val2.anchorMin = new Vector2(0.5f, 0.5f);
				val2.anchorMax = new Vector2(0.5f, 0.5f);
				val = new Vector2(0f, val2.sizeDelta.y / 2f);
			}
			else
			{
				RectTransform val3 = null;
				RectTransform val4 = null;
				foreach (LayerInventory item2 in listInv)
				{
					if (!((Object)(object)item2 == (Object)(object)layerInventory) && item2.IsFloat)
					{
						RectTransform val5 = ((Component)(object)item2.windows[0]).Rect();
						if (!Object.op_Implicit((Object)(object)val4) || ((Transform)((Component)(object)val5).Rect()).localPosition.x < ((Transform)((Component)(object)val4).Rect()).localPosition.x)
						{
							val4 = val5;
						}
						if (!Object.op_Implicit((Object)(object)val3) || ((Transform)((Component)(object)val5).Rect()).localPosition.y > ((Transform)((Component)(object)val3).Rect()).localPosition.y)
						{
							val3 = val5;
						}
					}
				}
				if (uIInventory.tabs[0].owner.Container.things.width < 3 && Object.op_Implicit((Object)(object)val4))
				{
					val2.anchorMin = val4.anchorMin;
					val2.anchorMax = val4.anchorMax;
					val.x = val4.anchoredPosition.x - val2.sizeDelta.x - val4.sizeDelta.x * 0.5f + 35f;
					val.y = val4.anchoredPosition.y;
				}
				else if (Object.op_Implicit((Object)(object)val3))
				{
					val2.anchorMin = val3.anchorMin;
					val2.anchorMax = val3.anchorMax;
					val.x = val3.anchoredPosition.x;
					val.y = val3.anchoredPosition.y + val2.sizeDelta.y - 25f;
				}
				else
				{
					val2.anchorMin = new Vector2(0.5f, 0.5f);
					val2.anchorMax = new Vector2(0.5f, 0.5f);
					val = Vector2.one;
				}
			}
			val2.anchoredPosition = val;
			window.ClampToScreen();
			window.UpdateSaveData();
		}
		return layerInventory;
	}

	public static LayerInventory CreateContainer(Card owner)
	{
		if (owner.GetRootCard() == ELayer.pc)
		{
			return CreateContainerPC(owner);
		}
		Card card = owner;
		if (owner.trait is TraitShippingChest)
		{
			card = ELayer.game.cards.container_shipping;
			card.things.SetSize(owner.things.width, owner.things.height);
			ELayer.player.uidLastShippedZone = ELayer._zone.uid;
		}
		if (owner.trait is TraitDeliveryChest)
		{
			card = ELayer.game.cards.container_deliver;
			Tutorial.Play("deliver_box");
		}
		return CreateContainer(owner, card);
	}

	public static LayerInventory CreateContainer(Card owner, Card container)
	{
		if (container.isChara)
		{
			SE.PopInventory();
		}
		LayerInventory layerInventory = _Create();
		layerInventory.SetInv().AddTab(owner, UIInventory.Mode.Take, container.Thing).dest = ELayer.pc;
		if (container.c_windowSaveData == null)
		{
			container.c_windowSaveData = new Window.SaveData
			{
				useBG = true
			};
			if (container == ELayer.game.cards.container_shipping)
			{
				container.c_windowSaveData.autodump = AutodumpFlag.none;
			}
		}
		layerInventory.windows[0].saveData = container.c_windowSaveData;
		ELayer.ui.AddLayer(layerInventory);
		if (container.id == "barrel")
		{
			if (Object.op_Implicit((Object)(object)WidgetFeed.Instance))
			{
				WidgetFeed.Instance.Nerun("barrel".langList().RandomItem());
			}
			ELayer.player.forceTalk = true;
			ELayer.pc.party.members.RandomItem().Talk("barrel");
		}
		return layerInventory;
	}

	public static LayerInventory CreateContainer<T>(Card c, Card container, CurrencyType currency = CurrencyType.None) where T : InvOwner
	{
		TooltipManager.Instance.disableTimer = 0.1f;
		LayerInventory layerInventory = _Create();
		UIInventory uIInventory = layerInventory.SetInv();
		T owner = Activator.CreateInstance(typeof(T), c, container, currency) as T;
		uIInventory.AddTab(owner, UIInventory.Mode.Buy).dest = ELayer.pc;
		if (container.c_windowSaveData == null)
		{
			container.c_windowSaveData = new Window.SaveData
			{
				useBG = true
			};
		}
		layerInventory.windows[0].saveData = container.c_windowSaveData;
		ELayer.ui.AddLayer(layerInventory);
		return layerInventory;
	}

	public static LayerInventory CreateBuy(Card c, CurrencyType currency = CurrencyType.Money, PriceType price = PriceType.Default)
	{
		LayerInventory layerInventory = _Create();
		UIInventory uIInventory = layerInventory.SetInv();
		Thing thing = c.things.Find("chest_merchant");
		SE.Play("shop_open");
		InvOwnerShop invOwnerShop = new InvOwnerShop(c, thing, currency, price);
		uIInventory.AddTab(invOwnerShop, UIInventory.Mode.Buy).dest = ELayer.pc;
		if (Window.dictData.TryGetValue("ChestMerchant") == null)
		{
			Window.dictData.Add("ChestMerchant", new Window.SaveData
			{
				useBG = true
			});
		}
		layerInventory.windows[0].saveData = thing.GetWindowSaveData();
		uIInventory.tabs[0].owner.BuildUICurrency(layerInventory.uiCurrency, c.trait.CostRerollShop != 0);
		ShopTransaction.current = new ShopTransaction
		{
			trader = invOwnerShop
		};
		layerInventory.SetOnKill(ShopTransaction.current.OnEndTransaction);
		return layerInventory;
	}
}
