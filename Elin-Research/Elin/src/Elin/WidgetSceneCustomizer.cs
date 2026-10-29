using System.Collections.Generic;
using SFB;
using UnityEngine;
using UnityEngine.UI;

public class WidgetSceneCustomizer : Widget
{
	public UIDropdown ddLiquid;

	public UIDropdown ddRefraction;

	public UIDropdown ddOverlay;

	public UIDropdown ddLut;

	public List<LiquidProfile> liquids;

	public List<RefractionProfile> refractions;

	public List<OverlayProfile> overlays;

	public List<string> luts;

	public UIButton toggleGradientWater;

	public UIButton buttonColorPicker;

	public Slider sliderLutBlend;

	public Slider sliderLutBrightness;

	public Slider sliderLutContrast;

	public UISlider sliderLut;

	public override void OnActivate()
	{
		MapConfig conf = EMono._map.config;
		ddLiquid.SetList(conf.idLiquid, liquids, (LiquidProfile a, int b) => ((Object)a).name, (int a, LiquidProfile b) =>
		{
			if (conf.idLiquid != ((Object)b).name)
			{
				conf.idLiquid = ((Object)b).name;
				conf.colorLiquid = null;
				EMono.scene.ApplyZoneConfig();
			}
			RefreshColor();
		});
		ddRefraction.SetList(conf.idRefraction, refractions, (RefractionProfile a, int b) => ((Object)a).name, (int a, RefractionProfile b) =>
		{
			if (conf.idRefraction != ((Object)b).name)
			{
				conf.idRefraction = ((Object)b).name;
				EMono.scene.ApplyZoneConfig();
			}
		});
		ddLut.SetList(conf.idLut, luts, (string a, int b) => a, (int a, string b) =>
		{
			if (conf.idLut != b)
			{
				conf.idLut = b;
				EMono.scene.ApplyZoneConfig();
			}
		});
		sliderLutBlend.SetSlider(conf.lutBlend, (float a) =>
		{
			conf.lutBlend = a;
			EMono.scene.ApplyZoneConfig();
			return Lang.Get("lutBlend") + "(" + (int)(a * 100f) + "%)";
		});
		sliderLutBrightness.SetSlider(conf.lutBrightness, (float a) =>
		{
			conf.lutBrightness = a;
			EMono.scene.ApplyZoneConfig();
			return Lang.Get("lutBrightness") + "(" + (int)(a * 100f) + "%)";
		});
		sliderLutContrast.SetSlider(conf.lutContrast, (float a) =>
		{
			conf.lutContrast = a;
			EMono.scene.ApplyZoneConfig();
			return Lang.Get("lutContrast") + "(" + (int)(a * 100f) + "%)";
		});
		List<Texture2D> list = new List<Texture2D>(Resources.LoadAll<Texture2D>("Scene/Profile/Lut/"));
		list.Insert(0, null);
		sliderLut.SetList(list.Find((Texture2D a) => (!((Object)(object)a == (Object)null)) ? (conf.idLut == ((Object)a).name) : (conf.idLut == "None")), list, (int a, Texture2D b) =>
		{
			conf.idLut = (((Object)(object)b == (Object)null) ? "None" : ((Object)b).name);
			EMono.scene.ApplyZoneConfig();
		}, (Texture2D a) => (!((Object)(object)a == (Object)null)) ? ((Object)a).name : "None");
		RefreshColor();
	}

	public void ShowPicker()
	{
		//IL_0059: Unknown result type (might be due to invalid IL or missing references)
		//IL_0052: Unknown result type (might be due to invalid IL or missing references)
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		MapConfig conf = EMono._map.config;
		LiquidProfile prof = LiquidProfile.Get(conf.idLiquid);
		EMono.ui.AddLayer<LayerColorPicker>().SetColor(conf.colorLiquid?.Get() ?? prof.modColor, prof.modColor, (PickerState state, Color c) =>
		{
			//IL_0006: Unknown result type (might be due to invalid IL or missing references)
			//IL_001a: Unknown result type (might be due to invalid IL or missing references)
			prof.Apply(c);
			switch (state)
			{
			case PickerState.Confirm:
				conf.colorLiquid = new SerializableColor(c);
				RefreshColor();
				break;
			case PickerState.Cancel:
				EMono.scene.ApplyZoneConfig();
				break;
			}
		});
	}

	public void RefreshColor()
	{
		//IL_0030: Unknown result type (might be due to invalid IL or missing references)
		//IL_0029: Unknown result type (might be due to invalid IL or missing references)
		//IL_0035: Unknown result type (might be due to invalid IL or missing references)
		//IL_004d: Unknown result type (might be due to invalid IL or missing references)
		LiquidProfile liquidProfile = LiquidProfile.Get(EMono._map.config.idLiquid);
		Color color = EMono._map.config.colorLiquid?.Get() ?? liquidProfile.modColor;
		color.a = 1f;
		((Graphic)buttonColorPicker.icon).color = color;
	}

	public void OnClickSave()
	{
		EMono.core.WaitForEndOfFrame(() =>
		{
			string text = StandaloneFileBrowser.SaveFilePanel("Save Zone Config", CorePath.SceneCustomizerSave, "new zone config", "json");
			if (!string.IsNullOrEmpty(text))
			{
				IO.SaveFile(text, EMono._map.config);
			}
		});
	}

	public void OnClickLoad()
	{
		EMono.core.WaitForEndOfFrame(() =>
		{
			string[] array = StandaloneFileBrowser.OpenFilePanel("Load Zone Config", CorePath.SceneCustomizerSave, "json", multiselect: false);
			if (array.Length != 0)
			{
				EMono._map.config = IO.LoadFile<MapConfig>(array[0]);
				Reactivate();
			}
		});
	}

	public void OnClickReset()
	{
		EMono._map.config = new MapConfig();
		Reactivate();
	}
}
