using System;
using UnityEngine;
using UnityEngine.UI;

public class WidgetMemo : Widget
{
	public class Extra
	{
		public bool autoHide;
	}

	public static WidgetMemo Instance;

	public int id;

	[NonSerialized]
	public float hideTimer;

	public InputField input;

	public Window window;

	public Image bgInput;

	public Text textInput;

	public UIButton buttonClose;

	public UIButton buttonEdit;

	public UIButton buttonAutoHide;

	public CanvasGroup cgText;

	public RectTransform inputRect;

	public Extra extra => config.extra as Extra;

	public override bool AlwaysBottom => true;

	public override Type SetSiblingAfter => typeof(WidgetSideScreen);

	public override object CreateExtra()
	{
		return new Extra();
	}

	public override void OnActivate()
	{
		input.text = ((id == 0) ? EMono.player.memo : EMono.player.memo2);
		((Button)(object)buttonEdit).SetOnClick(() =>
		{
			SE.Tab();
			ToggleInput(!input.isFocused);
		});
		Instance = this;
		buttonAutoHide.icon.SetAlpha(extra.autoHide ? 0.4f : 1f);
		if (extra.autoHide)
		{
			cgText.alpha = 0f;
		}
	}

	public override void OnDeactivate()
	{
		SaveText();
	}

	public void ToggleInput(bool enable)
	{
		((Selectable)input).interactable = enable;
		((Behaviour)bgInput).enabled = enable;
		((Graphic)textInput).raycastTarget = enable;
		((Component)(object)buttonClose).SetActive(enable);
		if (enable)
		{
			((Selectable)input).Select();
		}
	}

	public override void OnUpdateConfig()
	{
		SaveText();
	}

	public void SaveText()
	{
		if (id == 0)
		{
			EMono.player.memo = input.text;
		}
		else
		{
			EMono.player.memo2 = input.text;
		}
	}

	public void ToggleAutoHide()
	{
		SE.Tab();
		extra.autoHide = !extra.autoHide;
		hideTimer = 0f;
		cgText.alpha = 1f;
		buttonAutoHide.icon.SetAlpha(extra.autoHide ? 0.4f : 1f);
	}

	private void Update()
	{
		//IL_0081: Unknown result type (might be due to invalid IL or missing references)
		//IL_0086: Unknown result type (might be due to invalid IL or missing references)
		//IL_008b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0092: Unknown result type (might be due to invalid IL or missing references)
		//IL_0097: Unknown result type (might be due to invalid IL or missing references)
		//IL_009a: Unknown result type (might be due to invalid IL or missing references)
		if (!input.isFocused)
		{
			if (((Selectable)input).interactable && !InputModuleEX.IsPointerChildOf((Component)(object)this))
			{
				ToggleInput(enable: false);
			}
		}
		else if (!((Behaviour)bgInput).enabled)
		{
			ToggleInput(enable: true);
		}
		if (extra.autoHide)
		{
			bool flag = InputModuleEX.IsPointerOver((Component)(object)this) || input.isFocused;
			if (!flag && cgText.alpha != 0f)
			{
				Vector3 val = ((Transform)inputRect).InverseTransformPoint(Input.mousePosition);
				Rect rect = inputRect.rect;
				if (rect.Contains(val))
				{
					flag = true;
				}
			}
			if (flag)
			{
				hideTimer = 0f;
				cgText.alpha = 1f;
				return;
			}
			hideTimer += Core.delta;
			if (hideTimer > 1f)
			{
				cgText.alpha = 0f;
			}
		}
		else
		{
			cgText.alpha = 1f;
			hideTimer = 0f;
		}
	}
}
