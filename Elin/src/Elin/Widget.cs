using System;
using Newtonsoft.Json;
using UnityEngine;
using UnityEngine.UI;

public class Widget : EMono, IChangeResolution, ISkinRoot
{
	[Serializable]
	public class Meta
	{
		public string id;

		public bool enabled;

		public bool locked;

		public bool debugOnly;

		public bool system;

		public WidgetType type;

		public GameMode mode;

		public override string ToString()
		{
			return id;
		}
	}

	public enum WidgetType
	{
		Default,
		ZoomMenu
	}

	public class Config
	{
		public State state;

		public RectPosition anchor;

		public RectPosition userAnchor;

		public RectPosition pivot = RectPosition.Center;

		public string id;

		public string titleLang;

		public float x;

		public float y;

		public bool locked;

		public bool RC;

		public object extra;

		public SkinConfig skin = new SkinConfig();

		[JsonIgnore]
		public bool valid;

		[JsonIgnore]
		public bool annoyPlayer;

		[JsonIgnore]
		public Meta meta;

		[JsonIgnore]
		public GameMode mode => meta.mode;

		[JsonIgnore]
		public bool IsSealed
		{
			get
			{
				if (IsSystem)
				{
					return !EMono.core.config.test.unsealWidgets;
				}
				return false;
			}
		}

		[JsonIgnore]
		public bool IsSystem
		{
			get
			{
				if (!meta.system)
				{
					return annoyPlayer;
				}
				return true;
			}
		}

		public bool IsInRightMode()
		{
			ActionMode actionMode = EMono.scene.actionMode;
			if (actionMode.ShowBuildWidgets)
			{
				return mode.HasFlag(GameMode.Build);
			}
			if (actionMode == ActionMode.NoMap || actionMode == ActionMode.NewZone || actionMode == ActionMode.ViewMap)
			{
				return mode.HasFlag(GameMode.NoMap);
			}
			if (actionMode == ActionMode.Bird)
			{
				return mode.HasFlag(GameMode.Bird);
			}
			if (ActionMode.DefaultMode == ActionMode.Sim)
			{
				return mode.HasFlag(GameMode.Sim);
			}
			if (ActionMode.DefaultMode == ActionMode.EloMap)
			{
				return mode.HasFlag(GameMode.EloMap);
			}
			if (ActionMode.IsAdv || ActionMode.DefaultMode == ActionMode.View)
			{
				if (actionMode == ActionMode.Region && !mode.HasFlag(GameMode.EloMap))
				{
					return false;
				}
				if (!ActionMode.Adv.zoomOut && meta.type == WidgetType.ZoomMenu)
				{
					return false;
				}
				return mode.HasFlag(GameMode.Adv);
			}
			return false;
		}
	}

	public enum State
	{
		Active,
		Inactive
	}

	private string _ID;

	private Config _config;

	public Image imageBG;

	public SoundData soundActivate;

	public UIDragPanel dragPanel;

	private RectTransform _rect;

	public RectTransform tipPivotLeft;

	public RectTransform tipPivotRight;

	private SkinRoot _skinRoot;

	protected bool flip;

	private GameObject goCover;

	public string ID
	{
		get
		{
			if (_ID == null)
			{
				return _ID = ((Object)this).name.Replace("Widget", "").Replace("(Clone)", "");
			}
			return _ID;
		}
	}

	public Config config => _config ?? (_config = EMono.player.widgets.dict[ID]);

	public SkinRoot skinRoot => _skinRoot ?? (_skinRoot = ((Component)this).GetComponent<SkinRoot>());

	public bool IsSealed
	{
		get
		{
			if (config.meta.system)
			{
				return !EMono.core.config.test.unsealWidgets;
			}
			return false;
		}
	}

	public virtual bool ShowStyleMenu => true;

	public virtual bool AlwaysTop => false;

	public virtual bool IsStaticPosition => false;

	public virtual bool AlwaysBottom => false;

	public virtual Type SetSiblingAfter => null;

	public virtual bool ShowInBuildMode => config.mode.HasFlag(GameMode.Build);

	public virtual bool RightClickToClose => config.RC;

