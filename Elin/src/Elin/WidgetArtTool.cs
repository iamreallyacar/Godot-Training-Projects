using UnityEngine;
using UnityEngine.UI;

public class WidgetArtTool : Widget
{
	public UISlider sliderSpeed;

	public UISlider sliderBrightness;

	public UISlider sliderLight;

	public UISlider sliderTime;

	public float zoom = 1f;

	public float hour = 12f;

	public CinemaConfig conf => EMono.player.cinemaConfig;

	public override void OnActivate()
	{
		_ = EMono.scene.camSupport;
		((Slider)(object)sliderSpeed).SetSlider(conf.speed, (float a) =>
		{
			conf.speed = (int)a;
			return "Speed (" + (int)a + ")";
		});
		((Slider)(object)sliderBrightness).SetSlider(conf.brightness, (float a) =>
		{
			conf.brightness = (int)a;
			return "Brightness (" + (int)a + "%)";
		});
		((Slider)(object)sliderLight).SetSlider(conf.light, (float a) =>
		{
			conf.light = (int)a;
			return "Light (" + (int)a + "%)";
		});
		GameDate d = EMono.world.date;
		((Slider)(object)sliderTime).SetSlider(d.hour, (float a) =>
		{
			Weather.Condition currentCondition = EMono.world.weather.CurrentCondition;
			if (d.hour != (int)a)
			{
				d.hour = (int)a - 1;
				d.AdvanceHour();
				EMono.world.weather.SetCondition(currentCondition);
			}
			EMono._map.RefreshFOV(EMono.pc.pos.x, EMono.pc.pos.z, 20, recalculate: true);
			EMono.screen.RefreshAll();
			return "Time (" + d.hour + ")";
		}, notify: false);
		((Component)(object)sliderTime).SetActive(EMono.debug.enable);
		((Component)(object)this).RebuildLayout(recursive: true);
	}

	public void Reset()
	{
		EMono.player.cinemaConfig = new CinemaConfig();
		((Slider)sliderBrightness).value = conf.brightness;
		((Slider)sliderLight).value = conf.light;
		((Slider)sliderSpeed).value = conf.speed;
	}
}
