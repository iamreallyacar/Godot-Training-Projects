using System;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

public class LayerConfig : ELayer
{
	public Slider sliderMaster;

	public Slider sliderBGM;

	public Slider sliderSFX;

	public Slider sliderAMB;

	public Slider sliderBrightness;

	public Slider sliderContrast;

	public Slider sliderSaturation;

	public Slider sliderVibrance;

	public Slider sliderScrollSense;

	public Slider sliderScale;

	public Slider sliderSharpen;

	public Slider sliderSharpen2;

	public Slider sliderBlur;

	public UISelectableGroup groupVSync;

	public UISelectableGroup groupLang;

	public UIButton toggleVsync;

	public UIButton toggleFixedResolution;

	public UIButton toggleOpenLastTab;

	public UIButton toggleClosePopupOnMouseLeave;

	public UIButton toggleRightClickClose;

	public UIButton toggleFullscreen;

	public UIButton togglePixelPerfectUI;

	public UIButton toggleBloom;

	public UIButton toggleHDR;

	public UIButton toggleBlur;

	public UIButton toggleAutoscale;

	public UIButton toggleDynamicBrightness;

	public UIButton toggleKuwahara;

	public UIButton toggleBlizzard;

	public UIButton toggleDisableShake;

	public UIButton toggleFirefly;

	public UIButton toggleSecureWidth;

	public UIButton toggleGradientWater;

	public UIButton toggleGodray;

	public UIButton toggleShowFloatButtons;

	public UIButton toggleAllyLight;

	public UIButton toggleBalloon;

	public UIButton toggleFloorEx;

	public UIButton toggleNoLightning;

	public UIItem fontUI;

	public UIItem fontChatbox;

	public UIItem fontBalloon;

	public UIItem fontDialog;

	public UIItem fontWidget;

	public UIItem fontNews;

	public UIDropdown ddPostEffect;

	public UIButton buttonReset;

	public Slider sliderUIBrightness;

	public Slider sliderUIContrast;

	public Slider sliderBalloon;

	public LayoutGroup layoutLanguage;

	public UIButton moldLanguage;

	public UIButton buttonApplyScreenSize;

	public InputField inputW;

	public InputField inputH;

	public override string GetTextHeader(Window window)
	{
		return "_configOf".lang(base.GetTextHeader(window));
	}

	public override void OnBeforeAddLayer()
	{
		windows[0].setting.tabs[5].disable = !ELayer.core.config.other.showTestOptions;
	}

	public override void OnInit()
	{
		//IL_0090: Unknown result type (might be due to invalid IL or missing references)
		//IL_009b: Expected Obj, but got Unknown
		//IL_00b8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c3: Expected Obj, but got Unknown
		inputW.text = ELayer.config.graphic.w.ToString() ?? "";
		inputH.text = ELayer.config.graphic.h.ToString() ?? "";
		ELayer.config.graphic.fullScreen = Screen.fullScreen;
		windows[0].AddBottomSpace();
		buttonReset = windows[0].AddBottomButton("", () =>
		{
			Dialog.YesNo("dialogResetConfigTab".lang(windows[0].CurrentTab.idLang.lang()), () =>
			{
				Close();
				if (windows[0].idTab == 0)
				{
					CoreConfig.ResetGeneral();
				}
				else if (windows[0].idTab == 1)
				{
					CoreConfig.ResetGraphics();
				}
				else if (windows[0].idTab == 2)
				{
					CoreConfig.ResetGame();
				}
				else if (windows[0].idTab == 3)
				{
					CoreConfig.ResetInput();
				}
				else if (windows[0].idTab == 4)
				{
					CoreConfig.ResetOther();
				}
				else
				{
					CoreConfig.ResetTest();
				}
				ELayer.ui.AddLayer<LayerConfig>();
			});
		});
		windows[0].AddBottomButton("resetConfig", () =>
		{
			Dialog.YesNo("dialogResetConfig", () =>
			{
				Close();
				CoreConfig.Reset();
				ELayer.ui.AddLayer<LayerConfig>();
			});
		});
		List<PostEffectProfile> list = (from p in Resources.LoadAll<PostEffectProfile>("Scene/Profile/PostEffect/")
			where !p.disable
			select p).ToList();
		ddPostEffect.SetList(ELayer.config.graphic.idPostProfile, list, (PostEffectProfile a, int b) => ((Object)a).name, (int a, PostEffectProfile b) =>
		{
			ELayer.config.graphic.idPostProfile = ((Object)b).name;
			b.OnChangeProfile();
			sliderSharpen.value = ELayer.config.graphic.sharpen;
			sliderSharpen2.value = ELayer.config.graphic.sharpen2;
			sliderBlur.value = ELayer.config.graphic.blur;
			toggleKuwahara.SetCheck(ELayer.config.graphic.kuwahara);
			ELayer.config.ApplyGrading();
		}, notify: false);
		Refresh();
	}