	public virtual bool AllowRightClickToClose => false;

	public void Test()
	{
	}

	public bool IsInRightMode()
	{
		if (EMono.scene.actionMode.ShowBuildWidgets && ShowInBuildMode)
		{
			return true;
		}
		return config.IsInRightMode();
	}

	public void Activate()
	{
		//IL_00d8: Unknown result type (might be due to invalid IL or missing references)
		//IL_0121: Unknown result type (might be due to invalid IL or missing references)
		_rect = ((Component)(object)this).Rect();
		config.state = State.Active;
		if (config.extra == null)
		{
			config.extra = CreateExtra();
		}
		if (!Object.op_Implicit((Object)(object)dragPanel))
		{
			dragPanel = ((Component)this).GetComponentInChildren<UIDragPanel>();
		}
		if (IsStaticPosition)
		{
			dragPanel.enable = false;
		}
		else
		{
			dragPanel.autoAnchor = config.userAnchor == RectPosition.Auto;
			if (config.userAnchor != RectPosition.Auto)
			{
				_rect.SetAnchor(config.userAnchor);
			}
			else
			{
				_rect.SetAnchor(config.anchor);
			}
			_rect.anchoredPosition = new Vector2(config.x, config.y);
			dragPanel.onDrag = OnChangePosition;
		}
		SetPivot(config.pivot);
		OnActivate();
		if ((Object)(object)this == (Object)null)
		{
			return;
		}
		flip = ((Transform)_rect).position.x > (float)Screen.width * 0.5f;
		OnFlip();
		OnChangePosition();
		ClampToScreen();
		foreach (SkinDeco deco in config.skin.decos)
		{
			InstantiateDeco(deco);
		}
		RefreshOrder();
	}

	public void RefreshOrder()
	{
		if (!AlwaysBottom)
		{
			return;
		}
		Type setSiblingAfter = SetSiblingAfter;
		bool flag = false;
		if (setSiblingAfter != null)
		{
			foreach (Widget item in EMono.ui.widgets.list)
			{
				if (((object)item).GetType() == setSiblingAfter)
				{
					((Component)this).transform.SetSiblingIndex(((Component)item).transform.GetSiblingIndex() + 1);
					flag = true;
					break;
				}
			}
		}
		if (!flag)
		{
			((Component)this).transform.SetAsFirstSibling();
		}
	}

	public virtual void OnActivate()
	{
	}

	public virtual object CreateExtra()
	{
		return null;
	}

	public void Deactivate()
	{
		OnDeactivate();
		config.state = State.Inactive;
		UpdateConfig();
		Object.DestroyImmediate((Object)(object)((Component)this).gameObject);
	}

	public virtual void OnDeactivate()
	{
	}

	public void Close()
	{
		EMono.ui.widgets.DeactivateWidget(this);
	}

	public void Reactivate()
	{
		EMono.ui.widgets.DeactivateWidget(this);
		EMono.ui.widgets.ActivateWidget(config);
	}

	public virtual void OnManagerActivate()
	{
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0068: Unknown result type (might be due to invalid IL or missing references)
		//IL_0074: Unknown result type (might be due to invalid IL or missing references)
		//IL_0080: Unknown result type (might be due to invalid IL or missing references)
		//IL_008c: Unknown result type (might be due to invalid IL or missing references)
		if (!((Object)(object)this == (Object)null) && Object.op_Implicit((Object)(object)this))
		{
			goCover = ((Component)Util.Instantiate("UI/Widget/CoverWidget", (Component)(object)((Component)this).transform)).gameObject;
			RectTransform val = ((Component)(object)goCover.transform).Rect();
			RectTransform val2 = ((Component)(object)dragPanel).Rect();
			if (Object.op_Implicit((Object)(object)val) && Object.op_Implicit((Object)(object)val2))
			{
				val.pivot = val2.pivot;
				val.anchorMin = val2.anchorMin;
				val.anchorMax = val2.anchorMax;
				val.anchoredPosition = val2.anchoredPosition;
				val.sizeDelta = val2.sizeDelta;
			}
			UIDragPanel componentInChildren = goCover.GetComponentInChildren<UIDragPanel>();
			componentInChildren.autoAnchor = config.userAnchor == RectPosition.Auto;
			componentInChildren.onDrag = OnChangePosition;
			componentInChildren.container = dragPanel.container;
			componentInChildren.target = dragPanel.target;
			componentInChildren.bound = dragPanel.bound;
			if (this is WidgetSideScreen)
			{
				componentInChildren.enable = false;
			}
			goCover.GetComponentInChildren<UIText>().SetText(("Widget" + ID).lang());
		}
	}

