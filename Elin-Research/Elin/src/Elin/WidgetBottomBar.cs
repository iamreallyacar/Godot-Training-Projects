using System;
using UnityEngine;
using UnityEngine.UI;

public class WidgetBottomBar : Widget
{
	public class Extra
	{
		public int width;

		public int height;

		public bool subBar;
	}

	public Image imageSubBar;

	public override bool AlwaysBottom => true;

	public override Type SetSiblingAfter => typeof(WidgetSideScreen);

	public Extra extra => config.extra as Extra;

	public override object CreateExtra()
	{
		return new Extra();
	}

	public override void OnActivate()
	{
		Refresh();
		OnChangeResolution();
	}

	public override void OnSetContextMenu(UIContextMenu m)
	{
		_ = config.skin;
		UIContextMenu uIContextMenu = m.AddChild("setting");
		uIContextMenu.AddSlider("width", (float a) => a.ToString() ?? "", extra.width, (float a) =>
		{
			extra.width = (int)a;
			OnChangeResolution();
		}, 10f, 100f, isInt: true);
		uIContextMenu.AddSlider("height", (float a) => a.ToString() ?? "", extra.height, (float a) =>
		{
			extra.height = (int)a;
			OnChangeResolution();
		}, 5f, 300f, isInt: true);
		uIContextMenu.AddToggle("subBar", extra.subBar, (bool a) =>
		{
			extra.subBar = !extra.subBar;
			Refresh();
		});
		SetBaseContextMenu(m);
	}

	public void Refresh()
	{
		((Component)(object)imageSubBar).SetActive(extra.subBar);
	}

	public override void OnChangeResolution()
	{
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		base.OnChangeResolution();
		((Component)(object)this).Rect().sizeDelta = new Vector2(0.01f * (float)Screen.width * (float)extra.width / EMono.core.uiScale + 2f, (float)(extra.height + 10));
	}
}