	public override void OnSwitchContent(Window window)
	{
		buttonReset.mainText.SetText("resetConfigTab".lang(windows[0].CurrentTab.idLang.lang()));
		((Component)(object)windows[0].rectBottom).RebuildLayout(recursive: true);
		((Component)(object)windows[0].CurrentContent).RebuildLayout(recursive: true);
	}

	private void Update()
	{
		if (!inputW.isFocused && !inputH.isFocused)
		{
			ValidateResolution();
		}
	}

	public void ValidateResolution()
	{
		int num = Mathf.Clamp(inputW.text.ToInt(), 800, Display.main.systemWidth);
		int num2 = Mathf.Clamp(inputH.text.ToInt(), 600, Display.main.systemHeight);
		inputW.text = num.ToString() ?? "";
		inputH.text = num2.ToString() ?? "";
		ELayer.core.config.graphic.w = inputW.text.ToInt();
		ELayer.core.config.graphic.h = inputH.text.ToInt();
	}

	public override void OnKill()
	{
		ELayer.core.config.graphic.w = inputW.text.ToInt();
		ELayer.core.config.graphic.h = inputH.text.ToInt();
		ELayer.core.config.Save();
		ELayer.core.config.Apply();
	}

	public void Refresh()
	{
		ELayer.config.ignoreApply = true;
		SetSlider(sliderMaster, ELayer.config.sound.volumeMaster, (float a) =>
		{
			ELayer.config.sound.volumeMaster = a;
			ELayer.config.ApplyVolume();
			return Lang.Get("MASTER") + "(" + (int)(a * 100f) + "%)";
		});
		SetSlider(sliderBGM, ELayer.config.sound.volumeBGM, (float a) =>
		{
			ELayer.config.sound.volumeBGM = a;
			ELayer.config.ApplyVolume();
			return Lang.Get("BGM") + "(" + (int)(a * 100f) + "%)";
		});
		SetSlider(sliderSFX, ELayer.config.sound.volumeSFX, (float a) =>
		{
			ELayer.config.sound.volumeSFX = a;
			ELayer.config.ApplyVolume();
			return Lang.Get("SFX") + "(" + (int)(a * 100f) + "%)";
		});
		SetSlider(sliderAMB, ELayer.config.sound.volumeAMB, (float a) =>
		{
			ELayer.config.sound.volumeAMB = a;
			ELayer.config.ApplyVolume();
			return Lang.Get("AMB") + "(" + (int)(a * 100f) + "%)";
		});
		SetSlider(sliderBrightness, ELayer.config.graphic.brightness, (float a) =>
		{
			ELayer.config.graphic.brightness = a;
			ELayer.config.ApplyGrading();
			return Lang.Get("brightness") + "(" + (int)(a * 100f) + "%)";
		});
		SetSlider(sliderContrast, ELayer.config.graphic.contrast, (float a) =>
		{
			ELayer.config.graphic.contrast = a;
			ELayer.config.ApplyGrading();
			return Lang.Get("contrast") + "(" + (int)(a * 100f) + "%)";
		});
		SetSlider(sliderSaturation, ELayer.config.graphic.saturation, (float a) =>
		{
			ELayer.config.graphic.saturation = a;
			ELayer.config.ApplyGrading();
			return Lang.Get("saturation") + "(" + (int)(a * 100f) + "%)";
		});
		SetSlider(sliderVibrance, ELayer.config.graphic.vibrance, (float a) =>
		{
			ELayer.config.graphic.vibrance = a;
			ELayer.config.ApplyGrading();
			return Lang.Get("vibrance") + "(" + (int)(a * 100f) + "%)";
		});
		SetSlider(sliderSharpen, ELayer.config.graphic.sharpen, (float a) =>
		{
			ELayer.config.graphic.sharpen = (int)a;
			ELayer.config.ApplyGrading();
			return Lang.Get("sharpen") + "(" + (int)a + "%)";
		});
		SetSlider(sliderSharpen2, ELayer.config.graphic.sharpen2, (float a) =>
		{
			ELayer.config.graphic.sharpen2 = (int)a;
			ELayer.config.ApplyGrading();
			return Lang.Get("sharpen2") + "(" + (int)a + "%)";
		});
		SetSlider(sliderBlur, ELayer.config.graphic.blur, (float a) =>
		{
			ELayer.config.graphic.blur = (int)a;
			ELayer.config.ApplyGrading();
			return Lang.Get("blur") + "(" + (int)a + "%)";
		});
		SetSlider(sliderScrollSense, ELayer.config.ui.scrollSens, (float a) =>
		{
			ELayer.config.ui.scrollSens = a;
			UIScrollView.sensitivity = ELayer.config.ui.ScrollSensitivity;
			return Lang.Get("scrollSens") + "(" + (int)(a * 100f) + ")";
		});
		SetSlider(sliderScale, ELayer.config.ui.scale, (float a) =>
		{
			ELayer.config.ui.scale = (int)a;
			ELayer.config.ApplyScale();
			ELayer.core.OnChangeResolution();
			return Lang.Get("uiScale") + "(" + a * 5f + "%)";
		});
		SetSlider(sliderUIBrightness, ELayer.config.ui.brightness, (float a) =>
		{
			ELayer.config.ui.brightness = (int)a;
			ELayer.config.ApplyGrading();
			return Lang.Get("uiBrightness") + "(" + a + "%)";
		});
		SetSlider(sliderUIContrast, ELayer.config.ui.contrast, (float a) =>
		{
			ELayer.config.ui.contrast = (int)a;
			ELayer.config.ApplyGrading();
			return Lang.Get("uiContrast") + "(" + a + "%)";
		});
		SetSlider(sliderBalloon, ELayer.config.ui.outlineAlpha, (float a) =>
		{
			ELayer.config.ui.outlineAlpha = (int)a;
			ELayer.config.Apply();
			return Lang.Get("outlineAlpha") + "(" + a + "%)";
		});
		SetGroup(groupVSync, ELayer.config.graphic.fps, (int a) =>
		{
			ELayer.config.graphic.fps = a;
			ELayer.config.Apply();
		});
		if (!Object.op_Implicit((Object)(object)moldLanguage))
		{
			moldLanguage = ((Component)(object)layoutLanguage).CreateMold<UIButton>((string)null);
		}
		((Component)(object)layoutLanguage).DestroyChildren();
		int value = 0;
		List<LangSetting> list = new List<LangSetting>();
		foreach (LangSetting value2 in MOD.langs.Values)
		{
			((Text)Util.Instantiate<UIButton>(moldLanguage, (Component)(object)layoutLanguage).mainText).text = value2.name + "(" + value2.name_en + ")";
			if (ELayer.config.lang == value2.id)
			{
				value = list.Count;
			}
			list.Add(value2);
		}
		((Component)(object)layoutLanguage).RebuildLayout();
		SetGroup(groupLang, value, (int a) =>
		{
			if (ELayer.config.lang != list[a].id)
			{
				ELayer.config.lang = list[a].id;
				ELayer.core.SetLang(ELayer.config.lang);
				Close();
				IChangeLanguage[] componentsInChildren = ((Component)ELayer.ui).GetComponentsInChildren<IChangeLanguage>();
				for (int i = 0; i < componentsInChildren.Length; i++)
				{
					componentsInChildren[i].OnChangeLanguage();
				}
				ELayer.ui.AddLayer<LayerConfig>();
				Dialog.Ok("dialogChangeLang");
				ELayer.config.Save();
			}
		});
		toggleGradientWater.SetToggle(ELayer.config.graphic.gradientWater, (bool on) =>
		{
			ELayer.config.graphic.gradientWater = on;
			ELayer.scene.ApplyZoneConfig();
		});
		toggleVsync.SetToggle(ELayer.config.graphic.vsync, (bool on) =>
		{
			ELayer.config.graphic.vsync = on;
			ELayer.config.Apply();
		});
		toggleAutoscale.SetToggle(ELayer.config.ui.autoscale, (bool on) =>
		{
			ELayer.config.ui.autoscale = on;
			ELayer.core.OnChangeResolution();
			ELayer.config.ApplyScale();
		});
		toggleOpenLastTab.SetToggle(ELayer.config.ui.openLastTab, (bool on) =>
		{
			ELayer.config.ui.openLastTab = on;
			ELayer.config.Apply();
		});
		if (Object.op_Implicit((Object)(object)toggleClosePopupOnMouseLeave))
		{
			toggleClosePopupOnMouseLeave.SetToggle(ELayer.config.ui.closePopupOnMouseLeave, (bool on) =>
			{
				ELayer.config.ui.closePopupOnMouseLeave = on;
				ELayer.config.Apply();
			});
		}
		toggleBalloon.SetToggle(ELayer.config.ui.balloonBG, (bool on) =>
		{
			ELayer.config.ui.balloonBG = on;
			ELayer.config.Apply();
		});
		toggleRightClickClose.SetToggle(ELayer.config.ui.rightClickClose, (bool on) =>
		{
			ELayer.config.ui.rightClickClose = on;
			ELayer.config.Apply();
		});
		toggleFullscreen.SetToggle(ELayer.config.graphic.fullScreen, (bool on) =>
		{
			ELayer.config.graphic.fullScreen = on;
			ELayer.config.Apply();
		});
		togglePixelPerfectUI.SetToggle(ELayer.config.graphic.pixelperfectUI, (bool on) =>
		{
			ELayer.config.graphic.pixelperfectUI = on;
			ELayer.config.Apply();
		});
		toggleFixedResolution.SetToggle(ELayer.config.graphic.fixedResolution, (bool on) =>
		{
			ELayer.config.graphic.fixedResolution = on;
			ELayer.config.Apply();
		});
		toggleBloom.SetToggle(ELayer.config.graphic.bloom, (bool on) =>
		{
			ELayer.config.graphic.bloom = on;
			ELayer.config.Apply();
		});
		toggleHDR.SetToggle(ELayer.config.graphic.hdr, (bool on) =>
		{
			ELayer.config.graphic.hdr = on;
			ELayer.config.Apply();
		});
		toggleKuwahara.SetToggle(ELayer.config.graphic.kuwahara, (bool on) =>
		{
			ELayer.config.graphic.kuwahara = on;
			ELayer.config.ApplyGrading();
		});
		toggleDisableShake.SetToggle(ELayer.config.graphic.disableShake, (bool on) =>
		{
			ELayer.config.graphic.disableShake = on;
		});
		toggleFirefly.SetToggle(ELayer.config.graphic.firefly, (bool on) =>
		{
			ELayer.config.graphic.firefly = on;
			if (ELayer.core.IsGameStarted)
			{
				ELayer.screen.RefreshSky();
			}
		});
		toggleFloorEx.SetToggle(ELayer.config.graphic.floorEx, (bool on) =>
		{
			ELayer.config.graphic.floorEx = on;
			if (ELayer.core.IsGameStarted)
			{
				ELayer.screen.RefreshAll();
			}
		});
		toggleGodray.SetToggle(ELayer.config.graphic.godray, (bool on) =>
		{
			ELayer.config.graphic.godray = on;
			if (ELayer.core.IsGameStarted)
			{
				ELayer.screen.RefreshSky();
			}
		});
		toggleBlizzard.SetToggle(ELayer.config.graphic.blizzard, (bool on) =>
		{
			ELayer.config.graphic.blizzard = on;
			if (ELayer.core.IsGameStarted)
			{
				ELayer.screen.RefreshSky();
			}
		});
		toggleNoLightning.SetToggle(ELayer.config.graphic.noLightning, (bool on) =>
		{
			ELayer.config.graphic.noLightning = on;
		});
		toggleAllyLight.SetToggle(ELayer.config.graphic.drawAllyLight, (bool on) =>
		{
			ELayer.config.graphic.drawAllyLight = on;
			if (ELayer.core.IsGameStarted)
			{
				ELayer._map.RefreshFOVAll();
			}
		});
		toggleBlur.SetToggle(ELayer.config.ui.blur, (bool on) =>
		{
			ELayer.config.ui.blur = on;
		});
		toggleDynamicBrightness.SetToggle(ELayer.config.ui.dynamicBrightness, (bool on) =>
		{
			ELayer.config.ui.dynamicBrightness = on;
			ELayer.config.RefreshUIBrightness();
		});
		toggleSecureWidth.SetToggle(ELayer.config.ui.secureMinWidth, (bool on) =>
		{
			ELayer.config.ui.secureMinWidth = on;
		});
		toggleShowFloatButtons.SetToggle(ELayer.config.ui.showFloatButtons, (bool on) =>
		{
			ELayer.config.ui.showFloatButtons = on;
		});
		((Button)(object)buttonApplyScreenSize).SetOnClick(() =>
		{
			ValidateResolution();
			ELayer.config.ApplyResolution(force: true);
		});
		new List<string> { "none", "focus", "focusPause" };
		new List<string> { "ani0", "ani1", "ani2", "ani3", "ani4" };
		SetFont(ELayer.config.font.fontUI, fontUI, "fontUI");
		SetFont(ELayer.config.font.fontChatbox, fontChatbox, "fontChatbox");
		SetFont(ELayer.config.font.fontBalloon, fontBalloon, "fontBalloon");
		SetFont(ELayer.config.font.fontDialog, fontDialog, "fontDialog");
		SetFont(ELayer.config.font.fontWidget, fontWidget, "widget");
		SetFont(ELayer.config.font.fontNews, fontNews, "fontNews");
		ELayer.config.ignoreApply = false;
	}

