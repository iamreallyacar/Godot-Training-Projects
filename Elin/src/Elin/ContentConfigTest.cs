using System.Collections.Generic;
using UnityEngine.UI;

public class ContentConfigTest : ContentConfig
{
	public UIDropdown ddSkin;

	public UIButtonLR buttonAnimeFrame;

	public UIButtonLR buttonAnimeFramePCC;

	public UIButtonLR buttonExtraToneMTP;

	public UIButton toggleAlwaysRun;

	public UIButton toggleShowNumber;

	public UIButton toggleStackNumber;

	public UIButton toggleAAPortrait;

	public UIButton toggleExTurn;

	public UIButton toggleBloom2;

	public UIButton toggleExtraRace;

	public UIButton toggleSeal;

	public UIButton toggleExtraCancelMove;

	public UIButton toggleBlockOnItem;

	public UIButton toggleDisableShake2;

	public UIButton toggleAlwaysFixCamera;

	public UIButton toggleIgnoreBackerFlag;

	public UIButton toggleRefIcon;

	public UIButton toggleToolNoPick;

	public UIButton toggleCompressSave;

	public UIButton toggledDntCancelIfZeroDamage;

	public UIButton toggleCacheEffect;

	public Slider sliderBrightness;

	public Slider sliderExtraHeight;

	public Slider sliderSleepSimHour;

	public Slider sliderSimBase;

	public override void OnInstantiate()
	{
		List<SkinRootStatic> mainSkins = EClass.ui.skins.mainSkins;
		ddSkin.SetList(config.test.idSkin, mainSkins, (SkinRootStatic a, int b) => a.Name, (int a, SkinRootStatic b) =>
		{
			config.test.idSkin = a;
			config.ApplySkin();
		});
		toggleDisableShake2.SetToggle(config.test.disableShake2, (bool on) =>
		{
			config.test.disableShake2 = on;
		});
		List<string> langs = new List<string> { "ani0", "ani1", "ani2", "ani3", "ani4" };
		List<string> langs2 = new List<string> { "0x", "1x", "2x", "5x", "10x" };
		toggleRefIcon.SetToggle(config.test.showRefIcon, (bool on) =>
		{
			config.test.showRefIcon = on;
			if (EClass.core.IsGameStarted)
			{
				LayerInventory.SetDirtyAll();
			}
		});
		buttonExtraToneMTP.SetOptions(config.test.extraToneMTP, langs2, (int i) =>
		{
			config.test.extraToneMTP = i;
			config.Apply();
		}, invoke: false, "extraToneMTP");
		buttonAnimeFrame.SetOptions(config.test.animeFrame, langs, (int i) =>
		{
			config.test.animeFrame = i;
			config.Apply();
		}, invoke: false, "animeFrame");
		buttonAnimeFramePCC.SetOptions(config.test.animeFramePCC, langs, (int i) =>
		{
			config.test.animeFramePCC = i;
			config.Apply();
		}, invoke: false, "animeFramePCC");
		toggleShowNumber.SetToggle(config.test.showNumbers, (bool on) =>
		{
			config.test.showNumbers = on;
		});
		toggleStackNumber.SetToggle(config.test.stackNumbers, (bool on) =>
		{
			config.test.stackNumbers = on;
		});
		toggleToolNoPick.SetToggle(config.test.toolNoPick, (bool on) =>
		{
			config.test.toolNoPick = on;
		});
		toggleCacheEffect.SetToggle(config.test.cacheEffect, (bool on) =>
		{
			config.test.cacheEffect = on;
			config.Apply();
		});
		toggleCompressSave.SetToggle(config.test.compressSave, (bool on) =>
		{
			config.test.compressSave = on;
		});
		toggledDntCancelIfZeroDamage.SetToggle(config.test.dontCancelIfZeroDamage, (bool on) =>
		{
			config.test.dontCancelIfZeroDamage = on;
		});
		toggleAlwaysRun.SetToggle(config.test.alwaysRun, (bool on) =>
		{
			config.test.alwaysRun = on;
		});
		toggleExTurn.SetToggle(config.test.extraTurnaround, (bool on) =>
		{
			config.test.extraTurnaround = on;
		});
		toggleExtraRace.SetToggle(config.test.extraRace, (bool on) =>
		{
			config.test.extraRace = on;
		});
		toggleExtraCancelMove.SetToggle(config.test.extraMoveCancel, (bool on) =>
		{
			config.test.extraMoveCancel = on;
		});
		toggleAAPortrait.SetToggle(config.test.aaPortraitFilter, (bool on) =>
		{
			config.test.aaPortraitFilter = on;
			config.Apply();
		});
		toggleBloom2.SetToggle(config.test.bloom2, (bool on) =>
		{
			config.test.bloom2 = on;
			config.Apply();
		});
		toggleBlockOnItem.SetToggle(config.test.allowBlockOnItem, (bool on) =>
		{
			config.test.allowBlockOnItem = on;
			config.Apply();
		});
		toggleAlwaysFixCamera.SetToggle(config.test.alwaysFixCamera, (bool on) =>
		{
			config.test.alwaysFixCamera = on;
		});
		toggleIgnoreBackerFlag.SetToggle(config.test.ignoreBackerDestoryFlag, (bool on) =>
		{
			config.test.ignoreBackerDestoryFlag = on;
		});
		toggleSeal.SetToggle(config.test.unsealWidgets, (bool on) =>
		{
			config.test.unsealWidgets = on;
			config.Apply();
			WidgetHotbar.RebuildPages();
		});
		SetSlider(sliderBrightness, config.test.brightnessNight, (float a) =>
		{
			config.test.brightnessNight = a;
			config.ApplyGrading();
			if (EClass.core.IsGameStarted)
			{
				EClass.screen.RefreshGrading();
			}
			return Lang.Get("brightnessNight") + "(" + (int)(a + 100f) + "%)";
		});
		SetSlider(sliderExtraHeight, config.test.screenExtraHeight, (float a) =>
		{
			config.test.screenExtraHeight = (int)a;
			config.ApplyGrading();
			return Lang.Get("screenExtraHeight") + "(" + (int)a + ")";
		});
		SetSlider(sliderSleepSimHour, config.test.maxSleepSimHours / 24, (float a) =>
		{
			config.test.maxSleepSimHours = (int)a * 24;
			return Lang.Get("maxSleepSimHours") + "(" + (int)a + ")";
		});
		SetSlider(sliderSimBase, config.test.maxSimBases, (float a) =>
		{
			config.test.maxSimBases = (int)a;
			return Lang.Get("maxSimBases") + "(" + (int)a + ")";
		});
	}
}
