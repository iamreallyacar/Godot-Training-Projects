using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class Dialog : ELayer
{
	public enum InputType
	{
		None,
		Default,
		Password,
		Item,
		DistributionFilter,
		Chat
	}

	public Text textConfetti;

	public Image image;

	public UIText textDetail;

	public UINote note;

	public UIButtonList list;

	public LayoutGroup layout;

	public ScreenEffect effect;

	public UIList listGrid;

	public Transform spacer;

	public List<GridItem> gridItems = new List<GridItem>();

	public UIInputText input;

	public InputType inputType;

	[NonSerialized]
	public EInput.KeyMap keymap;

	[NonSerialized]
	public bool isInputEnter;

	public Action<bool, string> onEnterInput;

	public static bool warned;

	public override void OnAfterInit()
	{
		((Component)(object)((Component)ELayer.ui.hud.textMouseHintRight).transform.parent).SetActive(enable: false);
		((Component)(object)textDetail).SetActive(!((Text)textDetail).text.IsEmpty());
		((Component)(object)listGrid).SetActive(gridItems.Count > 0);
		if (gridItems.Count >= 8)
		{
			LayoutGroup layoutItems = listGrid.layoutItems;
			LayoutGroup obj = ((layoutItems is GridLayoutGroup) ? layoutItems : null);
			((GridLayoutGroup)obj).constraint = (Constraint)1;
			((GridLayoutGroup)obj).constraintCount = 8;
		}
		if (gridItems.Count > 0)
		{
			listGrid.Clear();
			listGrid.callbacks = new UIList.Callback<GridItem, ButtonGrid>
			{
				onInstantiate = (GridItem a, ButtonGrid b) =>
				{
					b.SetItem(a);
				},
				onClick = (GridItem a, ButtonGrid b) =>
				{
					a.OnClick(b);
				}
			};
			foreach (GridItem gridItem in gridItems)
			{
				listGrid.Add(gridItem);
			}
			listGrid.Refresh();
		}
		list.Refresh();
		((Component)(object)this).RebuildLayout(recursive: true);
		GraphicRaycaster g = ((Component)windows[0]).GetComponent<GraphicRaycaster>();
		((Behaviour)g).enabled = false;
		TweenUtil.Delay(0.3f, (Action)(() =>
		{
			if (Object.op_Implicit((Object)(object)g))
			{
				((Behaviour)g).enabled = true;
			}
		}));
		if (Object.op_Implicit((Object)(object)input))
		{
			input.Focus();
		}
		EInput.WaitReleaseKey();
	}

	public void AddButton(string text, Action onClick = null, bool close = true)
	{
		list.AddButton(null, text, () =>
		{
			if (onClick != null)
			{
				onClick();
			}
			if (close)
			{
				Close();
			}
		});
	}

	private void Update()
	{
		if (Object.op_Implicit((Object)(object)input) && option.canClose && Input.GetKeyDown((KeyCode)27))
		{
			Close();
		}
	}

	public override bool OnBack()
	{
		if (keymap != null && (!EInput.rightMouse.pressing || EInput.rightMouse.usedKey))
		{
			return false;
		}
		return base.OnBack();
	}

	public override void OnUpdateInput()
	{
		//IL_0191: Unknown result type (might be due to invalid IL or missing references)
		//IL_01bd: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c5: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d1: Unknown result type (might be due to invalid IL or missing references)
		//IL_020a: Unknown result type (might be due to invalid IL or missing references)
		//IL_020f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0258: Unknown result type (might be due to invalid IL or missing references)
		//IL_025a: Unknown result type (might be due to invalid IL or missing references)
		//IL_022f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0234: Unknown result type (might be due to invalid IL or missing references)
		if (Object.op_Implicit((Object)(object)input) && option.canClose && (Input.GetKeyDown((KeyCode)13) || Input.GetKeyDown((KeyCode)271)) && keymap == null)
		{
			isInputEnter = true;
			Close();
			return;
		}
		if (!((Component)input).gameObject.activeInHierarchy && (Object)(object)this.list != (Object)null)
		{
			foreach (UIList.ButtonPair button in this.list.buttons)
			{
				UIButton uIButton = button.component as UIButton;
				if (Object.op_Implicit((Object)(object)uIButton) && ((Selectable)uIButton).interactable && !EInput.waitReleaseAnyKey && Object.op_Implicit((Object)(object)uIButton.keyText) && !((Text)uIButton.keyText).text.IsEmpty() && ((Text)uIButton.keyText).text == Input.inputString)
				{
					((UnityEvent)((Button)uIButton).onClick).Invoke();
					return;
				}
			}
		}
		if (keymap != null)
		{
			List<KeyCode> list = new List<KeyCode>
			{
				(KeyCode)323,
				(KeyCode)324,
				(KeyCode)325,
				(KeyCode)326,
				(KeyCode)327,
				(KeyCode)27,
				(KeyCode)304,
				(KeyCode)127
			};
			if (Input.GetKeyDown((KeyCode)127))
			{
				if (keymap.required)
				{
					SE.Beep();
					return;
				}
				SE.Tab();
				keymap.key = (KeyCode)0;
				Close();
				return;
			}
			foreach (KeyCode value in Enum.GetValues(typeof(KeyCode)))
			{
				if (list.Contains(value) || !Input.GetKey(value))
				{
					continue;
				}
				foreach (EInput.KeyMap item in ELayer.core.config.input.keys.List())
				{
					if (item.key == value && item.GetGroup() == keymap.GetGroup())
					{
						item.key = keymap.key;
					}
				}
				keymap.key = value;
				SE.Tab();
				Close();
				return;
			}
		}
		base.OnUpdateInput();
	}

	public void OnEnterInput()
	{
		isInputEnter = true;
		Close();
	}

	public override void OnKill()
	{
		((Component)(object)((Component)ELayer.ui.hud.textMouseHintRight).transform.parent).SetActive(enable: true);
		if (Object.op_Implicit((Object)(object)input) && onEnterInput != null)
		{
			onEnterInput(!isInputEnter, input.Text);
		}
		if (Object.op_Implicit((Object)(object)input))
		{
			input.field.DeactivateInputField();
		}
		EInput.WaitReleaseKey();
	}

	public static Dialog CreateNarration(string idImage, string idText)
	{
		Dialog dialog = Layer.Create<Dialog>("DialogNarration");
		((Component)(object)dialog.image).SetActive(enable: true);
		dialog.image.sprite = Resources.Load<Sprite>("Media/Graphics/Image/Dialog/" + idImage);
		((Graphic)dialog.image).SetNativeSize();
		dialog.textDetail.SetText(IO.LoadText(CorePath.CorePackage.TextNarration + idText + ".txt"));
		return dialog;
	}

	public static Dialog Ok(string langDetail, Action action = null)
	{
		Dialog dialog = Layer.Create<Dialog>();
		dialog.textDetail.SetText(langDetail.lang() + " ");
		dialog.list.AddButton(null, Lang.Get("ok"), dialog.Close);
		if (action != null)
		{
			dialog.SetOnKill(action);
		}
		ELayer.ui.AddLayer(dialog);
		return dialog;
	}

	public static Dialog Choice(string langDetail, Action<Dialog> action)
	{
		Dialog dialog = Layer.Create<Dialog>();
		dialog.textDetail.SetText(langDetail.lang() + " ");
		action(dialog);
		ELayer.ui.AddLayer(dialog);
		return dialog;
	}

	public static Dialog YesNo(string langDetail, Action actionYes, Action actionNo = null, string langYes = "yes", string langNo = "no")
	{
		Dialog d = Layer.Create<Dialog>();
		d.textDetail.SetText(langDetail.lang() + " ");
		d.list.AddButton(null, Lang.Get(langYes), () =>
		{
			if (actionYes != null)
			{
				actionYes();
			}
			d.Close();
		});
		d.list.AddButton(null, Lang.Get(langNo), () =>
		{
			if (actionNo != null)
			{
				actionNo();
			}
			d.Close();
		});
		ELayer.ui.AddLayer(d);
		return d;
	}

	public static Dialog List<TValue>(string langDetail, ICollection<TValue> items, Func<TValue, string> getString, Func<int, string, bool> onSelect, bool canCancel = false)
	{
		Dialog d = Layer.Create<Dialog>();
		d.textDetail.SetText(langDetail.lang() + " ");
		int num = 0;
		foreach (TValue item in items)
		{
			int _i = num;
			d.list.AddButton(null, getString(item).lang(), () =>
			{
				if (onSelect(_i, getString(item)))
				{
					d.Close();
				}
			});
			num++;
		}
		d.option.canClose = canCancel;
		ELayer.ui.AddLayer(d);
		return d;
	}

	public static void TryWarn(string lang, Action action, bool yes = true, string text = null)
	{
		Dialog d = Layer.Create<Dialog>();
		d.textDetail.SetText(text ?? (lang.lang() + " "));
		d.SetOnKill(() =>
		{
			ELayer.core.actionsNextFrame.Add(() =>
			{
				ActPlan.warning = false;
			});
		});
		d.list.AddButton(null, Lang.Get("yes"), () =>
		{
			d.Close();
			Commit();
		});
		if (yes)
		{
			d.list.AddButton(null, Lang.Get("yes_dontask"), () =>
			{
				switch (lang)
				{
				case "warn_crime":
					ELayer.core.config.game.ignoreWarnCrime = true;
					break;
				case "warn_mana":
					ELayer.core.config.game.ignoreWarnMana = true;
					break;
				case "warn_disassemble":
					ELayer.core.config.game.ignoreWarnDisassemble = true;
					break;
				case "warn_slaughter":
					ELayer.core.config.game.ignoreWarnSlaughter = true;
					break;
				}
				d.Close();
				Commit();
			});
		}
		d.list.AddButton(null, Lang.Get("no"), () =>
		{
			d.Close();
		});
		if (!yes)
		{
			d.list.AddButton(null, Lang.Get("no_dontask"), () =>
			{
				string text2 = lang;
				if (!(text2 == "warn_parallels"))
				{
					if (text2 == "warn_linuxMod")
					{
						ELayer.core.config.ignoreLinuxModWarning = true;
					}
				}
				else
				{
					ELayer.core.config.ignoreParallelsWarning = true;
				}
				d.Close();
			});
		}
		ELayer.ui.AddLayer(d);
		void Commit()
		{
			warned = true;
			action();
			warned = false;
		}
	}

	public static void TryWarnSlaughter(Action action, Chara c)
	{
		if (ELayer.core.config.game.ignoreWarnSlaughter)
		{
			warned = true;
			action();
			warned = false;
			ActPlan.warning = false;
		}
		else
		{
			TryWarn("warn_slaughter", action, yes: true, "warn_slaughter".lang(c.Name));
		}
	}

	public static void TryWarnCrime(Action action)
	{
		if (!ELayer.core.config.game.warnCrime || ELayer.core.config.game.ignoreWarnCrime)
		{
			warned = true;
			action();
			warned = false;
			ActPlan.warning = false;
		}
		else
		{
			TryWarn("warn_crime", action);
		}
	}

	public static void TryWarnMana(Action action)
	{
		if (!ELayer.core.config.game.warnMana || ELayer.core.config.game.ignoreWarnMana)
		{
			warned = true;
			action();
			warned = false;
			ActPlan.warning = false;
		}
		else
		{
			TryWarn("warn_mana", action);
		}
	}

	public static void TryWarnDisassemble(Action action)
	{
		if (!ELayer.core.config.game.warnDisassemble || ELayer.core.config.game.ignoreWarnDisassemble)
		{
			warned = true;
			action();
			warned = false;
		}
		else
		{
			TryWarn("warn_disassemble", action);
		}
	}

	public static Dialog Gift(string langHeader, bool autoAdd, params Card[] cards)
	{
		return Gift(langHeader, autoAdd, new List<Card>(cards));
	}

	public static Dialog Gift(string langHeader, bool autoAdd, List<Card> list)
	{
		List<GridItem> list2 = new List<GridItem>();
		foreach (Card item in list)
		{
			list2.Add(new GridItemCard
			{
				c = item
			});
		}
		return Gift(langHeader, autoAdd, list2);
	}

	public static Dialog Gift(string langHeader, bool autoAdd, List<GridItem> list)
	{
		Dialog d = Layer.Create<Dialog>();
		((Component)(object)d.spacer).SetActive(enable: false);
		d.note.AddHeader(langHeader.IsEmpty("headerGift").lang());
		d.list.AddButton(null, Lang.Get("ok"), () =>
		{
			if (autoAdd)
			{
				foreach (GridItem item in list)
				{
					item.AutoAdd();
				}
			}
			d.Close();
		});
		d.option.soundActivate = null;
		d.option.canClose = false;
		d.gridItems = list;
		ELayer.Sound.Play("good");
		ELayer.ui.AddLayer(d);
		return d;
	}

	public static Dialog Recipe(List<RecipeSource> list)
	{
		Dialog d = Layer.Create<Dialog>();
		((Component)(object)d.spacer).SetActive(enable: false);
		d.note.AddHeader("giftRecipe".lang());
		d.list.AddButton(null, Lang.Get("ok"), () =>
		{
			d.Close();
		});
		d.option.soundActivate = null;
		for (int num = 0; num < list.Count; num++)
		{
			RecipeSource recipeSource = list[num];
			List<Recipe.Ingredient> ingredients = recipeSource.GetIngredients();
			if (ingredients.Count > 0 && ELayer.sources.cards.map.ContainsKey(ingredients[0].id))
			{
				ELayer.sources.cards.map[ingredients[0].id].GetName();
			}
			d.note.AddText("・" + recipeSource.Name.ToTitleCase());
			if (num >= 9 && list.Count > 10)
			{
				d.note.Space(6);
				d.note.AddText("moreRecipes".lang((list.Count - 10).ToString() ?? ""));
				break;
			}
		}
		d.SetOnKill((Action)SE.Click);
		ELayer.Sound.Play("idea");
		ELayer.ui.AddLayer(d);
		return d;
	}

	public static Dialog Confetti(string langTitle, string langDetail, string langConfetti = "Grats!")
	{
		ELayer.Sound.Play("confetti");
		return _Confetti("DialogConfetti", langTitle, langDetail, langConfetti);
	}

	public static Dialog ConfettiSimple(string langTitle, string langDetail, string langConfetti = "Grats!")
	{
		ELayer.Sound.Play("confettiSimple");
		return _Confetti("DialogConfettiSimple", langTitle, langDetail, langConfetti);
	}

	public static Dialog _Confetti(string idPrefab, string langTitle, string langDetail, string langConfetti = "Grats!")
	{
		Dialog d = Layer.Create(idPrefab) as Dialog;
		d.textConfetti.text = langConfetti.lang();
		d.textDetail.SetText(langDetail.lang());
		d.list.AddButton(null, Lang.Get("ok"), () =>
		{
			d.Close();
		});
		ELayer.ui.AddLayer(d);
		return d;
	}

	public static Dialog Keymap(EInput.KeyMap keymap)
	{
		Dialog dialog = Layer.Create<Dialog>("DialogKeymap");
		dialog.textDetail.SetText("dialog_keymap".lang(("key_" + keymap.action).lang()));
		dialog.keymap = keymap;
		ELayer.ui.AddLayer(dialog);
		return dialog;
	}

	public static Dialog InputName(string langDetail, string text, Action<bool, string> onClose, InputType inputType = InputType.Default)
	{
		Dialog d = Layer.Create<Dialog>("DialogInput");
		d.inputType = inputType;
		d.langHint = langDetail;
		((Text)d.note.AddText(langDetail.lang()).text1).alignment = (TextAnchor)4;
		switch (inputType)
		{
		case InputType.Chat:
			d.input.field.characterLimit = 500;
			break;
		case InputType.DistributionFilter:
			d.input.field.characterLimit = 100;
			break;
		case InputType.Item:
			d.input.field.characterLimit = 30;
			break;
		case InputType.Password:
			d.input.field.characterLimit = 8;
			d.input.field.contentType = (ContentType)4;
			break;
		}
		d.input.Text = text;
		d.onEnterInput = onClose;
		d.list.AddButton(null, Lang.Get("ok"), () =>
		{
			onClose(arg1: false, d.input.Text);
			d.Close();
		});
		d.list.AddButton(null, Lang.Get("cancel"), () =>
		{
			onClose(arg1: true, "");
			d.Close();
		});
		ELayer.ui.AddLayer(d);
		return d;
	}
}