	public void SetFont(SkinManager.FontSaveData data, UIItem item, string lang)
	{
		//IL_00c9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ce: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e0: Expected Obj, but got Unknown
		item.text1.SetLang(lang);
		UIDropdown componentInChildren = ((Component)item).GetComponentInChildren<UIDropdown>();
		UIButtonLR obj = item.button1 as UIButtonLR;
		List<string> langs = new List<string> { "sizeS", "sizeDefault", "sizeL", "sizeLL", "sizeLLL", "sizeLLLL" };
		SkinManager skins = ELayer.ui.skins;
		obj.SetOptions(data.size, langs, (int i) =>
		{
			data.size = i;
			ApplyFont();
		}, invoke: false);
		((Dropdown)componentInChildren).options.Clear();
		for (int num = 0; num < skins.FontList.Count; num++)
		{
			FontSource fontSource = skins.FontList[num];
			((Dropdown)componentInChildren).options.Add(new OptionData
			{
				text = fontSource._name
			});
			if (num == data.index)
			{
				((Dropdown)componentInChildren).value = num;
			}
		}
		((UnityEventBase)((Dropdown)componentInChildren).onValueChanged).RemoveAllListeners();
		((UnityEvent<int>)(object)((Dropdown)componentInChildren).onValueChanged).AddListener((UnityAction<int>)((int i) =>
		{
			data.index = i;
			ApplyFont();
		}));
	}

	public void ApplyFont()
	{
		ELayer.config.ApplyFont();
		((Component)(object)this).RebuildLayout(recursive: true);
	}

	public void SetSlider(Slider slider, float value, Func<float, string> action, bool notify = false)
	{
		((UnityEventBase)slider.onValueChanged).RemoveAllListeners();
		((UnityEvent<float>)(object)slider.onValueChanged).AddListener((UnityAction<float>)((float a) =>
		{
			((Text)((Component)slider).GetComponentInChildren<UIText>(true)).text = action(a);
		}));
		if (notify)
		{
			slider.value = value;
		}
		else
		{
			slider.SetValueWithoutNotify(value);
		}
		((Text)((Component)slider).GetComponentInChildren<UIText>(true)).text = action(value);
	}

	public void SetGroup(UISelectableGroup group, int value, UnityAction<int> action)
	{
		group.Init(value, action);
	}
}
