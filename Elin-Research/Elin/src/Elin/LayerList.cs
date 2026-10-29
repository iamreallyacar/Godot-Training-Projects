using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerList : ELayer
{
	public class CustomItem
	{
		public string lang;

		public Action<int> action;

		public int id;
	}

	public UIList list;

	public UIButton buttonReroll;

	public UIButton highlightTarget;

	public UIItem moldItemCheck;

	public Transform moldItemGeneral;

	public Transform moldItemDetail;

	public bool useItem;

	public bool autoX;

	public bool autoY;

	public bool noSound;

	public UIScrollView scroll;

	public Vector2 sizeMin;

	public Vector2 sizeMax;

	public Vector2 paddings;

	private bool initialized;

	public List<CustomItem> customItems = new List<CustomItem>();

	protected override void Awake()
	{
		base.Awake();
		if (Object.op_Implicit((Object)(object)buttonReroll))
		{
			((Component)(object)buttonReroll).SetActive(enable: false);
		}
	}

	public override void OnInit()
	{
		if (Object.op_Implicit((Object)(object)highlightTarget))
		{
			highlightTarget.DoHighlightTransition();
		}
		EInput.WaitReleaseKey();
	}

	public override void OnUpdateInput()
	{
		foreach (UIList.ButtonPair button in list.buttons)
		{
			ItemGeneral itemGeneral = button.component as ItemGeneral;
			UIButton uIButton = (Object.op_Implicit((Object)(object)itemGeneral) ? itemGeneral.button1 : (button.component as UIButton));
			if (Object.op_Implicit((Object)(object)uIButton) && ((Selectable)uIButton).interactable && !EInput.waitReleaseAnyKey && Object.op_Implicit((Object)(object)uIButton.keyText) && !((Text)uIButton.keyText).text.IsEmpty() && ((Text)uIButton.keyText).text == Input.inputString)
			{
				SE.ClickOk();
				((UnityEvent)((Button)uIButton).onClick).Invoke();
				return;
			}
		}
		base.OnUpdateInput();
	}

	public LayerList SetMold(int index)
	{
		switch (index)
		{
		case 0:
			list.moldItem = moldItemGeneral;
			break;
		case 1:
			list.moldItem = moldItemDetail;
			break;
		}
		return this;
	}

	public LayerList SetSize(float w = 450f, float h = -1f)
	{
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		//IL_0016: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		//IL_0044: Unknown result type (might be due to invalid IL or missing references)
		//IL_004a: Unknown result type (might be due to invalid IL or missing references)
		Vector2 sizeDelta = ((Component)(object)windows[0]).Rect().sizeDelta;
		((Component)(object)windows[0]).Rect().sizeDelta = new Vector2((w == -1f) ? sizeDelta.x : w, (h == -1f) ? sizeDelta.y : h);
		if (w != -1f)
		{
			autoX = false;
		}
		if (h != -1f)
		{
			autoY = false;
		}
		return this;
	}

	public LayerList SetPivot(float x, float y = -1f)
	{
		//IL_0013: Unknown result type (might be due to invalid IL or missing references)
		((Component)(object)windows[0]).Rect().pivot = new Vector2(x, y);
		return this;
	}

	public void RefreshSize()
	{
		//IL_0012: Unknown result type (might be due to invalid IL or missing references)
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0040: Unknown result type (might be due to invalid IL or missing references)
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_004e: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b4: Unknown result type (might be due to invalid IL or missing references)
		//IL_0084: Unknown result type (might be due to invalid IL or missing references)
		RectTransform val = ((Component)(object)windows[0]).Rect();
		float num = val.sizeDelta.x;
		float num2 = val.sizeDelta.y;
		((Component)(object)this).RebuildLayout(recursive: true);
		Vector2 sizeDelta = ((Component)(object)((ScrollRect)scroll).content).Rect().sizeDelta;
		if (autoX)
		{
			num = Mathf.Clamp(sizeDelta.x, sizeMin.x, sizeMax.x) + paddings.x;
		}
		if (autoY)
		{
			num2 = Mathf.Clamp(sizeDelta.y, sizeMin.y, sizeMax.y) + paddings.y;
		}
		val.sizeDelta = new Vector2(num, num2);
	}

	public LayerList SetList<TValue>(ICollection<TValue> items, Func<TValue, string> getString, Action<int, string> onSelect, bool autoClose = true)
	{
		List<string> strs = new List<string>();
		foreach (TValue item in items)
		{
			strs.Add(getString(item));
		}
		SetStringList(() => strs, onSelect, autoClose);
		return this;
	}

	public LayerList SetStringList(Func<ICollection<string>> getList, Action<int, string> onSelect, bool autoClose = true)
	{
		list.callbacks = new UIList.Callback<string, ItemGeneral>
		{
			onClick = (string a, ItemGeneral b) =>
			{
				onSelect(list.items.IndexOf(a), a);
				if (autoClose)
				{
					Close();
				}
			},
			onInstantiate = (string a, ItemGeneral item) =>
			{
				((Text)item.button1.mainText).text = a;
				item.DisableIcon();
				item.Build();
				if (noSound)
				{
					item.button1.soundClick = null;
				}
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (string item in getList())
				{
					list.Add(item);
				}
			}
		};
		list.List();
		RefreshSize();
		return this;
	}

	public LayerList SetList2<TValue>(ICollection<TValue> _list, Func<TValue, string> getText, Action<TValue, ItemGeneral> onClick, Action<TValue, ItemGeneral> onInstantiate, bool autoClose = true)
	{
		list.callbacks = new UIList.Callback<TValue, ItemGeneral>
		{
			onClick = (TValue a, ItemGeneral b) =>
			{
				onClick(a, b);
				if (autoClose)
				{
					Close();
				}
			},
			onInstantiate = (TValue a, ItemGeneral item) =>
			{
				((Text)item.button1.mainText).text = getText(a);
				item.DisableIcon();
				if (noSound)
				{
					item.button1.soundClick = null;
				}
				if (onInstantiate != null)
				{
					onInstantiate(a, item);
				}
				item.Build();
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (TValue item in _list)
				{
					list.Add(item);
				}
			}
		};
		list.List();
		RefreshSize();
		UIButton.TryShowTip(((Component)this).transform);
		return this;
	}

	public LayerList SetListCheck<TValue>(ICollection<TValue> _list, Func<TValue, string> getText, Action<TValue, ItemGeneral> onClick, Action<List<UIList.ButtonPair>> onValidate)
	{
		list.moldItem = ((Component)moldItemCheck).transform;
		list.callbacks = new UIList.Callback<TValue, ItemGeneral>
		{
			onClick = (TValue a, ItemGeneral b) =>
			{
			},
			onInstantiate = (TValue a, ItemGeneral item) =>
			{
				((Text)item.button1.mainText).text = getText(a);
				item.DisableIcon();
				item.Build();
				((Button)(object)item.button1).SetOnClick(() =>
				{
					onClick(a, item);
					Validate();
				});
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (TValue item in _list)
				{
					list.Add(item);
				}
			}
		};
		list.List();
		Validate();
		RefreshSize();
		UIButton.TryShowTip(((Component)this).transform);
		return this;
		void Validate()
		{
			onValidate(list.buttons);
		}
	}

	public LayerList EnableReroll()
	{
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0038: Expected Obj, but got Unknown
		((Component)(object)buttonReroll).SetActive(enable: true);
		((UnityEventBase)((Button)buttonReroll).onClick).RemoveAllListeners();
		((UnityEvent)((Button)buttonReroll).onClick).AddListener((UnityAction)(() =>
		{
			list.List();
		}));
		((Component)(object)list).RebuildLayout(recursive: true);
		RefreshSize();
		return this;
	}

	public LayerList ManualList(Action<UIList, LayerList> onInit)
	{
		((Component)(object)buttonReroll).SetActive(enable: false);
		list.moldItem = moldItemGeneral;
		onInit(list, this);
		list.List();
		RefreshSize();
		return this;
	}

	public LayerList SetHeader(string lang)
	{
		windows[0].SetCaption(lang.lang());
		return this;
	}

	public LayerList SetNoSound()
	{
		noSound = true;
		return this;
	}

	public void SetHighlightTarget(UIButton _target)
	{
		highlightTarget = _target;
		highlightTarget.DoHighlightTransition();
	}

	private void Update()
	{
		if (Object.op_Implicit((Object)(object)highlightTarget))
		{
			highlightTarget.DoHighlightTransition();
		}
	}

	private void LateUpdate()
	{
		if (Object.op_Implicit((Object)(object)highlightTarget))
		{
			highlightTarget.DoHighlightTransition();
		}
	}

	public override void OnKill()
	{
		if (Object.op_Implicit((Object)(object)highlightTarget))
		{
			ELayer.core.WaitForEndOfFrame(() =>
			{
				if (Object.op_Implicit((Object)(object)highlightTarget))
				{
					if (!InputModuleEX.IsPointerOver((Component)(object)highlightTarget))
					{
						highlightTarget.DoNormalTransition();
					}
					else
					{
						highlightTarget.DoHighlightTransition();
					}
				}
			});
		}
		TooltipManager.Instance.HideTooltips(immediate: true);
		TooltipManager.Instance.disableHide = null;
		EInput.WaitReleaseKey();
	}

	public void Add(string lang, Action<int> action)
	{
		if (!initialized)
		{
			initialized = true;
		}
		customItems.Add(new CustomItem
		{
			lang = lang,
			action = action,
			id = customItems.Count
		});
	}

	public void Show(bool autoClose = true)
	{
		//IL_00ac: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b7: Expected Obj, but got Unknown
		list.callbacks = new UIList.Callback<CustomItem, ItemGeneral>
		{
			onClick = (CustomItem a, ItemGeneral b) =>
			{
				a.action(a.id);
				if (autoClose)
				{
					Close();
				}
			},
			onInstantiate = (CustomItem a, ItemGeneral item) =>
			{
				((Text)item.button1.mainText).text = a.lang.lang();
				item.DisableIcon();
				item.Build();
			},
			onList = (UIList.SortMode m) =>
			{
				foreach (CustomItem customItem in customItems)
				{
					list.Add(customItem);
				}
			}
		};
		((Component)(object)buttonReroll).SetActive(enable: false);
		list.List();
		RefreshSize();
		if (!autoClose)
		{
			windows[0].AddBottomButton("back", Close, setFirst: true);
		}
	}
}
