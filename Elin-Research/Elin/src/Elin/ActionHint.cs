using System;
using UnityEngine;
using UnityEngine.UI;

public class ActionHint : EMono
{
	public Transform extra;

	public LayoutGroup layoutDynamic;

	public UIText textTitle;

	public UIText textDetail;

	public UIButton buttonPick;

	public UIButton buttonSavePartialMap;

	public UIButton buttonDeletePartialMap;

	public UISelectableGroup groupRadio;

	public UISelectableGroup groupToggle;

	public Anime animePop;

	public Image iconNerun;

	public CanvasGroup cg;

	[NonSerialized]
	public bool dynamic;

	private UIButton moldDynamic;

	private Vector3 oriPos;

	private string lastText;

	public ActionMode mode => EMono.scene.actionMode;

	private BaseTileSelector ts => EMono.screen.tileSelector;

	private void Awake()
	{
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		moldDynamic = ((Component)(object)layoutDynamic).CreateMold<UIButton>((string)null);
		oriPos = Vector2.op_Implicit(((Component)(object)this).Rect().anchoredPosition);
	}

	public void Refresh()
	{
		if (mode == null)
		{
			return;
		}
		bool flag = EMono.core.IsGameStarted && mode.ShowActionHint;
		((Component)this).gameObject.SetActive(flag);
		if (!flag)
		{
			return;
		}
		((Component)(object)extra).SetActive(enable: true);
		bool digRamp = mode == ActionMode.Dig && ActionMode.Dig.mode == TaskDig.Mode.Ramp;
		bool mineRamp = mode == ActionMode.Mine && ActionMode.Mine.mode == TaskMine.Mode.Ramp;
		((Component)(object)groupRadio).SetActive(digRamp | mineRamp);
		if (digRamp | mineRamp)
		{
			groupRadio.Init(0, (int a) =>
			{
				if (digRamp)
				{
					if (a == 0)
					{
						ActionMode.Dig.ramp = 3;
					}
					if (a == 1)
					{
						ActionMode.Dig.ramp = 4;
					}
					if (a == 2)
					{
						ActionMode.Dig.ramp = 5;
					}
					ActionMode.Dig.OnCreateMold();
				}
				if (mineRamp)
				{
					if (a == 0)
					{
						ActionMode.Mine.ramp = 3;
					}
					if (a == 1)
					{
						ActionMode.Mine.ramp = 4;
					}
					if (a == 2)
					{
						ActionMode.Mine.ramp = 5;
					}
					ActionMode.Mine.OnCreateMold();
				}
			});
			groupRadio.ToggleInteractable(enable: true);
		}
		dynamic = false;
		((Component)(object)layoutDynamic).DestroyChildren();
		((Component)(object)groupToggle).SetActive(dynamic);
		UpdateText();
	}

	public void AddToggle(string lang, bool on, Action<bool> action)
	{
		UIButton uIButton = Util.Instantiate<UIButton>(moldDynamic, (Component)(object)layoutDynamic);
		uIButton.mainText.SetText(lang.lang());
		uIButton.SetToggle(on, action);
		dynamic = true;
	}

	public void UpdateText()
	{
		string hintText = mode.GetHintText();
		((Component)this).gameObject.SetActive(EMono.scene.actionMode.ShowActionHint && !hintText.IsEmpty());
		SetText(hintText);
		((Component)(object)buttonPick).SetActive(mode == ActionMode.Inspect && ActionMode.Inspect.CanPutAway());
		((Button)(object)buttonPick).SetOnClick(() =>
		{
			ActionMode.Inspect.TryPutAway();
		});
	}

	public void Show(string lang, bool icon = true)
	{
		string text = lang.lang();
		bool anime = text != lastText || !((Component)this).gameObject.activeSelf;
		lastText = text;
		((Component)(object)iconNerun).SetActive(enable: false);
		((Component)this).gameObject.SetActive(true);
		((Component)(object)buttonPick).SetActive(enable: false);
		((Component)(object)extra).SetActive(enable: false);
		SetText(text, anime);
	}

	public void SetText(string s, bool anime = false)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		((Component)(object)this).Rect().anchoredPosition = Vector2.op_Implicit(oriPos);
		textTitle.SetText(s);
		((Component)(object)this).RebuildLayout();
		if (anime)
		{
			animePop.Play(((Component)this).transform);
		}
	}
}
