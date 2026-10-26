using UnityEngine;
using UnityEngine.UI;

public class WidgetSideScreen : Widget
{
	public class Extra
	{
		public int width;

		public int height;

		public int idImage;

		public int bgColor;

		public bool reverse;

		public bool alignUI;
	}

	public static WidgetSideScreen Instance;

	public Sprite[] sprites;

	public Image imagePic;

	public override bool AlwaysBottom => true;

	public Extra extra => config.extra as Extra;

	public Color bgColor
	{
		get
		{
			//IL_000b: Unknown result type (might be due to invalid IL or missing references)
			//IL_0010: Unknown result type (might be due to invalid IL or missing references)
			return Color32.op_Implicit(IntColor.FromInt(extra.bgColor));
		}
		set
		{
			extra.bgColor = IntColor.ToInt(ref value);
		}
	}

	public override object CreateExtra()
	{
		return new Extra();
	}

	public override void OnActivate()
	{
		Layer.blurStopInstance = ((Component)this).transform;
		Refresh();
		OnChangeResolution();
		Instance = this;
	}

	public override void OnSetContextMenu(UIContextMenu m)
	{
		_ = config.skin;
		UIContextMenu uIContextMenu = m.AddChild("setting");
		uIContextMenu.AddToggle("alignUI", extra.alignUI, (bool a) =>
		{
			extra.alignUI = !extra.alignUI;
			OnChangeResolution();
		});
		uIContextMenu.AddToggle("reverse", extra.reverse, (bool a) =>
		{
			extra.reverse = !extra.reverse;
			OnChangeResolution();
		});
		uIContextMenu.AddSlider("width", (float a) => a.ToString() ?? "", extra.width, (float a) =>
		{
			extra.width = (int)a;
			OnChangeResolution();
		}, 10f, 50f, isInt: true);
		uIContextMenu.AddButton("colorBG", () =>
		{
			//IL_000b: Unknown result type (might be due to invalid IL or missing references)
			//IL_0010: Unknown result type (might be due to invalid IL or missing references)
			EMono.ui.AddLayer<LayerColorPicker>().SetColor(bgColor, Color.white, (PickerState state, Color _c) =>
			{
				//IL_0001: Unknown result type (might be due to invalid IL or missing references)
				bgColor = _c;
				OnChangeResolution();
			});
		});
		SetBaseContextMenu(m);
	}

	public void Refresh()
	{
		//IL_0073: Unknown result type (might be due to invalid IL or missing references)
		//IL_0038: Unknown result type (might be due to invalid IL or missing references)
		EMono.scene.cam.rect = (extra.reverse ? new Rect(0.01f * (float)extra.width, 0f, 1f + 0.01f * (float)extra.width, 1f) : new Rect(-0.01f * (float)extra.width, 0f, 1f, 1f));
	}

	public override void OnChangeResolution()
	{
		//IL_0053: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d8: Unknown result type (might be due to invalid IL or missing references)
		//IL_0086: Unknown result type (might be due to invalid IL or missing references)
		//IL_009b: Unknown result type (might be due to invalid IL or missing references)
		//IL_01df: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f3: Unknown result type (might be due to invalid IL or missing references)
		//IL_017d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0193: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c4: Unknown result type (might be due to invalid IL or missing references)
		//IL_011c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0131: Unknown result type (might be due to invalid IL or missing references)
		//IL_0146: Unknown result type (might be due to invalid IL or missing references)
		//IL_0156: Unknown result type (might be due to invalid IL or missing references)
		//IL_0162: Unknown result type (might be due to invalid IL or missing references)
		base.OnChangeResolution();
		RectTransform val = ((Component)(object)this).Rect();
		float num = 0.01f * (float)Screen.width * (float)extra.width / EMono.core.uiScale + 50f;
		float num2 = (float)Screen.height / EMono.core.uiScale + 50f;
		val.sizeDelta = new Vector2(num, num2);
		if (extra.reverse)
		{
			val.SetAnchor(0f, 0.5f, 0f, 0.5f);
			val.anchoredPosition = new Vector2(val.sizeDelta.x * 0.5f, 0f);
		}
		else
		{
			val.SetAnchor(1f, 0.5f, 1f, 0.5f);
			val.anchoredPosition = new Vector2(val.sizeDelta.x * -0.5f, 0f);
		}
		Refresh();
		((Component)(object)imagePic).SetActive(enable: false);
		if (extra.alignUI)
		{
			if (extra.reverse)
			{
				EMono.ui.rectLayers.anchoredPosition = new Vector2(val.sizeDelta.x / 2f, 0f);
				EMono.ui.rectLayers.sizeDelta = new Vector2(0f - val.sizeDelta.x, 0f);
				SlideMiniGame(val.sizeDelta.x);
			}
			else
			{
				EMono.ui.rectLayers.anchoredPosition = new Vector2((0f - val.sizeDelta.x) / 2f, 0f);
				EMono.ui.rectLayers.sizeDelta = new Vector2(0f - val.sizeDelta.x, 0f);
				SlideMiniGame(0f - val.sizeDelta.x);
			}
		}
		else
		{
			EMono.ui.rectLayers.anchoredPosition = Vector2.zero;
			EMono.ui.rectLayers.sizeDelta = Vector2.zero;
			SlideMiniGame(0f);
		}
	}

	public void SlideMiniGame(float w)
	{
		if (Object.op_Implicit((Object)(object)LayerMiniGame.Instance))
		{
			LayerMiniGame.Instance.mini.SlidePosition(w * EMono.core.uiScale);
		}
	}

	private void OnEnable()
	{
		OnChangeResolution();
	}

	private void OnDisable()
	{
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0032: Unknown result type (might be due to invalid IL or missing references)
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		EMono.scene.cam.rect = new Rect(0f, 0f, 1f, 1f);
		EMono.ui.rectLayers.anchoredPosition = Vector2.zero;
		EMono.ui.rectLayers.sizeDelta = Vector2.zero;
		SlideMiniGame(0f);
	}
}