	public virtual void OnManagerDeactivate()
	{
		Object.DestroyImmediate((Object)(object)goCover);
	}

	public void SetAnchor(RectPosition p)
	{
		config.userAnchor = p;
		dragPanel.autoAnchor = p == RectPosition.Auto;
		_rect.SetAnchor(p);
	}

	public TextAnchor RectPositionToTextAnchor(RectPosition p)
	{
		return p switch
		{
			RectPosition.TopCenter => (TextAnchor)1, 
			RectPosition.BottomCenter => (TextAnchor)7, 
			RectPosition.TopLEFT => (TextAnchor)0, 
			RectPosition.BottomLEFT => (TextAnchor)6, 
			RectPosition.TopRIGHT => (TextAnchor)2, 
			RectPosition.BottomRIGHT => (TextAnchor)8, 
			RectPosition.Left => (TextAnchor)3, 
			RectPosition.Right => (TextAnchor)5, 
			_ => (TextAnchor)4, 
		};
	}

	public void SetPivot(RectPosition p)
	{
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_008f: Unknown result type (might be due to invalid IL or missing references)
		//IL_005b: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ee: Unknown result type (might be due to invalid IL or missing references)
		//IL_011c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0105: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a9: Unknown result type (might be due to invalid IL or missing references)
		//IL_0075: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_012c: Unknown result type (might be due to invalid IL or missing references)
		config.pivot = p;
		RectTransform val = ((Component)(object)this).Rect();
		Vector3 position = ((Component)this).transform.position;
		switch (p)
		{
		case RectPosition.TopCenter:
			val.pivot = new Vector2(0.5f, 1f);
			break;
		case RectPosition.BottomCenter:
			val.pivot = new Vector2(0.5f, 0f);
			break;
		case RectPosition.TopLEFT:
			val.pivot = new Vector2(0f, 1f);
			break;
		case RectPosition.BottomLEFT:
			val.pivot = new Vector2(0f, 0f);
			break;
		case RectPosition.TopRIGHT:
			val.pivot = new Vector2(1f, 1f);
			break;
		case RectPosition.BottomRIGHT:
			val.pivot = new Vector2(1f, 0f);
			break;
		case RectPosition.Left:
			val.pivot = new Vector2(0f, 0.5f);
			break;
		case RectPosition.Right:
			val.pivot = new Vector2(1f, 0.5f);
			break;
		default:
			val.pivot = new Vector2(0.5f, 0.5f);
			break;
		}
		((Component)this).transform.position = position;
		OnChangePivot();
		ClampToScreen();
	}

	public virtual void OnChangePivot()
	{
	}

	public void UpdateConfig()
	{
		//IL_0022: Unknown result type (might be due to invalid IL or missing references)
		//IL_003d: Unknown result type (might be due to invalid IL or missing references)
		config.anchor = _rect.GetAnchor();
		config.x = _rect.anchoredPosition.x;
		config.y = _rect.anchoredPosition.y;
		OnUpdateConfig();
	}

	public virtual void OnUpdateConfig()
	{
	}

	protected void ClampToScreenEnsured(Component c, Vector2 anchoredPos)
	{
		//IL_0008: Unknown result type (might be due to invalid IL or missing references)
		//IL_0028: Unknown result type (might be due to invalid IL or missing references)
		RectTransform val = c.Rect();
		val.anchoredPosition = anchoredPos;
		((Component)(object)val).RebuildLayout();
		val.ForceUpdateRectTransforms();
		ClampToScreen(val);
		val.anchoredPosition = anchoredPos;
		((Component)(object)val).RebuildLayout();
		val.ForceUpdateRectTransforms();
		ClampToScreen(val);
	}

