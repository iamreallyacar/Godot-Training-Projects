using System;
using System.Collections.Generic;
using System.Reflection;
using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using Steamworks;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class UI : ELayer
{
	private static float blurSize;

	public Canvas canvas;

	public HUD hud;

	public ExtraHint extraHint;

	public InputModuleEX inputModule;

	public UIContextMenuManager contextMenu;

	public WidgetManager widgets;

	public UIMouseInfo mouseInfo;

	public RectTransform rectDynamic;

	public RectTransform rectDynamicEssential;

	public RectTransform _rectLayers;

	public ReflexConsole console;

	public GameObject blur;

	public Material matBlur;

	public LayoutGroup layoutLang;

	public CanvasScaler canvasScaler;

	public Image light;

	public CanvasGroup cg;

	public int minWidth;

	public Layer layerFloat;

	public UIAutoTurn autoTurn;

	public PopManager popGame;

	public PopManager popSystem;

	public float blurSpeed;

	public Texture2D texFreeze;

	public RawImage imageFreeze;

	public DragItem currentDrag;

	public DragItem nextDrag;

	private bool hidingCover;

	[NonSerialized]
	public float lightContrast;

	[NonSerialized]
	public float dragDuration;

	private Tween tweenCover;

	[NonSerialized]
	public bool wasActive;

	[NonSerialized]
	public bool isPointerOverUI;

	private float durationHideMouseHint;

	public SkinManager skins => ELayer.core.skins;

	public bool IsActive
	{
		get
		{
			if (layers.Count <= 0)
			{
				return contextMenu.isActive;
			}
			return true;
		}
	}

	public bool AllowInventoryInteractions
	{
		get
		{
			if (!contextMenu.isActive)
			{
				if (layers.Count != 0)
				{
					return TopLayer.option.allowInventoryInteraction;
				}
				return true;
			}
			return false;
		}
	}

	public bool BlockActions
	{
		get
		{
			if (!wasActive || (Object.op_Implicit((Object)(object)TopLayer) && TopLayer.option.passive))
			{
				return EInput.isInputFieldActive;
			}
			return true;
		}
	}

	public bool BlockMouseOverUpdate => wasActive;

	public bool BlockInput
	{
		get
		{
			if (!IsDragging && !IsBlockWidgetClick() && !((Object)(object)LayerAbility.hotElement != (Object)null) && !EInput.isInputFieldActive)
			{
				return contextMenu.isActive;
			}
			return true;
		}
	}

	public bool IsPauseGame
	{
		get
		{
			if (layers.Count > 0)
			{
				return TopLayer.option.pauseGame;
			}
			return false;
		}
	}

	public bool IsInventoryOpen => Object.op_Implicit((Object)(object)layerFloat.GetLayer<LayerInventory>());

	public bool IsAbilityOpen => Object.op_Implicit((Object)(object)layerFloat.GetLayer<LayerAbility>());

	public override bool blockWidgetClick => false;

	public override RectTransform rectLayers => _rectLayers;

	public bool IsDragging => currentDrag != null;

	protected override void Awake()
	{
		base.Awake();
		((MonoBehaviour)this).InvokeRepeating("CheckWindowOrder", 1f, 0.5f);
	}

	public void OnCoreStart()
	{
		((Component)(object)mouseInfo).SetActive(enable: false);
	}

	public void OnActivateZone()
	{
		widgets.OnActivateZone();
		ELayer.player.queues.SetOwner(ELayer.pc);
		if (Object.op_Implicit((Object)(object)hud.hangCorner) && ((Behaviour)hud.hangCorner).isActiveAndEnabled)
		{
			hud.hangCorner.Refresh();
		}
	}

	public void ShowFloats()
	{
		((Component)(object)layerFloat).SetActive(enable: true);
	}

	public void HideFloats()
	{
		((Component)(object)layerFloat).SetActive(enable: false);
	}

	public void OnKillGame()
	{
		widgets.OnKillGame();
		ShowBalloon(enable: true);
		layerFloat.RemoveLayers(removeImportant: true);
		currentDrag = null;
	}

	public void OnClickAction(string _mode)
	{
		RemoveLayers();
		((ActionMode)typeof(ActionMode).GetField(_mode, BindingFlags.Static | BindingFlags.Public).GetValue(null)).Activate();
	}

	public void RefreshActiveState()
	{
		isPointerOverUI = false;
		foreach (GameObject item in InputModuleEX.GetPointerEventData().hovered)
		{
			if (Object.op_Implicit((Object)(object)item) && item.layer == 5)
			{
				isPointerOverUI = true;
				break;
			}
		}
		wasActive = IsActive;
		if (wasActive)
		{
			CursorSystem.SetCursor();
		}
	}

	public override void OnChangeLayer()
	{
		RefreshActiveState();
		CursorSystem.SetCursor();
		hud.HideMouseInfo();
		if (ELayer.core.IsGameStarted)
		{
			ELayer.scene.actionMode.OnUpdateCursor();
		}
		CursorSystem.Instance.Draw();
		Layer topLayer = TopLayer;
		if (topLayer != null && topLayer.option.dontShowHint)
		{
			return;
		}
		if (layers.Count == 0)
		{
			hud.hint.Refresh();
			return;
		}
		if (TopLayer.option.hideFloatUI)
		{
			HideFloats();
		}
		if (TopLayer.option.hideWidgets)
		{
			widgets.Hide();
		}
		(TopLayer as ELayer)?.TryShowHint();
	}

	public void FlashCover(float durationOut = 1f, float duration = 1f, float durationIn = 1f, Action onFadeOut = null, Action onComplete = null, Color color = default(Color))
	{
		//IL_002c: Unknown result type (might be due to invalid IL or missing references)
		ShowCover(durationOut, 1f, null, color);
		TweenUtil.Tween(durationOut + duration, (Action)null, (Action)(() =>
		{
			if (onFadeOut != null)
			{
				onFadeOut();
			}
			HideCover(durationIn, onComplete);
		}));
	}

	public void ShowCover(float duration = 0f, float dest = 1f, Action onComplete = null, Color color = default(Color))
	{
		//IL_0025: Unknown result type (might be due to invalid IL or missing references)
		//IL_003b: Unknown result type (might be due to invalid IL or missing references)
		//IL_003f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_0051: Unknown result type (might be due to invalid IL or missing references)
		//IL_004d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0057: Unknown result type (might be due to invalid IL or missing references)
		//IL_0093: Unknown result type (might be due to invalid IL or missing references)
		//IL_009d: Expected Obj, but got Unknown
		TweenUtil.KillTween(ref tweenCover, false);
		float a = ((Graphic)hud.imageCover).color.a;
		((Graphic)hud.imageCover).color = ((color == default(Color)) ? Color.black : color).SetAlpha(a);
		((Component)(object)hud.imageCover).SetActive(enable: true);
		hidingCover = false;
		tweenCover = (Tween)(object)TweenSettingsExtensions.OnComplete<TweenerCore<Color, Color, ColorOptions>>(DOTweenModuleUI.DOFade(hud.imageCover, dest, duration), (TweenCallback)(() =>
		{
			onComplete?.Invoke();
		}));
	}

	public void HideCover(float duration = 0f, Action onComplete = null)
	{
		//IL_004f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0059: Expected Obj, but got Unknown
		if (!hidingCover)
		{
			hidingCover = true;
			TweenUtil.KillTween(ref tweenCover, false);
			tweenCover = (Tween)(object)TweenSettingsExtensions.OnComplete<TweenerCore<Color, Color, ColorOptions>>(DOTweenModuleUI.DOFade(hud.imageCover, 0f, duration), (TweenCallback)(() =>
			{
				((Component)(object)hud.imageCover).SetActive(enable: false);
				onComplete?.Invoke();
				hidingCover = false;
			}));
		}
	}

	public bool IsCovered()
	{
		return !hidingCover;
	}

	public void ShowBalloon(bool enable)
	{
		((Component)(object)ELayer.ui.rectDynamic).SetActive(enable);
		WidgetSystemIndicator.Refresh();
	}

	public void Show(float duration = 1f)
	{
		((Component)(object)ELayer.scene.elomapActor.selector.srHighlight).SetActive(enable: true);
		ShortcutExtensions.DOKill((Component)(object)cg, false);
		if (duration == 0f)
		{
			cg.alpha = 1f;
		}
		else
		{
			DOTweenModuleUI.DOFade(cg, 1f, duration);
		}
	}

	public void Hide(float duration = 1f)
	{
		((Component)(object)ELayer.scene.elomapActor.selector.srHighlight).SetActive(enable: false);
		if (duration == 0f)
		{
			cg.alpha = 0f;
		}
		else
		{
			DOTweenModuleUI.DOFade(cg, 0f, duration);
		}
	}

	public void ToggleCanvas()
	{
		((Behaviour)canvas).enabled = !((Behaviour)canvas).enabled;
		if (Object.op_Implicit((Object)(object)WidgetSideScreen.Instance))
		{
			((Component)(object)WidgetSideScreen.Instance).SetActive(((Behaviour)canvas).enabled);
		}
	}

	public void OnUpdate()
	{
		//IL_0027: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		//IL_003e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0050: Unknown result type (might be due to invalid IL or missing references)
		if (((Component)hud.imageDrag).gameObject.activeSelf)
		{
			((Component)hud.imageDrag).transform.position = EInput.mpos + (ELayer.game.UseGrid ? hud.imageDragFix2 : hud.imageDragFix2);
			Util.ClampToScreen(((Component)(object)hud.imageDrag).Rect(), hud.marginImageDrag);
		}
		if (ELayer.config.ui.blur && layers.Count > 0 && IsUseBlur())
		{
			blurSize += Time.unscaledDeltaTime * blurSpeed;
			if (blurSize > ELayer.config.ui.blurSize)
			{
				blurSize = ELayer.config.ui.blurSize;
			}
			if (!blur.activeSelf)
			{
				blur.SetActive(true);
			}
			int siblingIndex = blur.transform.GetSiblingIndex();
			int num = 0;
			for (int num2 = layers.Count - 1; num2 >= 0; num2--)
			{
				if (layers[num2].IsUseBlur())
				{
					num = ((Component)layers[num2]).transform.GetSiblingIndex() - 1;
					break;
				}
			}
			if (siblingIndex != num)
			{
				blur.transform.SetSiblingIndex(num);
			}
		}
		else
		{
			blurSize -= Time.unscaledDeltaTime * blurSpeed;
			if (blurSize < 0f)
			{
				blurSize = 0f;
			}
			if (blur.activeSelf && blurSize == 0f)
			{
				blur.SetActive(false);
			}
		}
		matBlur.SetFloat("_Size", blurSize);
		if (!EInput.isShiftDown)
		{
			LayerInventory.highlightInv = null;
		}
		ShowMouseHint();
	}

	public void ShowMouseHint()
	{
		//IL_0150: Unknown result type (might be due to invalid IL or missing references)
		//IL_015b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0160: Unknown result type (might be due to invalid IL or missing references)
		//IL_0184: Unknown result type (might be due to invalid IL or missing references)
		//IL_018f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0194: Unknown result type (might be due to invalid IL or missing references)
		if (durationHideMouseHint > 0f)
		{
			durationHideMouseHint -= Core.delta;
			((Component)(object)hud.textMouseHintLeft).SetActive(enable: false);
			((Component)(object)hud.textMouseHintRight).SetActive(enable: false);
			return;
		}
		IMouseHint mouseHint = UIButton.currentHighlight as IMouseHint;
		bool flag = mouseHint != null && !IsDragging && isPointerOverUI && Object.op_Implicit((Object)(object)UIButton.currentHighlight) && InputModuleEX.IsPointerOver((Component)(object)UIButton.currentHighlight) && (Object)(object)LayerAbility.hotElement == (Object)null;
		bool flag2 = flag;
		if (flag2)
		{
			if (mouseHint.ShowMouseHintLeft())
			{
				((Text)hud.textMouseHintLeft).text = mouseHint.GetTextMouseHintLeft();
				if (((Text)hud.textMouseHintLeft).text == "")
				{
					flag2 = false;
				}
			}
			else
			{
				flag2 = false;
			}
		}
		if (flag)
		{
			if (mouseHint.ShowMouseHintRight())
			{
				((Text)hud.textMouseHintRight).text = mouseHint.GetTextMouseHintRight();
				if (((Text)hud.textMouseHintRight).text == "")
				{
					flag = false;
				}
			}
			else
			{
				flag = false;
			}
		}
		((Component)(object)hud.textMouseHintLeft).SetActive(flag2);
		((Component)(object)hud.textMouseHintRight).SetActive(flag);
		if (flag | flag2)
		{
			((Component)hud.textMouseHintLeft).transform.position = ((Component)UIButton.currentHighlight).transform.position + hud.textMouseHintFixLeft;
			((Component)hud.textMouseHintRight).transform.position = ((Component)UIButton.currentHighlight).transform.position + hud.textMouseHintFix;
			Util.ClampToScreen(((Component)(object)hud.textMouseHintRight).Rect(), 10);
		}
	}

	public void HideMouseHint(float duration = 0.2f)
	{
		durationHideMouseHint = duration;
		((Component)(object)hud.textMouseHintLeft).SetActive(enable: false);
		((Component)(object)hud.textMouseHintRight).SetActive(enable: false);
	}

	public void CheckWindowOrder()
	{
		if (layers.Count > 0)
		{
			return;
		}
		foreach (GameObject item in InputModuleEX.GetPointerEventData().hovered)
		{
			if (Object.op_Implicit((Object)(object)item))
			{
				Widget component = item.GetComponent<Widget>();
				if (Object.op_Implicit((Object)(object)component) && !component.AlwaysBottom && (Object)(object)((Component)widgets).transform.GetChild(((Component)widgets).transform.childCount - 1) != (Object)(object)item.transform)
				{
					item.transform.SetAsLastSibling();
					break;
				}
			}
		}
		if (Object.op_Implicit((Object)(object)WidgetFeed.Instance))
		{
			((Component)WidgetFeed.Instance).transform.SetAsLastSibling();
		}
	}

	public void ShowSceneSelector()
	{
		//IL_00a0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00aa: Expected Obj, but got Unknown
		canvasScaler.scaleFactor = 1f;
		Shader.SetGlobalFloat("_UIBrightness", 1f);
		Shader.SetGlobalFloat("_UIContrast", 1f);
		((Component)(object)layoutLang).SetActive(enable: true);
		List<CoreDebug.StartScene> list = Util.EnumToList<CoreDebug.StartScene>();
		Button t = ((Component)(object)layoutLang).CreateMold<Button>((string)null);
		foreach (CoreDebug.StartScene item in list)
		{
			Button val = Util.Instantiate<Button>(t, (Component)(object)layoutLang);
			CoreDebug.StartScene _l = item;
			((Component)val).GetComponentInChildren<Text>().text = item.ToString();
			((UnityEvent)val.onClick).AddListener((UnityAction)(() =>
			{
				((Component)(object)layoutLang).SetActive(enable: false);
				ELayer.debug.startScene = _l;
				ELayer.core.Init();
			}));
		}
		((Component)(object)layoutLang).RebuildLayout();
	}

	public void ShowLang()
	{
		//IL_00b3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bd: Expected Obj, but got Unknown
		canvasScaler.scaleFactor = 1f;
		Shader.SetGlobalFloat("_UIBrightness", 1f);
		Shader.SetGlobalFloat("_UIContrast", 1f);
		((Component)(object)layoutLang).SetActive(enable: true);
		Button t = ((Component)(object)layoutLang).CreateMold<Button>((string)null);
		foreach (LangSetting value in MOD.langs.Values)
		{
			Button val = Util.Instantiate<Button>(t, (Component)(object)layoutLang);
			LangSetting _l = value;
			((Component)val).GetComponentInChildren<Text>().text = value.name + " (" + value.name_en + ")";
			((UnityEvent)val.onClick).AddListener((UnityAction)(() =>
			{
				((Component)(object)layoutLang).SetActive(enable: false);
				ELayer.core.langCode = _l.id;
				if (ELayer.debug.showSceneSelector || (Input.GetKey((KeyCode)304) && ELayer.debug.enable))
				{
					ShowSceneSelector();
				}
				else
				{
					ELayer.core.Init();
				}
			}));
		}
		((Component)(object)layoutLang).RebuildLayout();
	}

	public void SetLight(bool enable)
	{
	}

	public UIContextMenu CreateContextMenu(string cid = "ContextMenu")
	{
		return contextMenu.Create(cid);
	}

	public UIContextMenu CreateContextMenuInteraction()
	{
		return contextMenu.Create("ContextInteraction");
	}

	public void Say(string text, Sprite sprite = null)
	{
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_0029: Unknown result type (might be due to invalid IL or missing references)
		//IL_002c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0032: Unknown result type (might be due to invalid IL or missing references)
		popSystem.PopText(text.lang(), sprite, Object.op_Implicit((Object)(object)sprite) ? "PopUIAchievement" : "PopUI");
		Debug.Log((object)text);
	}

	public void FreezeScreen(float duration, bool highlight = true)
	{
		if (Object.op_Implicit((Object)(object)texFreeze))
		{
			Object.Destroy((Object)(object)texFreeze);
		}
		texFreeze = ScreenCapture.CaptureScreenshotAsTexture();
		((Component)(object)imageFreeze).SetActive(enable: true);
		imageFreeze.texture = (Texture)(object)texFreeze;
		if (duration == 0f)
		{
			return;
		}
		TweenUtil.Tween(duration, (Action)null, (Action)(() =>
		{
			UnfreezeScreen();
			if (highlight)
			{
				UIButton.TryHihlight();
			}
		}));
	}

	public void UnfreezeScreen()
	{
		if (Object.op_Implicit((Object)(object)texFreeze))
		{
			Object.DestroyImmediate((Object)(object)texFreeze);
		}
		((Component)(object)imageFreeze).SetActive(enable: false);
	}

	public void ToggleAbility(bool delay = false)
	{
		if (ELayer.game.altAbility)
		{
			if (Object.op_Implicit((Object)(object)ELayer.ui.layerFloat.GetLayer<LayerAbility>()))
			{
				ELayer.ui.layerFloat.RemoveLayer<LayerAbility>();
				ELayer.player.pref.layerAbility = false;
				SE.Play("pop_ability_deactivate");
			}
			else
			{
				ELayer.ui.layerFloat.AddLayer<LayerAbility>("LayerAbility/LayerAbilityFloat");
				ELayer.player.pref.layerAbility = true;
			}
		}
		else if (!ELayer.ui.RemoveLayer<LayerAbility>())
		{
			LayerAbility layerAbility = ELayer.ui.AddLayer<LayerAbility>();
			if (delay)
			{
				layerAbility.windows[0].SetRect(ELayer.core.refs.rects.center);
				layerAbility.Delay();
			}
		}
	}

	public void ToggleInventory(bool delay = false)
	{
		if (IsInventoryOpen)
		{
			if (InvOwner.HasTrader)
			{
				SE.Beep();
				return;
			}
			List<Card> list = new List<Card>();
			foreach (LayerInventory item in LayerInventory.listInv)
			{
				if (item.IsPlayerContainer())
				{
					list.Add(item.invs[0].owner.Container);
				}
			}
			LayerInventory.listInv.ForeachReverse((LayerInventory l) =>
			{
				if (l.IsPlayerContainer(includePlayer: true))
				{
					ELayer.ui.layerFloat.RemoveLayer(l);
				}
			});
			ELayer.ui.widgets.DeactivateWidget("Equip");
			foreach (Card item2 in list)
			{
				item2.c_windowSaveData.open = true;
			}
			SE.Play("pop_inventory_deactivate");
		}
		else
		{
			OpenFloatInv();
		}
	}

	public void OpenFloatInv(bool ignoreSound = false)
	{
		TooltipManager.Instance.disableTimer = 0.1f;
		if (ignoreSound)
		{
			SoundManager.ignoreSounds = true;
		}
		ELayer.ui.layerFloat.AddLayer(LayerInventory.CreatePCBackpack());
		SoundManager.ignoreSounds = true;
		ELayer.ui.widgets.Activate("Equip");
		foreach (Thing item in ELayer.pc.things.List((Thing a) => a.trait.IsContainer))
		{
			Window.SaveData c_windowSaveData = item.c_windowSaveData;
			if (!(item.trait is TraitToolBelt) && c_windowSaveData != null && c_windowSaveData.open)
			{
				LayerInventory.CreateContainer(item);
			}
		}
		SoundManager.ignoreSounds = false;
		TooltipManager.Instance.disableTimer = 0f;
	}

	public void ToggleFeedback()
	{
		string text = "";
		if (Application.isEditor)
		{
			text = "Debug";
		}
		else
		{
			try
			{
				if (SteamAPI.IsSteamRunning())
				{
					text = SteamFriends.GetPersonaName();
					if (text.IsEmpty())
					{
						text = "NULL";
					}
				}
			}
			catch
			{
			}
		}
		if (text.IsEmpty())
		{
			Dialog.Ok("dialog_needToLogOn");
			return;
		}
		string backerId = "";
		try
		{
			if (!ELayer.config.rewardCode.IsEmpty())
			{
				backerId = "backer";
				backerId = ElinEncoder.GetID(ELayer.config.rewardCode);
			}
		}
		catch (Exception ex)
		{
			backerId = "";
			Debug.Log((object)ex);
		}
		bool flag = false;
		if (!Application.isEditor)
		{
			string text2 = "public";
			try
			{
				if (!SteamApps.GetCurrentBetaName(ref text2, 128) || !(text2 == "nightly"))
				{
					Dialog.Ok("dialog_feedbackTooMany");
					return;
				}
				flag = true;
				Debug.Log((object)text2);
			}
			catch
			{
				Dialog.Ok("dialog_feedbackTooMany");
				return;
			}
		}
		if (ELayer.core.IsGameStarted && !Object.op_Implicit((Object)(object)ELayer.ui.GetLayer<LayerFeedback>()) && ELayer.pc.HasCondition<ConHallucination>())
		{
			SE.Play("wow");
			Msg.Say("bug_hal");
			return;
		}
		if (!Application.isEditor && (ELayer.debug.enable || ELayer.core.version.demo || (ELayer.core.IsGameStarted && ELayer.player.flags.debugEnabled)))
		{
			Dialog.Ok("dialog_debugFeedback");
			return;
		}
		string userName = "Unknown";
		string[] array = Application.persistentDataPath.Split('/');
		if (array.Length > 2)
		{
			userName = array[2];
		}
		LayerFeedback.header = (flag ? "" : "(!?)");
		LayerFeedback.userName = userName;
		LayerFeedback.playedHours = ELayer.config.maxPlayedHours;
		LayerFeedback.backerId = backerId;
		LayerFeedback.steamName = text;
		ELayer.ui.ToggleLayer<LayerFeedback>();
		SE.Tab();
	}

	public void StartDrag(DragItem item)
	{
		dragDuration = 0f;
		if (currentDrag != null)
		{
			EndDrag(canceled: true);
			if (currentDrag != null)
			{
				return;
			}
		}
		currentDrag = item;
		item.OnStartDrag();
		OnDrag();
		ELayer.core.actionsNextFrame.Add(() =>
		{
			TooltipManager.Instance.HideTooltips(immediate: true);
		});
	}

	public void OnDrag()
	{
		dragDuration += Core.delta;
		currentDrag.OnDrag(execute: false);
	}

	public void OnDragSpecial()
	{
		if (currentDrag != null && !currentDrag.OnDragSpecial())
		{
			EndDrag(canceled: true);
		}
	}

	public void EndDrag(bool canceled = false)
	{
		if (currentDrag == null)
		{
			return;
		}
		bool flag = currentDrag.OnDrag(execute: true, canceled);
		EInput.Consume();
		EInput.dragHack = 0f;
		if (flag)
		{
			ELayer.ui.RemoveLayer<LayerRegisterHotbar>();
			currentDrag.OnEndDrag();
			currentDrag = null;
			if (nextDrag != null)
			{
				StartDrag(nextDrag);
				nextDrag = null;
			}
			else
			{
				hud.SetDragImage(null);
			}
			UIButton.TryShowTip();
		}
		else
		{
			SE.BeepSmall();
		}
	}
}
