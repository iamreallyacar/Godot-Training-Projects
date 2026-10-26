using System;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;

public class LayerEditPortrait : ELayer
{
	public Portrait portrait;

	public Chara chara;

	public UISlider sliderPortrait;

	public UIColorPicker uiPicker;

	public UIDynamicList list;

	public PCCData pcc;

	public UIButton buttonGender;

	public UIButton buttonUnique;

	public Color hairColor;

	public Action<Color> action;

	private bool hasColorChanged;

	private bool gender = true;

	private bool unique;

	public void Activate(Chara _chara, PCCData _pcc = null, Action<Color> _action = null)
	{
		//IL_009c: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a6: Unknown result type (might be due to invalid IL or missing references)
		//IL_0079: Unknown result type (might be due to invalid IL or missing references)
		//IL_007e: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d2: Unknown result type (might be due to invalid IL or missing references)
		//IL_011c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0127: Expected Obj, but got Unknown
		//IL_0145: Unknown result type (might be due to invalid IL or missing references)
		//IL_0150: Expected Obj, but got Unknown
		//IL_00bb: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c0: Unknown result type (might be due to invalid IL or missing references)
		chara = _chara;
		pcc = _pcc;
		action = _action;
		if (action == null)
		{
			action = (Color c) =>
			{
			};
		}
		portrait.SetChara(chara);
		if (chara.GetInt(105) == 0)
		{
			hairColor = portrait.GetRandomHairColor(chara);
		}
		else
		{
			hairColor = Color32.op_Implicit(IntColor.FromInt(chara.GetInt(105)));
		}
		if (pcc != null)
		{
			hairColor = pcc.GetHairColor(false);
		}
		uiPicker.SetColor(hairColor, hairColor, (PickerState state, Color _c) =>
		{
			//IL_0005: Unknown result type (might be due to invalid IL or missing references)
			//IL_0040: Unknown result type (might be due to invalid IL or missing references)
			//IL_0028: Unknown result type (might be due to invalid IL or missing references)
			//IL_0063: Unknown result type (might be due to invalid IL or missing references)
			//IL_006a: Unknown result type (might be due to invalid IL or missing references)
			//IL_006b: Unknown result type (might be due to invalid IL or missing references)
			Color val = default;
			ColorUtility.TryParseHtmlString("#" + ColorUtility.ToHtmlStringRGBA(_c), ref val);
			if (pcc == null)
			{
				chara.SetInt(105, IntColor.ToInt(val));
			}
			else
			{
				pcc.SetColor("hair", val);
			}
			portrait.SetChara(chara, pcc);
			action(val);
			hairColor = val;
			hasColorChanged = true;
		});
		RefreshList();
		((MonoBehaviour)this).InvokeRepeating("RefreshHairColor", 0f, 0.1f);
		buttonGender = windows[0].AddBottomButton("portrait_gender", () =>
		{
			gender = !gender;
			RefreshButtons();
			list.List();
		});
		buttonUnique = windows[0].AddBottomButton("portrait_unique", () =>
		{
			unique = !unique;
			RefreshButtons();
			list.List();
		});
		RefreshButtons();
	}

	public void RefreshButtons()
	{
		buttonGender.mainText.SetText("portrait_gender".lang() + " (" + (gender ? "On" : "Off") + ")");
		buttonUnique.mainText.SetText("portrait_unique".lang() + " (" + (unique ? "On" : "Off") + ")");
		((Component)(object)buttonGender).RebuildLayout();
		((Component)(object)buttonUnique).RebuildLayout();
	}

	public void OnClickClear()
	{
		//IL_002f: Unknown result type (might be due to invalid IL or missing references)
		SE.Trash();
		chara.c_idPortrait = null;
		portrait.SetChara(chara, pcc);
		action(hairColor);
	}

	public void RefreshHairColor()
	{
		if (hasColorChanged)
		{
			list.Redraw();
			hasColorChanged = false;
		}
	}

	public void RefreshList()
	{
		list.Clear();
		list.callbacks = new UIList.Callback<ModItem<Sprite>, Portrait>
		{
			onClick = (ModItem<Sprite> a, Portrait b) =>
			{
				//IL_0042: Unknown result type (might be due to invalid IL or missing references)
				list.Select(a);
				SE.Click();
				chara.c_idPortrait = a.id;
				portrait.SetChara(chara, pcc);
				action(hairColor);
			},
			onRedraw = (ModItem<Sprite> a, Portrait b, int i) =>
			{
				//IL_0019: Unknown result type (might be due to invalid IL or missing references)
				b.mainText.SetText(a.id);
				b.SetPortrait(a.id, hairColor);
				b.tooltip.lang = a.id;
			},
			onList = (UIList.SortMode m) =>
			{
				int num = (gender ? chara.bio.gender : 0);
				IEnumerable<ModItem<Sprite>> enumerable = Portrait.ListPortraits(num, "c").Concat(Portrait.ListPortraits(num, "guard")).Concat(Portrait.ListPortraits(num, "special"))
					.Concat(Portrait.ListPortraits(num, "foxfolk"));
				if (unique)
				{
					enumerable = enumerable.Concat(Portrait.ListPortraits(0, "UN"));
				}
				foreach (ModItem<Sprite> item in enumerable.ToList())
				{
					list.Add(item);
				}
			}
		};
		list.List();
		list.Select((ModItem<Sprite> a) => a.id == chara.c_idPortrait);
	}
}