	public void ClampToScreen()
	{
		ClampToScreen(((Component)(object)this).Rect());
	}

	protected void ClampToScreen(RectTransform rect, float margin = 10f)
	{
		//IL_0017: Unknown result type (might be due to invalid IL or missing references)
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		//IL_0036: Unknown result type (might be due to invalid IL or missing references)
		//IL_003b: Unknown result type (might be due to invalid IL or missing references)
		//IL_003d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0042: Unknown result type (might be due to invalid IL or missing references)
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0050: Unknown result type (might be due to invalid IL or missing references)
		//IL_0055: Unknown result type (might be due to invalid IL or missing references)
		//IL_0057: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0060: Unknown result type (might be due to invalid IL or missing references)
		//IL_0065: Unknown result type (might be due to invalid IL or missing references)
		//IL_006a: Unknown result type (might be due to invalid IL or missing references)
		//IL_006f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0072: Unknown result type (might be due to invalid IL or missing references)
		//IL_0078: Unknown result type (might be due to invalid IL or missing references)
		//IL_0084: Unknown result type (might be due to invalid IL or missing references)
		//IL_009c: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ae: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c5: Unknown result type (might be due to invalid IL or missing references)
		if (!IsStaticPosition && config.userAnchor == RectPosition.Auto)
		{
			Vector3 position = ((Transform)rect).position;
			Vector2 val = new Vector2(margin, margin);
			Vector2 val2 = new Vector2((float)Screen.width - margin, (float)Screen.height - margin);
			Rect rect2 = rect.rect;
			Vector3 val3 = Vector2.op_Implicit(val - rect2.min);
			rect2 = rect.rect;
			Vector3 val4 = Vector2.op_Implicit(val2 - rect2.max);
			position.x = Mathf.Clamp(position.x, val3.x - 20f, val4.x + 20f);
			position.y = Mathf.Clamp(position.y, val3.y - 20f, val4.y + 20f);
			((Transform)rect).position = position;
		}
	}

	public virtual void OnChangeResolution()
	{
		ClampToScreen(((Component)(object)this).Rect());
	}

