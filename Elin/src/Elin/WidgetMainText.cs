using System;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class WidgetMainText : Widget
{
	public class Extra
	{
		public int maxLine;

		public int bg;

		public int width;

		public bool fadeLines;
	}

	public static WidgetMainText Instance;

	public static MsgBox boxBk;

	public static bool ignoreStack;

	public MsgBox box;

	private UIItem currentItem;

	public UIItem moldLine;

	public int visibleLines;

	public Transform layout;

	public Sprite spriteElin;

	public Sprite spriteDestroy;

	public Sprite spriteEther;

	[NonSerialized]
	public bool newLine = true;

	public Extra extra => config.extra as Extra;

	public override bool ShowStyleMenu => false;

	public override bool AlwaysTop => true;

	public override object CreateExtra()
	{
		return new Extra();
	}

	public override void OnActivate()
	{
		//IL_00bc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d8: Unknown result type (might be due to invalid IL or missing references)
		//IL_010e: Unknown result type (might be due to invalid IL or missing references)
		bool flag = true;
		if (Object.op_Implicit((Object)(object)boxBk))
		{
			Object.DestroyImmediate((Object)(object)((Component)box).gameObject);
			box = boxBk;
			((Component)boxBk).transform.SetParent(((Component)this).transform, false);
			((Component)boxBk).GetComponentInChildren<UIDragPanel>(true).SetTarget(((Component)(object)this).Rect());
			boxBk = null;
			flag = false;
		}
		dragPanel = box.dragPanel;
		imageBG = box.imageBg;
		Instance = this;
		box.maxBlock = extra.maxLine;
		box.fadeLines = extra.fadeLines;
		Color bgColor = config.skin.bgColor;
		if (bgColor.Equals(new Color(0f, 0f, 0f, 0f)))
		{
			config.skin.bgColor = EMono.core.refs.bg_msg[extra.bg].color;
		}
		RefreshBG();
		OnChangeResolution();
		box.Init();
		if (flag)
		{
			Append("welcome_intro".langGame(EMono.core.version.GetText()));
			Append(spriteElin);
			NewLine();
			Append("welcome".langGame(((object)EInput.keys.report.key/*cast due to constrained. prefix*/).ToString() ?? ""));
			NewLine();
		}
		_Refresh();
	}

	public void RefreshBG()
	{
		//IL_0030: Unknown result type (might be due to invalid IL or missing references)
		box.SetBG(EMono.core.refs.bg_msg[extra.bg], config.skin.bgColor);
	}

	public void Append(string s, Point pos = null)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		Append(s, Msg.colors.Default, pos);
	}

	public void Append(string s, Color col, Point pos = null)
	{
		//IL_004c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0056: Expected Obj, but got Unknown
		//IL_018f: Unknown result type (might be due to invalid IL or missing references)
		if (s.IsEmpty() || s == " ")
		{
			return;
		}
		if (pos != null)
		{
			((UnityEvent)((Button)box.Load("MsgFocus").button1).onClick).AddListener((UnityAction)(() =>
			{
				EMono.screen.Focus(pos);
			}));
		}
		if (s.StartsWith("*"))
		{
			s = " " + s;
		}
		if (Lang.setting.useSpace)
		{
			s += " ";
			if (s[0] == ' ')
			{
				s = s.TrimStart(' ');
			}
		}
		else if (s.EndsWith("*"))
		{
			s += " ";
		}
		if ((Object)(object)MsgBlock.lastBlock != (Object)null && MsgBlock.lastText == s && !ignoreStack)
		{
			MsgBlock lastBlock = MsgBlock.lastBlock;
			if ((Object)(object)lastBlock.txt != (Object)null)
			{
				UIText txt = lastBlock.txt;
				lastBlock.repeat++;
				string text = ((Text)txt).text;
				if (text.EndsWith(")  ") && text.Contains("(x"))
				{
					text = text.Substring(0, text.IndexOf("(x"));
				}
				((Text)txt).text = text + "(x" + (lastBlock.repeat + 1) + ")  ";
				if (lastBlock.repeat == 1)
				{
					((Component)(object)txt).RebuildLayout();
					((Component)(object)box).RebuildLayout(recursive: true);
				}
				return;
			}
		}
		box.Append(s, col);
		_Refresh();
	}

	public void Append(Sprite sprite)
	{
		box.Append(sprite);
		_Refresh();
	}

	public static void HideLog()
	{
		if (Object.op_Implicit((Object)(object)Instance) && Instance.box.isShowingLog)
		{
			Instance._ToggleLog();
		}
	}

	public static void ToggleLog()
	{
		if (!Object.op_Implicit((Object)(object)Instance))
		{
			EMono.ui.widgets.Activate("MainText");
		}
		Instance._ToggleLog();
		SE.ClickGeneral();
	}

	public void _ToggleLog()
	{
		box.ToggleLog();
		_Refresh();
		if (box.isShowingLog)
		{
			if (Object.op_Implicit((Object)(object)WidgetFeed.Instance))
			{
				WidgetFeed.Instance.pop.KillAll();
			}
			((Component)(object)box).RebuildLayout(recursive: true);
		}
	}

	public void NewLine()
	{
		box.MarkNewBlock();
	}

	public static void Refresh()
	{
		if (Object.op_Implicit((Object)(object)Instance))
		{
			Instance._Refresh();
		}
	}

	private void _Refresh()
	{
		((Component)(object)box).SetActive(box.isShowingLog || !WidgetFeed.Intercept, (bool enabled) =>
		{
			if (enabled)
			{
				((Component)(object)box).RebuildLayout(recursive: true);
			}
		});
	}

	public override void OnSetContextMenu(UIContextMenu m)
	{
		SkinConfig cfg = config.skin;
		UIContextMenu uIContextMenu = m.AddChild("setting");
		uIContextMenu.AddSlider("msgLines", (float n) => n.ToString() ?? "", box.maxBlock, (float a) =>
		{
			box.maxBlock = (int)a;
			extra.maxLine = (int)a;
		}, 2f, 10f, isInt: true, hideOther: false);
		uIContextMenu.AddSlider("width", (float a) => a.ToString() ?? "", extra.width, (float a) =>
		{
			extra.width = (int)a;
			OnChangeResolution();
		}, 30f, 100f, isInt: true);
		UIContextMenu uIContextMenu2 = m.AddChild("style");
		uIContextMenu2.AddToggle("fadeLines", extra.fadeLines, (bool a) =>
		{
			extra.fadeLines = (box.fadeLines = a);
			box.RefreshAlpha();
		});
		uIContextMenu2.AddSlider("changeBG", (float n) => n + "/" + (EMono.core.refs.bg_msg.Count - 1), extra.bg, (float a) =>
		{
			//IL_003c: Unknown result type (might be due to invalid IL or missing references)
			extra.bg = (int)a;
			cfg.bgColor = EMono.core.refs.bg_msg[extra.bg].color;
			RefreshBG();
		}, 0f, EMono.core.refs.bg_msg.Count - 1, isInt: true);
		uIContextMenu2.AddButton("colorBG", () =>
		{
			//IL_0010: Unknown result type (might be due to invalid IL or missing references)
			//IL_0049: Unknown result type (might be due to invalid IL or missing references)
			EMono.ui.AddLayer<LayerColorPicker>().SetColor(cfg.bgColor, EMono.ui.skins.skinSets[cfg.id].bgs[cfg.bg].color, (PickerState state, Color _c) =>
			{
				//IL_0006: Unknown result type (might be due to invalid IL or missing references)
				cfg.bgColor = _c;
				RefreshBG();
			});
		});
		SetBaseContextMenu(m);
	}

	public override void OnChangeResolution()
	{
		//IL_0028: Unknown result type (might be due to invalid IL or missing references)
		//IL_0032: Unknown result type (might be due to invalid IL or missing references)
		base.OnChangeResolution();
		RectTransform val = ((Component)(object)this).Rect();
		val.sizeDelta = new Vector2(0.01f * (float)Screen.width * (float)extra.width, val.sizeDelta.y);
	}
}
