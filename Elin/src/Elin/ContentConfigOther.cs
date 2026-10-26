using System;
using System.IO;
using SFB;
using UnityEngine;
using UnityEngine.UI;

public class ContentConfigOther : ContentConfig
{
	public UIButton toggleNoCensor;

	public UIButton toggleRunBackground;

	public UIButton toggleMuteBackground;

	public UIButton toggleTest;

	public UIButton toggleAltInv;

	public UIButton toggleAltAbility;

	public UIButton buttonBackerCode;

	public UIButton buttonWallPaper;

	public UIButton toggleSyncMod;

	public UIButton toggleDisableMods;

	public UIButton toggleExceptionPopup;

	public UIDropdown ddSnap;

	public UIDropdown ddDivider;

	public Slider sliderMissClick;

	public Slider sliderBGMInterval;

	public UIText textBackerCode;

	public override void OnInstantiate()
	{
		ddSnap.SetList((int)config.fix.snapType, Util.EnumToList<CoreConfig.ScreenSnapType>(), (CoreConfig.ScreenSnapType a, int b) => a.ToString().lang(), (int a, CoreConfig.ScreenSnapType b) =>
		{
			config.fix.snapType = b;
		});
		ddDivider.SetList((int)config.fix.divider, Util.EnumToList<CameraSupport.Divider>(), (CameraSupport.Divider a, int b) => a.ToString().lang(), (int a, CameraSupport.Divider b) =>
		{
			config.fix.divider = b;
			EClass.core.screen.RefreshScreenSize();
		});
		SetSlider(sliderMissClick, config.other.antiMissClick, (float a) =>
		{
			config.other.antiMissClick = (int)a;
			EInput.antiMissClick = 0.1f * a;
			return Lang.Get("antiMissClick") + "(" + 0.1f * a + "s)";
		});
		SetSlider(sliderBGMInterval, config.other.bgmInterval, (float a) =>
		{
			config.other.bgmInterval = (int)a;
			config.ApplyVolume();
			return Lang.Get("bgmInterval") + "(" + a * 5f + "sec)";
		});
		toggleSyncMod.SetToggle(config.other.syncMods, (bool on) =>
		{
			config.other.syncMods = on;
		});
		toggleDisableMods.SetToggle(config.other.disableMods, (bool on) =>
		{
			config.other.disableMods = on;
		});
		toggleExceptionPopup.SetToggle(config.other.exceptionPopup2, (bool on) =>
		{
			config.other.exceptionPopup2 = on;
		});
		toggleNoCensor.SetToggle(config.other.noCensor, (bool on) =>
		{
			config.other.noCensor = on;
			config.Apply();
		});
		toggleRunBackground.SetToggle(config.other.runBackground, (bool on) =>
		{
			config.other.runBackground = on;
			config.Apply();
		});
		toggleMuteBackground.SetToggle(config.other.muteBackground, (bool on) =>
		{
			config.other.muteBackground = on;
			config.Apply();
		});
		toggleAltInv.SetToggle(config.game.altInv, (bool on) =>
		{
			config.game.altInv = on;
			EClass.ui.layerFloat.RemoveLayers(removeImportant: true);
		});
		toggleAltAbility.SetToggle(config.game.altAbility, (bool on) =>
		{
			config.game.altAbility = on;
			EClass.ui.layerFloat.RemoveLayers(removeImportant: true);
		});
		toggleTest.SetToggle(config.other.showTestOptions, (bool on) =>
		{
			config.other.showTestOptions = on;
			EClass.ui.GetLayer<LayerConfig>().Close();
			EClass.ui.AddLayer<LayerConfig>();
		});
		((Component)(object)buttonWallPaper).SetActive(config.HasBackerRewardCode());
		RefreshRewardCode();
	}

	public void OpenLog()
	{
		Util.ShowExplorer(CorePath.RootSave);
	}

	public void OoenConfigFolder()
	{
		Util.ShowExplorer(CorePath.RootSave + "config.txt");
	}

	public void OpenPackage()
	{
		Util.ShowExplorer(CorePath.rootMod + "_Elona");
	}

	public void OpenUser()
	{
		Util.ShowExplorer(CorePath.user + "PCC");
	}

	public void ResetWindows()
	{
		Dialog.YesNo("dialogResetWindow", () =>
		{
			Window.dictData.Clear();
		});
	}

	public void OpenBackerCodeInput()
	{
		Dialog.InputName("dialogBackerCode", "", (bool cancel, string text) =>
		{
			if (!cancel)
			{
				if (ElinEncoder.IsValid(text))
				{
					config.rewardCode = text;
					SE.Change();
					EClass.ui.GetLayer<LayerConfig>().Close();
					EClass.ui.AddLayer<LayerConfig>();
				}
				else
				{
					Dialog.Ok("invalidRewardCode".lang(text));
				}
			}
		});
	}

	public void OnClickDownloadWallpaper()
	{
		EClass.core.WaitForEndOfFrame(() =>
		{
			string text = StandaloneFileBrowser.SaveFilePanel("Export Wallpaper", CorePath.RootData, "wallpaper", "zip");
			Debug.Log((object)text);
			if (!string.IsNullOrEmpty(text))
			{
				try
				{
					Object val = Resources.Load("Etc/wallpaper");
					TextAsset val2 = (TextAsset)(object)((val is TextAsset) ? val : null);
					Debug.Log((object)val2);
					File.WriteAllBytes(text, val2.bytes);
					EClass.ui.Say("umimyaaThankyou");
					SE.Play("godbless");
				}
				catch (Exception ex)
				{
					EClass.ui.Say(ex.Message);
				}
			}
		});
	}

	public void RefreshRewardCode()
	{
		((Selectable)buttonBackerCode).interactable = !config.HasBackerRewardCode() || EClass.debug.enable;
		if (config.HasBackerRewardCode())
		{
			buttonBackerCode.mainText.SetText("rewardCodeActive".lang());
		}
	}
}