	public void OnChangePosition()
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		bool flag = ((Transform)((Component)(object)this).Rect()).position.x > (float)Screen.width * 0.5f;
		if (flip != flag)
		{
			flip = flag;
			OnFlip();
		}
		RefreshTipPivotPosition();
	}

	public virtual void OnChangeActionMode()
	{
		((Component)(object)this).SetActive(IsInRightMode());
	}

	public virtual void OnFlip()
	{
	}

	public bool IsAlignTop()
	{
		RectPosition anchor = ((Component)(object)this).Rect().GetAnchor();
		if (anchor != RectPosition.TopCenter && anchor != RectPosition.TopLEFT)
		{
			return anchor == RectPosition.TopRIGHT;
		}
		return true;
	}

	public Layer AddLayer(Layer l, Transform trans)
	{
		//IL_004c: Unknown result type (might be due to invalid IL or missing references)
		//IL_00aa: Unknown result type (might be due to invalid IL or missing references)
		l.OnBeforeAddLayer();
		((Component)l).gameObject.SetActive(true);
		((Component)l).transform.SetParent(trans, false);
		l.Init();
		l.OnAfterAddLayer();
		Window window = l.windows[0];
		RectTransform val = ((Component)(object)l).Rect();
		RectTransform val2 = ((Component)(object)window).Rect();
		val.sizeDelta = ((Component)(object)window).Rect().sizeDelta;
		val.SetPivot(0.5f, 0.5f);
		val.SetAnchor(0.5f, 0.5f, 0.5f, 0.5f);
		val2.SetPivot(0.5f, 0.5f);
		val2.SetAnchor(0.5f, 0.5f, 0.5f, 0.5f);
		val2.anchoredPosition = Vector2.zero;
		window.setting.allowMove = (window.setting.allowResize = false);
		window.setting.saveWindow = false;
		((Component)(object)window.bgCollider).SetActive(enable: false);
		return l;
	}

	public void RefreshTipPivotPosition()
	{
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		bool flag = (float)(Screen.width / 2 - 40) > ((Component)this).transform.position.x;
		if (Object.op_Implicit((Object)(object)tipPivotLeft))
		{
			((Component)(object)tipPivotLeft).SetActive(!flag || !Object.op_Implicit((Object)(object)tipPivotRight));
		}
		if (Object.op_Implicit((Object)(object)tipPivotRight))
		{
			((Component)(object)tipPivotRight).SetActive(flag || !Object.op_Implicit((Object)(object)tipPivotLeft));
		}
	}

	public SkinSet GetSkin()
	{
		return SkinManager.Instance.skinSets[config.skin.id];
	}

	public SkinConfig GetSkinConfig()
	{
		return config.skin;
	}

	public void SetSkin(int id, int v = 0)
	{
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		SkinConfig skin = config.skin;
		if (skin.id != id)
		{
			skin.SetID(id);
		}
		skin.id = id;
		skin.bg = v;
		skin.bgColor = skin.BG.color;
		ApplySkin();
	}

	public void TestSkin()
	{
		config.skin.SetID();
		ApplySkin();
	}

	public virtual void ApplySkin()
	{
		SkinRoot component = ((Component)this).GetComponent<SkinRoot>();
		if (Object.op_Implicit((Object)(object)component))
		{
			component.Reset();
			IUISkin[] componentsInChildren = ((Component)this).GetComponentsInChildren<IUISkin>(true);
			for (int i = 0; i < componentsInChildren.Length; i++)
			{
				componentsInChildren[i].ApplySkin();
			}
			OnApplySkin();
		}
	}

	public virtual void OnApplySkin()
	{
	}

	public void InstantiateDeco(SkinDeco deco)
	{
		//IL_005b: Unknown result type (might be due to invalid IL or missing references)
		SkinDecoActor skinDecoActor = (deco.actor = Util.Instantiate<SkinDecoActor>("UI/Widget/SkinDecoActor", (Component)(object)((Component)this).transform));
		skinDecoActor.owner = deco;
		skinDecoActor.image.sprite = ResourceCache.Load<Sprite>("Media/Graphics/Deco/deco" + deco.id);
		((Component)(object)skinDecoActor).Rect().anchoredPosition = new Vector2((float)deco.x, (float)deco.y);
		skinDecoActor.Refresh();
	}

	public void AddDeco(SkinDeco deco)
	{
		config.skin.decos.Add(deco);
		InstantiateDeco(deco);
	}

	public void RemoveDeco(SkinDeco deco)
	{
		config.skin.decos.Remove(deco);
		Object.DestroyImmediate((Object)(object)((Component)deco.actor).gameObject);
	}

	public virtual bool CanShowContextMenu()
	{
		return true;
	}

	public void ShowContextMenu()
	{
		UIContextMenu uIContextMenu = EMono.ui.CreateContextMenu();
		OnSetContextMenu(uIContextMenu);
		uIContextMenu.Show();
	}

	public void SetBaseContextMenu(UIContextMenu m)
	{
		//IL_02e2: Unknown result type (might be due to invalid IL or missing references)
		//IL_02ec: Expected Obj, but got Unknown
		SkinConfig cfg = config.skin;
		if (!(this is WidgetSideScreen))
		{
			UIContextMenu uIContextMenu = m.AddChild("anchor");
			foreach (RectPosition p in Util.EnumToList<RectPosition>())
			{
				uIContextMenu.AddButton(((config.userAnchor == p) ? "★ " : "") + p.ToString().lang(), () =>
				{
					SetAnchor(p);
					SE.ClickGeneral();
					m.Hide();
				});
			}
			uIContextMenu = m.AddChild("pivot");
			foreach (RectPosition p2 in Util.EnumToList<RectPosition>())
			{
				uIContextMenu.AddButton(((config.pivot == p2) ? "★ " : "") + p2.ToString().lang(), () =>
				{
					SetPivot(p2);
					SE.ClickGeneral();
					m.Hide();
				});
			}
		}
		UIContextMenuItem sliderB = null;
		Action Refresh = () =>
		{
			int num = EMono.ui.skins.skinSets[cfg.id].bgs.Count - 1;
			sliderB.slider.maxValue = num;
			sliderB.slider.value = cfg.bg;
			sliderB.textSlider.text = cfg.bg + "/" + (EMono.ui.skins.skinSets[cfg.id].bgs.Count - 1);
		};
		if (ShowStyleMenu)
		{
			UIContextMenu uIContextMenu2 = m.AddOrGetChild("style");
			sliderB = uIContextMenu2.AddSlider("changeBG", (float n) => n + "/" + (EMono.ui.skins.skinSets[cfg.id].bgs.Count - 1), cfg.bg, (float a) =>
			{
				SetSkin(cfg.id, (int)a);
				Refresh();
			}, 0f, EMono.ui.skins.skinSets[cfg.id].bgs.Count - 1, isInt: true);
			uIContextMenu2.AddSlider("bgSize", (float n) => n.ToString() ?? "", cfg.bgSize, (float a) =>
			{
				cfg.bgSize = (int)a;
				ApplySkin();
			}, -50f, 50f, isInt: true);
			uIContextMenu2.AddButton("colorBG", () =>
			{
				//IL_0051: Unknown result type (might be due to invalid IL or missing references)
				//IL_008a: Unknown result type (might be due to invalid IL or missing references)
				if (EMono.ui.skins.skinSets[cfg.id].bgs[cfg.bg].redirect != SkinAssetRedirect.None)
				{
					SE.Beep();
				}
				else
				{
					EMono.ui.AddLayer<LayerColorPicker>().SetColor(cfg.bgColor, EMono.ui.skins.skinSets[cfg.id].bgs[cfg.bg].color, (PickerState state, Color _c) =>
					{
						//IL_0006: Unknown result type (might be due to invalid IL or missing references)
						cfg.bgColor = _c;
						ApplySkin();
					});
				}
			});
			uIContextMenu2.AddButton("editDeco", () =>
			{
				EMono.ui.AddLayer<LayerSkinDeco>().SetWidget(this);
			});
		}
		if (AllowRightClickToClose)
		{
			m.AddToggle("RC_widget", config.RC, (bool a) =>
			{
				config.RC = a;
			});
		}
		m.AddButton(() => (config.locked ? "unlockWidget" : "lockWidget").lang(), () =>
		{
			EMono.ui.widgets.ToggleLock(config);
			SE.ClickGeneral();
			m.Hide();
			EMono.ui.GetLayer<LayerWidget>()?.Refresh();
		});
		if (IsSealed)
		{
			return;
		}
		m.AddButton("closeWidget", () =>
		{
			if (this is WidgetQuestTracker)
			{
				EMono.player.questTracker = false;
			}
			EMono.ui.widgets.DeactivateWidget(this);
			EMono.ui.GetLayer<LayerWidget>()?.Refresh();
		});
	}

	public virtual void OnSetContextMenu(UIContextMenu m)
	{
		SetBaseContextMenu(m);
	}

	public void SetGridContextMenu(UIContextMenu m)
	{
		SkinConfig cfg = config.skin;
		m.AddSlider("skinGrid", (float n) => n.ToString() ?? "", cfg.grid, (float a) =>
		{
			//IL_001e: Unknown result type (might be due to invalid IL or missing references)
			cfg.grid = (int)a;
			cfg.gridColor = cfg.Grid.color;
			ApplySkin();
		}, 0f, cfg.Skin.bgGrid.Count - 1, isInt: true);
		m.AddButton("colorGrid", () =>
		{
			//IL_0010: Unknown result type (might be due to invalid IL or missing references)
			//IL_0020: Unknown result type (might be due to invalid IL or missing references)
			EMono.ui.AddLayer<LayerColorPicker>().SetColor(cfg.gridColor, cfg.Grid.color, (PickerState state, Color _c) =>
			{
				//IL_0006: Unknown result type (might be due to invalid IL or missing references)
				cfg.gridColor = _c;
				ApplySkin();
			});
		});
	}

	public void SoundActivate()
	{
		EMono.Sound.Play(soundActivate);
	}
}
