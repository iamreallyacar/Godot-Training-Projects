using System;
using System.Collections.Generic;
using Newtonsoft.Json;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class WidgetInspector : Widget
{
	public class Extra
	{
		[JsonProperty]
		public bool moveToMouse;
	}

	public static WidgetInspector Instance;

	public static object target;

	public LayoutGroup layoutButton;

	public LayoutGroup layoutLog;

	public UIText textTitle;

	public Image iconCard;

	public Image iconArea;

	public int maxLog;

	public int index;

	public Vector3 posFix;

	public List<object> list;

	public Sprite spriteArea;

	public bool selected;

	private List<UIText> texts = new List<UIText>();

	private UIButton moldButton;

	private UIText moldText;

	private static PointTarget mouseTarget => EMono.scene.mouseTarget;

	public Extra extra => config.extra as Extra;

	public override object CreateExtra()
	{
		return new Extra();
	}

	public static void OnClickPoint()
	{
	}

	public static void Show()
	{
	}

	public static void Hide()
	{
		if (Object.op_Implicit((Object)(object)Instance))
		{
			Instance.Close();
		}
	}

	public override void OnActivate()
	{
		Instance = this;
		moldButton = ((Component)(object)layoutButton).CreateMold<UIButton>((string)null);
		moldText = ((Component)(object)layoutLog).CreateMold<UIText>((string)null);
	}

	public override void OnDeactivate()
	{
		target = null;
	}

	public void OnUpdateInput()
	{
		if (!selected)
		{
			if (mouseTarget.hasValidTarget)
			{
				_Show();
			}
			else if (target != null)
			{
				target = null;
				((Component)this).gameObject.SetActive(false);
			}
		}
	}

	public void _Show()
	{
		//IL_001f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0025: Unknown result type (might be due to invalid IL or missing references)
		//IL_002a: Unknown result type (might be due to invalid IL or missing references)
		((Component)this).gameObject.SetActive(true);
		if (extra.moveToMouse)
		{
			((Component)this).transform.position = Input.mousePosition + posFix;
			ClampToScreen();
		}
		EMono.Sound.Play("pop_inspector");
		SwitchPage(0);
	}

	public void SwitchPage(int _index)
	{
		//IL_012d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0174: Unknown result type (might be due to invalid IL or missing references)
		//IL_017a: Unknown result type (might be due to invalid IL or missing references)
		index = _index;
		target = list[index];
		string text = "";
		((Component)(object)layoutButton).DestroyChildren();
		((Component)(object)layoutLog).DestroyChildren();
		texts.Clear();
		if (target is Chara)
		{
			Chara c = target as Chara;
			text = c.Name;
			c.SetImage(iconCard);
			if (c.IsHomeMember())
			{
				AddButton("detail", () =>
				{
					EMono.ui.AddLayer<LayerChara>().SetChara(c);
				});
			}
		}
		else if (target is Thing)
		{
			Thing t = target as Thing;
			text = t.Name;
			t.SetImage(iconCard);
			AddButton("detail", () =>
			{
				EMono.ui.AddLayer<LayerInfo>().Set(t);
			});
		}
		else
		{
			text = (target as Area).Name;
		}
		((Graphic)iconCard).rectTransform.pivot = new Vector2(1f, 0f);
		((Component)(object)iconCard).SetActive(target is Card);
		((Component)(object)iconArea).SetActive(target is Area);
		AddLog(target.ToString());
		textTitle.SetText(text);
		Refresh();
		((Component)(object)this).RebuildLayout(recursive: true);
	}

	public void Refresh()
	{
		if (target is Chara)
		{
			_ = target;
		}
	}

	public void AddLog(string text, Color c = default(Color))
	{
		UIText uIText = Util.Instantiate<UIText>(moldText, (Component)(object)layoutLog);
		texts.Add(uIText);
		uIText.SetText(text);
		if (texts.Count > maxLog)
		{
			Object.DestroyImmediate((Object)(object)((Component)texts[0]).gameObject);
			texts.Remove(texts[0]);
		}
	}

	public void AddButton(string id = "test", Action action = null)
	{
		//IL_006f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0079: Expected Obj, but got Unknown
		UIButton uIButton = Util.Instantiate<UIButton>(moldButton, (Component)(object)layoutButton);
		uIButton.icon.sprite = SpriteSheet.Get("icon_" + id) ?? uIButton.icon.sprite;
		uIButton.mainText.SetText(id.lang());
		if (action != null)
		{
			((UnityEvent)((Button)uIButton).onClick).AddListener((UnityAction)(() =>
			{
				action();
			}));
		}
	}

	public override void OnSetContextMenu(UIContextMenu m)
	{
		m.AddChild("setting").AddToggle("moveToMouse", extra.moveToMouse, (bool a) =>
		{
			extra.moveToMouse = a;
		});
		m.AddChild("style").AddSlider("toggleButtonBG", (float a) => a.ToString() ?? "", config.skin.button, (float a) =>
		{
			config.skin.button = (int)a;
			ApplySkin();
		}, 0f, config.skin.Skin.buttons.Count - 1, isInt: true);
		SetBaseContextMenu(m);
	}
}
