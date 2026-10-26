using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class LayerSkinDeco : ELayer
{
	[NonSerialized]
	public Widget widget;

	public Transform widgetHolder;

	public List<SkinDeco> decos => widget.config.skin.decos;

	public SkinConfig cfg => widget.config.skin;

	public override void OnInit()
	{
		base.OnInit();
	}

	public void SetWidget(Widget _widget)
	{
		widget = _widget;
		foreach (SkinDeco deco in decos)
		{
			Activate(deco.actor);
		}
		((Component)widget).transform.SetParent(widgetHolder, false);
	}

	public override void OnUpdateInput()
	{
		//IL_0035: Unknown result type (might be due to invalid IL or missing references)
		//IL_003a: Unknown result type (might be due to invalid IL or missing references)
		if (EInput.leftMouse.clicked)
		{
			if (EInput.leftMouse.dragging)
			{
				return;
			}
			SkinDecoActor selected = InputModuleEX.GetComponentOf<SkinDecoActor>();
			Vector3 clickPos = Input.mousePosition;
			UIContextMenu m = ELayer.ui.CreateContextMenu();
			if (Object.op_Implicit((Object)(object)selected))
			{
				SkinDeco deco = selected.owner;
				m.AddButton("editColor", () =>
				{
					//IL_0010: Unknown result type (might be due to invalid IL or missing references)
					//IL_0015: Unknown result type (might be due to invalid IL or missing references)
					ELayer.ui.AddLayer<LayerColorPicker>().SetColor(deco.color, Color.white, (PickerState state, Color _c) =>
					{
						//IL_0006: Unknown result type (might be due to invalid IL or missing references)
						deco.color = _c;
						selected.Refresh();
					});
				});
				m.AddButton("bringToTop", () =>
				{
					decos.Remove(deco);
					decos.Add(deco);
					((Component)selected).transform.SetAsLastSibling();
				});
				m.AddSlider("rotation", (float n) => (n * 45f).ToString() ?? "", deco.rz, (float a) =>
				{
					deco.rz = (int)a;
					selected.Refresh();
				}, 0f, 7f, isInt: true);
				m.AddSlider("size", (float n) => n.ToString() ?? "", Mathf.Abs(deco.sx), (float a) =>
				{
					deco.sx = (int)a * ((deco.sx > 0) ? 1 : (-1));
					deco.sy = (int)a * ((deco.sy > 0) ? 1 : (-1));
					selected.Refresh();
				}, 10f, 400f, isInt: true);
				m.AddToggle("shadow", deco.shadow, (bool a) =>
				{
					deco.shadow = a;
					selected.Refresh();
				});
				m.AddToggle("reverse", deco.reverse, (bool a) =>
				{
					deco.reverse = a;
					selected.Refresh();
				});
				m.AddToggle("placeBeforeWidget", deco.bottom, (bool a) =>
				{
					deco.bottom = a;
					selected.Refresh();
				});
				m.AddButton("removeDeco", () =>
				{
					widget.RemoveDeco(selected.owner);
				});
			}
			else
			{
				UIContextMenu uIContextMenu = m.AddChild("addDeco");
				UIList uIList = Util.Instantiate<UIList>("UI/Element/List/ListImageGrid", (Component)(object)uIContextMenu);
				uIList.callbacks = new UIList.Callback<Sprite, UIButton>
				{
					onInstantiate = (Sprite a, UIButton _b) =>
					{
						_b.icon.sprite = a;
					},
					onClick = (Sprite a, UIButton _b) =>
					{
						//IL_0016: Unknown result type (might be due to invalid IL or missing references)
						//IL_0064: Unknown result type (might be due to invalid IL or missing references)
						SkinDeco skinDeco = new SkinDeco
						{
							sx = 100,
							sy = 100,
							color = Color.white
						};
						skinDeco.id = int.Parse(((Object)a).name.Remove(0, 4));
						widget.AddDeco(skinDeco);
						SkinDecoActor actor = skinDeco.actor;
						Activate(actor);
						((Component)actor).transform.position = clickPos;
						EInput.Consume();
						m.Hide();
					}
				};
				Sprite[] array = Resources.LoadAll<Sprite>("Media/Graphics/Deco/");
				foreach (Sprite o in array)
				{
					uIList.Add(o);
				}
				uIList.Refresh();
			}
			m.Show();
		}
		if (EInput.rightMouse.down)
		{
			UIContextMenu uIContextMenu2 = ELayer.ui.CreateContextMenu();
			uIContextMenu2.AddButton("quitEdit", () =>
			{
				Close();
			});
			uIContextMenu2.Show();
		}
	}

	public void Activate(SkinDecoActor actor)
	{
		((Graphic)actor.image).raycastTarget = true;
		((Component)actor).transform.SetParent(((Component)this).transform, true);
		UIDragPanel uIDragPanel = ((Component)actor).gameObject.AddComponent<UIDragPanel>();
		uIDragPanel.target = ((Component)(object)actor).Rect();
		uIDragPanel.bound = ((Component)(object)actor).Rect();
		uIDragPanel.clamp = false;
	}

	public override void OnKill()
	{
		//IL_0081: Unknown result type (might be due to invalid IL or missing references)
		//IL_0097: Unknown result type (might be due to invalid IL or missing references)
		((Component)widget).transform.SetParent(((Component)ELayer.ui.widgets).transform, false);
		widget.RefreshOrder();
		foreach (SkinDeco deco in decos)
		{
			SkinDecoActor actor = deco.actor;
			((Graphic)actor.image).raycastTarget = false;
			Object.DestroyImmediate((Object)(object)((Component)actor).gameObject.GetComponent<UIDragPanel>());
			((Component)actor).transform.SetParent(((Component)widget).transform, true);
			deco.x = (int)((Component)(object)actor).Rect().anchoredPosition.x;
			deco.y = (int)((Component)(object)actor).Rect().anchoredPosition.y;
			actor.Refresh();
		}
	}
}
