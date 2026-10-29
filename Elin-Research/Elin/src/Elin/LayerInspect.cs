using System;
using System.Collections.Generic;
using System.Runtime.CompilerServices;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerInspect : ELayer
{
	public class MenuItem
	{
		public string id;

		public string text;

		public UnityAction action;

		public Card card;

		public RenderRow renderRow;
	}

	[Serializable]
	[CompilerGenerated]
	private sealed class _003C_003Ec
	{
		public static readonly _003C_003Ec _003C_003E9 = new _003C_003Ec();

		public static Action<MenuItem, ButtonGeneral> _003C_003E9__6_0;

		public static Action<MenuItem, ButtonGeneral> _003C_003E9__6_1;

		public static UnityAction _003C_003E9__8_0;

		internal void _003CRefresh_003Eb__6_0(MenuItem a, ButtonGeneral b)
		{
			if (a.action != null)
			{
				a.action.Invoke();
			}
		}

		internal void _003CRefresh_003Eb__6_1(MenuItem a, ButtonGeneral b)
		{
			if (a.card != null)
			{
				b.SetCard(a.card);
				return;
			}
			((Text)b.mainText).text = a.text;
			if (a.renderRow != null)
			{
				a.renderRow.SetImage(b.icon);
			}
		}

		internal void _003CGetMenuItems_003Eb__8_0()
		{
		}
	}

	public bool inspectMap;

	public UIList list;

	public List<MenuItem> items = new List<MenuItem>();

	public void SetItems(List<Thing> things)
	{
		foreach (Thing thing in things)
		{
			items.Add(GetItem(thing));
		}
		Refresh();
	}

	public void SetItemsOnHitPoint()
	{
		inspectMap = true;
		items = GetMenuItems();
		Refresh();
	}

	public override void OnUpdateInput()
	{
		if (!inspectMap)
		{
			return;
		}
		if (Input.GetMouseButtonDown(0))
		{
			if (!ELayer.ui.isPointerOverUI && Scene.HitPoint.IsValid)
			{
				SetItemsOnHitPoint();
			}
		}
		else
		{
			_ = Input.anyKeyDown;
		}
	}

	public void Refresh()
	{
		list.Clear();
		list.callbacks = new UIList.Callback<MenuItem, ButtonGeneral>
		{
			onClick = (MenuItem a, ButtonGeneral b) =>
			{
				if (a.action != null)
				{
					a.action.Invoke();
				}
			},
			onInstantiate = (MenuItem a, ButtonGeneral b) =>
			{
				if (a.card != null)
				{
					b.SetCard(a.card);
				}
				else
				{
					((Text)b.mainText).text = a.text;
					if (a.renderRow != null)
					{
						a.renderRow.SetImage(b.icon);
					}
				}
			}
		};
		list.AddCollection(items);
		list.Refresh();
	}

	public static MenuItem GetItem(Card t)
	{
		//IL_0037: Unknown result type (might be due to invalid IL or missing references)
		//IL_0041: Expected Obj, but got Unknown
		return new MenuItem
		{
			card = t,
			text = t.Name,
			action = () =>
			{
				if (t.isChara)
				{
					ELayer.ui.AddLayer<LayerChara>().SetChara(t.Chara);
				}
				else
				{
					ELayer.ui.AddLayer<LayerInfo>().Set(t);
				}
			}
		};
	}

	public static List<MenuItem> GetMenuItems()
	{
		//IL_00fd: Unknown result type (might be due to invalid IL or missing references)
		//IL_0107: Expected Obj, but got Unknown
		//IL_00b2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bd: Expected Obj, but got Unknown
		//IL_0158: Unknown result type (might be due to invalid IL or missing references)
		//IL_0162: Expected Obj, but got Unknown
		//IL_01b3: Unknown result type (might be due to invalid IL or missing references)
		//IL_01bd: Expected Obj, but got Unknown
		//IL_020e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0218: Expected Obj, but got Unknown
		List<MenuItem> list = new List<MenuItem>();
		Point point = Scene.HitPoint.Copy();
		if (!point.IsValid)
		{
			return list;
		}
		foreach (Card item in point.ListCards())
		{
			if (item.isSynced)
			{
				list.Add(GetItem(item));
			}
		}
		if (point.area != null)
		{
			MenuItem menuItem = new MenuItem
			{
				text = point.area.Name
			};
			UnityAction val = _003C_003Ec._003C_003E9__8_0;
			if (val == null)
			{
				UnityAction val2 = () =>
				{
				};
				_003C_003Ec._003C_003E9__8_0 = val2;
				val = val2;
			}
			menuItem.action = val;
			list.Add(menuItem);
		}
		if (point.cell.HasLiquid)
		{
			list.Add(new MenuItem
			{
				text = point.cell.GetLiquidName(),
				action = () =>
				{
					ELayer.ui.AddLayer<LayerInfo>().SetLiquid(point.cell);
				},
				renderRow = point.cell.sourceEffect
			});
		}
		if (point.matBlock.id != 0)
		{
			list.Add(new MenuItem
			{
				text = point.cell.GetBlockName(),
				action = () =>
				{
					ELayer.ui.AddLayer<LayerInfo>().SetBlock(point.cell);
				},
				renderRow = point.cell.sourceBlock
			});
		}
		if (point.matFloor.id != 0)
		{
			list.Add(new MenuItem
			{
				text = point.cell.GetFloorName(),
				action = () =>
				{
					ELayer.ui.AddLayer<LayerInfo>().SetFloor(point.cell);
				},
				renderRow = point.cell.sourceFloor
			});
		}
		if (point.cell.obj != 0)
		{
			list.Add(new MenuItem
			{
				text = point.sourceObj.GetName(),
				action = () =>
				{
					ELayer.ui.AddLayer<LayerInfo>().SetObj(point.cell);
				},
				renderRow = point.cell.sourceObj
			});
		}
		return list;
	}
}
