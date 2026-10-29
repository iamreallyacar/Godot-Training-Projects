using System;
using UnityEngine;

public class BaseGameScreen : EMono
{
	public class FocusOption
	{
		public Point pos;

		public float speed = 2f;

		public bool linear = true;

		public bool player;
	}

	private readonly int _BackDrawPower = Shader.PropertyToID("_BackDrawPower");

	private readonly int _Snow = Shader.PropertyToID("_Snow");

	private readonly int _SkyLevel = Shader.PropertyToID("_SkyLevel");

	private readonly int _NightRate = Shader.PropertyToID("_NightRate");

	private readonly int _ViewHeight = Shader.PropertyToID("_ViewHeight");

	private readonly int _FogStrength = Shader.PropertyToID("_FogStrength");

	private readonly int _FogColor = Shader.PropertyToID("_FogColor");

	private readonly int _FowColor = Shader.PropertyToID("_FowColor");

	private readonly int _SunColor = Shader.PropertyToID("_SunColor");

	private readonly int _SeaColor = Shader.PropertyToID("_SeaColor");

	private readonly int _SkyColor = Shader.PropertyToID("_SkyColor");

	private readonly int _SkyBGColor = Shader.PropertyToID("_SkyBGColor");

	private readonly int _Offset = Shader.PropertyToID("_Offset");

	private readonly int _Zoom = Shader.PropertyToID("_Zoom");

	private readonly int _LightPower = Shader.PropertyToID("_LightPower");

	private readonly int _AnimeSpeedGlobal = Shader.PropertyToID("_AnimeSpeedGlobal");

	private readonly int _ScreenFlash = Shader.PropertyToID("_ScreenFlash");

	public float SharpenAmount;

	public float camSpeed2;

	public float heightLight;

	public float pushbackSpeed;

	public Vector2 snapSize;

	public Vector2 tileSize;

	public Vector2 tileAlign;

	public Vector2 tileWorldSize;

	public Vector2 tileViewSize;

	public Vector3 tileWeight;

	public Vector3 focusFix;

	public Vector3 tileOffsetHeight;

	public Vector3 tileWeightHeight;

	public Vector3 planeAngle;

	public Vector3 planeSpeed;

	public Vector2 paddings;

	public Vector2 paddingOffset;

	public Vector3 lastPos;

	public Rect mapLimit;

	[Space]
	public float Zoom;

	[Space]
	public float nextMove;

	[Space]
	public float focusSpeed;

	[Space]
	public float focusSpeedSlow;

	[Space]
	public float focusSpeedSlow2;

	public int width;

	public int height;

	public int scrollX;

	public int scrollY;

	public int moonLevel;

	public BaseTileMap tileMap;

	public BaseTileSelector tileSelector;

	public ScreenGuide guide;

	public Grid grid;

	public MeshRenderer overlayShadow;

	public PCOrbit pcOrbit;

	[NonSerialized]
	public float forcePrecision;

	[NonSerialized]
	public bool isCameraMoving;

	[NonSerialized]
	public FocusOption focusOption;

	[NonSerialized]
	public Vector3? focusPos;

	[NonSerialized]
	public Vector3 position;

	protected Vector3 camPos;

	protected Vector3 pushBack;

	public float screenFixX;

	public float screenFixX2;

	public float screenFixX3;

	public float screenFixX4;

	public float screenFixY;

	public float screenFixY2;

	public float screenFixY3;

	public float screenFixY4;

	private Vector3 _camPos;

	private Point _randomPoint = new Point();

	[NonSerialized]
	public bool instantFocus;

	public int targetZoomIndex;

	public float targetZoom = 0.5f;

	public float zoomTimer;

	public Vector3 zoomPos;

	public bool fixFocus => EMono.scene.actionMode?.FixFocus ?? false;

	public virtual float TargetZoom => EMono.scene.actionMode.TargetZoom;

	protected CameraSupport camSupport => EMono.scene.camSupport;

	protected Transform transFocus => EMono.scene.transFocus;

	public virtual float SkyRate => Mathf.Clamp((1.2f - Zoom) * 2f - (EMono._zone.IsSnowCovered ? 0.38f : 0f), 0f, 2f);

	public virtual float ViewHeight => SkyRate * 10f + 5f;

	public virtual bool IsGameScreen => true;

	public virtual bool IsLocalMap => false;

	public void Activate()
	{
		//IL_013f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0144: Unknown result type (might be due to invalid IL or missing references)
		//IL_014f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0154: Unknown result type (might be due to invalid IL or missing references)
		//IL_015f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0164: Unknown result type (might be due to invalid IL or missing references)
		//IL_0199: Unknown result type (might be due to invalid IL or missing references)
		//IL_019e: Unknown result type (might be due to invalid IL or missing references)
		if (!((Object)(object)EMono.core.screen == (Object)(object)this))
		{
			if ((Object)(object)EMono.core.screen != (Object)null)
			{
				EMono.core.screen.Deactivate();
			}
			SetUnitSize();
			EMono.core.screen = this;
			Point._screen = this;
			((Component)this).gameObject.SetActive(true);
			((Component)(object)EMono.scene.flock).SetActive(IsLocalMap);
			((Component)(object)EMono.scene.fireflyNight).SetActive(IsLocalMap);
			((Component)(object)EMono.scene.firefly).SetActive(IsLocalMap);
			((Component)(object)EMono.scene.star).SetActive(IsLocalMap);
			((Component)(object)EMono.scene.sfxRain).SetActive(IsGameScreen);
			((Component)(object)EMono.scene.sfxSea).SetActive(IsGameScreen);
			((Component)(object)EMono.scene.sfxWind).SetActive(IsGameScreen);
			((Component)(object)EMono.scene.sfxFire).SetActive(IsGameScreen);
			((Component)(object)EMono.scene.sfxUnderwater).SetActive(IsLocalMap && EMono.core.IsGameStarted && EMono._zone.IsUnderwater);
			OnActivate();
			MainModule main = EMono.scene.rain.main;
			MainModule main2 = EMono.scene.snow.main;
			MainModule main3 = EMono.scene.ether.main;
			bool flag = (main3.prewarm = true);
			bool prewarm = (main2.prewarm = flag);
			main.prewarm = prewarm;
			ParticleSystem[] blossoms = EMono.scene.blossoms;
			for (int i = 0; i < blossoms.Length; i++)
			{
				MainModule main4 = blossoms[i].main;
				main4.prewarm = true;
			}
			if (Object.op_Implicit((Object)(object)overlayShadow))
			{
				((Component)(object)overlayShadow).SetActive(Object.op_Implicit((Object)(object)EMono.scene.profile.matOverlay));
				((Renderer)overlayShadow).sharedMaterial = EMono.scene.profile.matOverlay;
			}
			EMono.scene.camSupport.grading.material = EMono.scene.profile.matGrading;
			if (IsGameScreen)
			{
				EMono.scene.OnChangeHour();
				EMono.scene.ApplyZoneConfig();
				RefreshAll();
				tileMap.OnActivate(this);
				WidgetHotbar.RefreshHighlights();
			}
			else if (EMono.core.config != null)
			{
				EMono.core.config.RefreshUIBrightness();
			}
		}
	}

	public virtual void OnActivate()
	{
	}

	public void Deactivate()
	{
		OnDeactivate();
		((Component)this).gameObject.SetActive(false);
		EMono.core.screen = null;
	}

	public virtual void OnDeactivate()
	{
	}

	public virtual void SetUnitSize()
	{
	}

	public virtual void OnEndPlayerTurn()
	{
	}

	public void Draw()
	{
		//IL_00d9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00de: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f5: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ec: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fd: Unknown result type (might be due to invalid IL or missing references)
		//IL_01fb: Unknown result type (might be due to invalid IL or missing references)
		//IL_0200: Unknown result type (might be due to invalid IL or missing references)
		//IL_0205: Unknown result type (might be due to invalid IL or missing references)
		//IL_0208: Unknown result type (might be due to invalid IL or missing references)
		//IL_020a: Unknown result type (might be due to invalid IL or missing references)
		if (!IsGameScreen)
		{
			return;
		}
		if (Zoom != targetZoom)
		{
			bool flag = EMono.scene.actionMode == ActionMode.Bird;
			CoreConfig.CameraConfig camera = EMono.core.config.camera;
			float num = camera.zoomSpeed * (flag ? 0.05f : (camera.linearZoom ? 2f : 1f)) * Core.delta;
			zoomTimer += num * 0.3f;
			float num2 = ((flag || !camera.linearZoom) ? num : zoomTimer);
			float num3 = Mathf.Lerp(EMono.screen.Zoom, targetZoom, num2);
			if (Mathf.Abs(num3 - targetZoom) < (flag ? 0.0005f : 0.003f))
			{
				num3 = targetZoom;
			}
			if (camera.zoomToMouse && zoomPos != Vector3.zero)
			{
				position = Vector3.Lerp(position, zoomPos, num2);
			}
			EMono.core.config.ApplyZoom(num3);
		}
		RenderObject.gameSpeed = EMono.scene.actionMode.gameSpeed;
		RenderObject.gameDelta = Core.gameDeltaNoPause;
		if (EMono.pc.currentZone == EMono._zone && !EMono._zone.IsRegion && focusOption == null && !focusPos.HasValue && !Object.op_Implicit((Object)(object)transFocus) && fixFocus && (instantFocus || !EMono.core.config.camera.smoothFollow))
		{
			if (Zoom != targetZoom)
			{
				EMono.core.config.ApplyZoom(TargetZoom);
			}
			Vector3 val = (EMono.pc.isSynced ? EMono.player.position : EMono.pc.pos.Position()) + focusFix;
			position = val;
			scrollX = Mathf.FloorToInt(position.x / tileWorldSize.x) - width / 2 + (int)paddingOffset.x;
			scrollY = Mathf.FloorToInt(position.y / tileWorldSize.y) - height / 4 + (int)paddingOffset.y;
		}
		tileMap.Draw();
		if (instantFocus)
		{
			instantFocus = false;
		}
		RefreshPosition();
		if (EMono.game.activeZone != null)
		{
			for (int num4 = EMono._map.pointAnimes.Count - 1; num4 >= 0; num4--)
			{
				if (EMono._map.pointAnimes[num4].Update())
				{
					EMono._map.pointAnimes.RemoveAt(num4);
				}
			}
		}
		UpdateShaders(EMono.scene.timeRatio);
		if (Scene.skipAnime)
		{
			EffectManager.Instance.KillAll();
			Scene.skipAnime = false;
		}
		EffectManager.Instance.UpdateEffects();
		FlockController flock = EMono.scene.flock;
		int visible;
		if (targetZoom <= 1.25f)
		{
			Room room = EMono.pc.pos.cell.room;
			visible = ((room == null || !room.HasRoof) ? 1 : 0);
		}
		else
		{
			visible = 0;
		}
		flock.UpdateVisible((byte)visible != 0);
		if (EMono.pc.isSynced && Object.op_Implicit((Object)(object)EMono.pc.renderer.orbit))
		{
			EMono.pc.renderer.orbit.Refresh();
		}
	}

	public void UpdateShaders(float time = 0f)
	{
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c9: Unknown result type (might be due to invalid IL or missing references)
		//IL_017a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0123: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ab: Unknown result type (might be due to invalid IL or missing references)
		//IL_019d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0137: Unknown result type (might be due to invalid IL or missing references)
		//IL_0143: Unknown result type (might be due to invalid IL or missing references)
		//IL_0148: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d9: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f0: Unknown result type (might be due to invalid IL or missing references)
		//IL_0161: Unknown result type (might be due to invalid IL or missing references)
		//IL_0229: Unknown result type (might be due to invalid IL or missing references)
		//IL_0233: Unknown result type (might be due to invalid IL or missing references)
		//IL_0217: Unknown result type (might be due to invalid IL or missing references)
		//IL_0221: Unknown result type (might be due to invalid IL or missing references)
		//IL_0238: Unknown result type (might be due to invalid IL or missing references)
		//IL_0292: Unknown result type (might be due to invalid IL or missing references)
		//IL_02a6: Unknown result type (might be due to invalid IL or missing references)
		//IL_02ab: Unknown result type (might be due to invalid IL or missing references)
		//IL_02d0: Unknown result type (might be due to invalid IL or missing references)
		//IL_02c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_02d5: Unknown result type (might be due to invalid IL or missing references)
		SceneProfile profile = EMono.scene.profile;
		SceneColorProfile color = profile.color;
		SceneLightProfile light = profile.light;
		Color val = color.fog.Evaluate(time);
		float num = light.nightRatioCurve.Evaluate(time);
		Shader.SetGlobalFloat(_Snow, EMono._zone.IsSnowCovered ? 1f : 0f);
		Shader.SetGlobalFloat(_BackDrawPower, (float)((!ActionMode.Cinema.IsActive) ? EMono.game.config.backDrawAlpha : 0));
		Shader.SetGlobalFloat(_SkyLevel, SkyRate);
		Shader.SetGlobalFloat(_NightRate, num);
		Shader.SetGlobalFloat(_ViewHeight, ViewHeight);
		Shader.SetGlobalFloat(_FogStrength, val.a * 0.1f);
		Shader.SetGlobalColor(_FogColor, val);
		FowProfile fowProfile = EMono._zone.biome.fowProfile;
		if (Object.op_Implicit((Object)(object)EMono._map.fowProfile))
		{
			fowProfile = EMono._map.fowProfile;
		}
		if (Object.op_Implicit((Object)(object)fowProfile))
		{
			switch (fowProfile.type)
			{
			case FOWType.Color:
				Shader.SetGlobalColor(_FowColor, fowProfile.color);
				break;
			case FOWType.ColorAdd:
				Shader.SetGlobalColor(_FowColor, fowProfile.color * color.fow.Evaluate(time));
				break;
			default:
				Shader.SetGlobalColor(_FowColor, color.fow.Evaluate(time));
				break;
			}
		}
		else
		{
			Shader.SetGlobalColor(_FowColor, color.fow.Evaluate(time));
		}
		Shader.SetGlobalColor(_SunColor, EMono._zone.IsSnowCovered ? color.sunSnow.Evaluate(time) : color.sun.Evaluate(time));
		Shader.SetGlobalColor(_SeaColor, color.sea.Evaluate(time));
		Shader.SetGlobalColor(_SkyColor, color.sky.Evaluate(time));
		Shader.SetGlobalColor(_SkyBGColor, color.skyBG.Evaluate(time));
		Shader.SetGlobalVector(_Offset, Vector4.op_Implicit(EMono.core.config.camera.extendZoomMin ? (position * 0.3f) : (position * 0.5f)));
		Shader.SetGlobalFloat(_Zoom, Zoom);
		Shader.SetGlobalFloat(_LightPower, light.lightPower.Evaluate(time) * light.lightPowerMod);
		Shader.SetGlobalFloat(_AnimeSpeedGlobal, (float)EMono.game.config.animeSpeed);
		Shader.SetGlobalColor(_ScreenFlash, ScreenFlash.currentColor);
		MainModule main = EMono.scene.godray.main;
		main.startColor = MinMaxGradient.op_Implicit(EMono._zone.IsSnowCovered ? color.godraySnow.Evaluate(time) : color.godray.Evaluate(time));
		camSupport.grading.vignettePower = light.vignetteCurve.Evaluate(time);
		camSupport.grading.UpdateVignette(0f);
		camSupport.bloom.threshold = light.bloomCurve.Evaluate(time);
		camSupport.beautify.bloomIntensity = light.bloomCurve2.Evaluate(time);
	}

	public virtual void OnChangeHour()
	{
	}

	public virtual void RefreshPosition()
	{
		//IL_0050: Unknown result type (might be due to invalid IL or missing references)
		//IL_0056: Unknown result type (might be due to invalid IL or missing references)
		//IL_005b: Unknown result type (might be due to invalid IL or missing references)
		//IL_003a: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d2: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e8: Unknown result type (might be due to invalid IL or missing references)
		//IL_0203: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fb: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f2: Unknown result type (might be due to invalid IL or missing references)
		//IL_0060: Unknown result type (might be due to invalid IL or missing references)
		//IL_00aa: Unknown result type (might be due to invalid IL or missing references)
		//IL_00af: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c6: Unknown result type (might be due to invalid IL or missing references)
		//IL_0082: Unknown result type (might be due to invalid IL or missing references)
		//IL_0087: Unknown result type (might be due to invalid IL or missing references)
		//IL_0099: Unknown result type (might be due to invalid IL or missing references)
		//IL_009e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0388: Unknown result type (might be due to invalid IL or missing references)
		//IL_038d: Unknown result type (might be due to invalid IL or missing references)
		//IL_011f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0116: Unknown result type (might be due to invalid IL or missing references)
		//IL_069c: Unknown result type (might be due to invalid IL or missing references)
		//IL_06c1: Unknown result type (might be due to invalid IL or missing references)
		//IL_06cb: Unknown result type (might be due to invalid IL or missing references)
		//IL_06d0: Unknown result type (might be due to invalid IL or missing references)
		//IL_0134: Unknown result type (might be due to invalid IL or missing references)
		//IL_0145: Unknown result type (might be due to invalid IL or missing references)
		//IL_02ad: Unknown result type (might be due to invalid IL or missing references)
		//IL_02a1: Unknown result type (might be due to invalid IL or missing references)
		//IL_0164: Unknown result type (might be due to invalid IL or missing references)
		//IL_015b: Unknown result type (might be due to invalid IL or missing references)
		//IL_02b3: Unknown result type (might be due to invalid IL or missing references)
		//IL_02b8: Unknown result type (might be due to invalid IL or missing references)
		//IL_02bd: Unknown result type (might be due to invalid IL or missing references)
		//IL_0175: Unknown result type (might be due to invalid IL or missing references)
		//IL_017a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0180: Unknown result type (might be due to invalid IL or missing references)
		//IL_04ea: Unknown result type (might be due to invalid IL or missing references)
		//IL_04f0: Unknown result type (might be due to invalid IL or missing references)
		//IL_04f5: Unknown result type (might be due to invalid IL or missing references)
		//IL_04fb: Unknown result type (might be due to invalid IL or missing references)
		//IL_0500: Unknown result type (might be due to invalid IL or missing references)
		//IL_050a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0515: Unknown result type (might be due to invalid IL or missing references)
		//IL_051a: Unknown result type (might be due to invalid IL or missing references)
		//IL_051f: Unknown result type (might be due to invalid IL or missing references)
		//IL_02c7: Unknown result type (might be due to invalid IL or missing references)
		//IL_02c8: Unknown result type (might be due to invalid IL or missing references)
		//IL_019f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0196: Unknown result type (might be due to invalid IL or missing references)
		//IL_0335: Unknown result type (might be due to invalid IL or missing references)
		//IL_0336: Unknown result type (might be due to invalid IL or missing references)
		//IL_02e7: Unknown result type (might be due to invalid IL or missing references)
		//IL_02ec: Unknown result type (might be due to invalid IL or missing references)
		//IL_0328: Unknown result type (might be due to invalid IL or missing references)
		//IL_032d: Unknown result type (might be due to invalid IL or missing references)
		//IL_035c: Unknown result type (might be due to invalid IL or missing references)
		if (EMono.pc.currentZone != EMono._zone)
		{
			return;
		}
		if (focusOption != null)
		{
			Vector3 val = (focusOption.player ? (EMono.pc.pos.Position() + focusFix) : focusOption.pos.PositionCenter());
			val.z = position.z;
			if (focusOption.linear)
			{
				position = Vector3.MoveTowards(position, val, focusOption.speed * Core.delta);
			}
			else
			{
				position = Vector3.Lerp(position, val, focusOption.speed * Core.delta);
			}
		}
		else if (focusPos.HasValue)
		{
			focusPos = new Vector3((focusPos ?? position).x, (focusPos ?? position).y, position.z);
			position = Vector3.Lerp(position, focusPos ?? position, focusSpeedSlow * Core.delta);
			if (Vector3.Distance(position, focusPos ?? position) < 0.1f)
			{
				focusPos = null;
			}
		}
		else if (Object.op_Implicit((Object)(object)transFocus))
		{
			pushBack = Vector3.zero;
			position.x = transFocus.position.x;
			position.y = transFocus.position.y;
		}
		else if (fixFocus)
		{
			float z = position.z;
			targetZoom = TargetZoom;
			for (int i = 0; i < EMono.core.config.camera.listZoom.Length; i++)
			{
				if (targetZoom == EMono.core.config.camera.listZoom[i])
				{
					targetZoomIndex = i;
				}
			}
			Vector3 val2 = (EMono.pc.isSynced ? EMono.player.position : EMono.pc.pos.Position()) + focusFix;
			if (instantFocus)
			{
				position = val2;
			}
			else if (EMono.core.config.camera.smoothFollow)
			{
				position = Vector3.Lerp(position, val2, focusSpeed * Core.delta * Mathf.Lerp(0.2f, 1f, 1f - Mathf.Clamp(ActionMode.Adv.rightMouseTimer, 0f, 1f)));
			}
			else
			{
				position = val2;
			}
			position.z = z;
			((Component)pcOrbit).transform.position = EMono.pc.renderer.position;
		}
		else
		{
			if (ActionMode.Adv.IsActive)
			{
				targetZoom = ActionMode.Adv.TargetZoom;
			}
			pushBack = Vector3.zero;
			int num = scrollX - scrollY;
			int num2 = scrollY + scrollX;
			if ((float)num * Zoom <= mapLimit.x)
			{
				pushBack.x = mapLimit.x - (float)num * Zoom;
			}
			if ((float)num2 * Zoom <= mapLimit.y)
			{
				pushBack.y = mapLimit.y - (float)num2 * Zoom;
			}
			if ((float)num >= (float)EMono._map.Size + mapLimit.width - (float)(width / 2) * Zoom)
			{
				pushBack.x = (float)EMono._map.Size + mapLimit.width - (float)(width / 2) * Zoom - (float)num;
			}
			if ((float)num2 >= (float)EMono._map.Size + mapLimit.height - (float)(height / 2) * Zoom)
			{
				pushBack.y = (float)EMono._map.Size + mapLimit.height - (float)(height / 2) * Zoom - (float)num2;
			}
			position += Quaternion.Euler(planeAngle) * pushBack * Core.delta * pushbackSpeed;
		}
		scrollX = Mathf.FloorToInt(position.x / tileWorldSize.x) - width / 2 + (int)paddingOffset.x;
		scrollY = Mathf.FloorToInt(position.y / tileWorldSize.y) - height / 4 + (int)paddingOffset.y;
		if (lastPos.x != (float)scrollX || lastPos.y != (float)scrollY)
		{
			lastPos.x = scrollX;
			lastPos.y = scrollY;
		}
		camPos.x = position.x;
		camPos.y = position.y;
		SnapScreen(ref camPos, Zoom);
		camPos.z = -500f;
		_camPos.x = camPos.x + screenFixX2 + screenFixX4;
		_camPos.y = camPos.y + screenFixY2 + screenFixY4;
		_camPos.z = camPos.z;
		((Component)EMono.scene.cam).transform.localPosition = _camPos;
		camPos.z = 0f;
		EMono.scene.transAudio.position = camPos + EMono.scene.posAudioListener;
		if (Object.op_Implicit((Object)(object)WidgetMinimap.Instance))
		{
			WidgetMinimap.Instance.OnUpdate();
		}
	}

	public void RefreshAll()
	{
		//IL_00d8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00dd: Unknown result type (might be due to invalid IL or missing references)
		RefreshScreenSize();
		bool indoor = EMono._map.config.indoor;
		ScreenGrading grading = camSupport.grading;
		((Component)(object)EMono.scene.flock).SetActive(!indoor);
		if (indoor)
		{
			grading.material.DisableKeyword("CLOUD_ON");
		}
		else
		{
			grading.material.EnableKeyword("CLOUD_ON");
		}
		if (EMono.core.config.graphic.floorEx)
		{
			EMono.scene.matFloorEx.EnableKeyword("EX_ON");
		}
		else
		{
			EMono.scene.matFloorEx.DisableKeyword("EX_ON");
		}
		grading.profile.vignette.enable = EMono.scene.profile.light.vignette;
		grading.profile.vignette.vignetteColor = EMono.scene.profile.light.vignetteColor;
		RefreshSky();
		RefreshTilt();
	}

	public void RefreshScreenSize()
	{
		//IL_010c: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01bd: Unknown result type (might be due to invalid IL or missing references)
		//IL_01cd: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e1: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e6: Unknown result type (might be due to invalid IL or missing references)
		//IL_01eb: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ed: Unknown result type (might be due to invalid IL or missing references)
		//IL_0207: Unknown result type (might be due to invalid IL or missing references)
		//IL_022f: Unknown result type (might be due to invalid IL or missing references)
		//IL_012f: Unknown result type (might be due to invalid IL or missing references)
		Zoom = EMono.scene.camSupport.Zoom;
		width = (int)((float)Screen.width / tileSize.x / Zoom) + (int)paddings.x + 2 + EMono.core.config.test.screenExtraWidth;
		height = (int)((float)Screen.height / (tileSize.y / 2f) / Zoom) + (int)paddings.y + 4 + EMono.core.config.test.screenExtraHeight;
		camSupport.divier = EMono.core.config.fix.divider;
		camSupport.ResizeCameraToPixelPerfect();
		Vector3 localScale = new Vector3(EMono.scene.cam.orthographicSize * ((float)Screen.width / (float)Screen.height) * 2.5f, EMono.scene.cam.orthographicSize * 2.5f, 1f);
		if (EMono.core.IsGameStarted)
		{
			((Component)EMono.scene.skyBG).transform.localScale = localScale;
			float num = ((ActionMode.IsAdv || Zoom >= 1f || EMono._map.IsIndoor) ? 0f : (0.4f / Zoom));
			if (EMono.world.weather.CurrentCondition == Weather.Condition.SnowHeavy)
			{
				num += 0.8f;
			}
			if (!EMono.player.simulatingZone)
			{
				EMono.scene.sfxWind.SetVolume(Mathf.Min(num, 1f));
			}
		}
		Vector3 val = ((Component)EMono.scene.cam).transform.position;
		((Component)EMono.scene.cam).transform.position = Vector3.zero;
		Vector3 val2 = EMono.scene.cam.WorldToScreenPoint(Vector3.zero);
		screenFixX2 = val2.x % screenFixX * screenFixX3;
		screenFixY2 = val2.y % screenFixY * screenFixY3;
		((Component)EMono.scene.cam).transform.position = val;
	}

	public Point GetRandomPoint()
	{
		int num = EMono.screen.scrollX - EMono.screen.scrollY + width / 2 - (height / 2 + 1) / 2;
		int num2 = EMono.screen.scrollY + EMono.screen.scrollX + width / 2 + height / 2 / 2;
		num = num - 20 + EMono.rnd(40);
		num2 = num2 - 20 + EMono.rnd(40);
		return _randomPoint.Set(num, num2);
	}

	public void RefreshSky()
	{
		CoreConfig.GraphicSetting graphic = EMono.core.config.graphic;
		bool indoor = EMono._map.config.indoor;
		EMono.scene.firefly.baseParticleCount = graphic.fireflyCount;
		EMono.scene.fireflyNight.baseParticleCount = graphic.fireflyCount * 10;
		EMono.scene.star.baseParticleCount = graphic.starCount;
		((Renderer)((Component)EMono.scene.star).gameObject.GetComponent<ParticleSystemRenderer>()).enabled = EMono.world.date.IsNight;
		((Component)(object)EMono.scene.star).SetActive(IsLocalMap && !indoor);
		((Component)(object)EMono.scene.firefly).SetActive(IsLocalMap && graphic.firefly && !indoor);
		((Component)(object)EMono.scene.fireflyNight).SetActive(IsLocalMap && graphic.firefly && !indoor);
		if (Object.op_Implicit((Object)(object)overlayShadow) && Object.op_Implicit((Object)(object)EMono.scene.profile.matOverlay) && this is GameScreen)
		{
			((Renderer)overlayShadow).sharedMaterial.SetFloat("_ShadowStrength", EMono._map.config.shadowStrength * (EMono._zone.IsSnowCovered ? 0.5f : 1f) * EMono.setting.render.shadowStrength);
		}
		RefreshWeather();
		RefreshGrading();
	}

	public virtual void RefreshWeather()
	{
		//IL_00f1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f6: Unknown result type (might be due to invalid IL or missing references)
		//IL_010b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0181: Unknown result type (might be due to invalid IL or missing references)
		//IL_0186: Unknown result type (might be due to invalid IL or missing references)
		//IL_018a: Unknown result type (might be due to invalid IL or missing references)
		//IL_018f: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d1: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e7: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f3: Unknown result type (might be due to invalid IL or missing references)
		//IL_026f: Unknown result type (might be due to invalid IL or missing references)
		//IL_04ef: Unknown result type (might be due to invalid IL or missing references)
		//IL_04f4: Unknown result type (might be due to invalid IL or missing references)
		//IL_0500: Unknown result type (might be due to invalid IL or missing references)
		//IL_0505: Unknown result type (might be due to invalid IL or missing references)
		//IL_0511: Unknown result type (might be due to invalid IL or missing references)
		//IL_0516: Unknown result type (might be due to invalid IL or missing references)
		//IL_054e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0553: Unknown result type (might be due to invalid IL or missing references)
		bool flag = EMono._map.config.indoor || (EMono.pc.IsInActiveZone && (EMono.pc.pos.cell.room?.HasRoof ?? false));
		bool flag2 = EMono.pc.pos.cell.room?.data.atrium ?? false;
		Weather weather = EMono.world.weather;
		Weather.Condition currentCondition = weather.CurrentCondition;
		((Behaviour)EMono.scene.filterRain).enabled = !flag && weather.IsRaining && EMono.core.config.graphic.enhanceRain;
		EMono.scene.filterRain.Fade = ((currentCondition == Weather.Condition.RainHeavy) ? 0.4f : 0.3f);
		EMono.scene.rain.enableEmission = !flag && weather.IsRaining;
		EmissionModule emission = EMono.scene.rain.emission;
		emission.rateOverTime = MinMaxCurve.op_Implicit((float)((currentCondition == Weather.Condition.RainHeavy) ? 750 : 200));
		EMono.scene.snow.enableEmission = !flag && currentCondition == Weather.Condition.Snow;
		EMono.scene.ether.enableEmission = !flag && weather.IsEther;
		bool flag3 = !flag && weather.IsBlossom;
		ParticleSystem[] blossoms = EMono.scene.blossoms;
		foreach (ParticleSystem val in blossoms)
		{
			val.enableEmission = flag3;
			if (flag3)
			{
				MainModule main = val.main;
				MinMaxGradient startColor = main.startColor;
				if (EMono._zone is Zone_Mifu)
				{
					startColor.mode = (ParticleSystemGradientMode)4;
					startColor.gradient = EMono.Colors.particleColors.blossomGradient;
				}
				else
				{
					startColor.mode = (ParticleSystemGradientMode)2;
					startColor.colorMin = EMono.Colors.particleColors.blossomMin;
					startColor.colorMax = EMono.Colors.particleColors.blossomMax;
				}
				main.startColor = startColor;
			}
		}
		flag3 = !flag && currentCondition == Weather.Condition.SnowHeavy && EMono.core.config.graphic.blizzard;
		blossoms = EMono.scene.blizzards;
		for (int i = 0; i < blossoms.Length; i++)
		{
			blossoms[i].enableEmission = flag3;
		}
		EMono.scene.transBlizzard.localScale = new Vector3(1f, 1f, 1f);
		bool flag4 = (EMono._zone.IsUnderwater || EMono._map.config.forceGodRay || (EMono.core.config.graphic.godray && !flag && (currentCondition == Weather.Condition.Fine || currentCondition == Weather.Condition.Snow))) && !Object.op_Implicit((Object)(object)BuildMenu.Instance);
		((Component)(object)EMono.scene.godray).SetActive(flag4, (bool enabled) =>
		{
			if (!enabled)
			{
				EMono.scene.godray.Clear();
			}
		});
		((Component)(object)EMono.scene.godrayDust).SetActive(flag4 && EMono.world.date.IsNight);
		((Component)(object)EMono.scene.snow).SetActive(enable: true);
		((Component)(object)EMono.scene.rain).SetActive(enable: true);
		((Component)(object)EMono.scene.ether).SetActive(enable: true);
		((Component)(object)EMono.scene.blossom).SetActive(enable: true);
		Zone zone = EMono._zone;
		if (EMono._zone is Zone_Tent)
		{
			zone = (EMono._zone.parent as Zone) ?? EMono._zone;
		}
		float num;
		if (zone.lv <= -2 || zone.IsUnderwater)
		{
			num = 0f;
		}
		else if (zone.lv <= -1)
		{
			num = 0.3f;
		}
		else
		{
			num = ((flag && !flag2) ? 0.6f : 1f);
		}
		EMono.scene.sfxRain.SetVolume(weather.IsRaining ? num : 0f);
		EMono.scene.sfxSea.SetVolume(EMono._zone.VolumeSea * num);
		EMono.scene.camSupport.grading.profile.fog = EMono.setting.render.fogs[EMono._map.config.fog];
		EMono.scene.camSupport.grading.userFog = ((!EMono._map.config.indoor & flag) ? 0f : 1f);
		float num2;
		if (EMono._map.IsIndoor || !EMono.world.weather.IsRaining)
		{
			num2 = 0f;
		}
		else
		{
			num2 = ((currentCondition == Weather.Condition.RainHeavy) ? (-0.08f) : (-0.04f));
		}
		if (EMono._zone.IsSnowCovered)
		{
			num2 += EMono.scene.profile.global.snowBrightness;
		}
		camSupport.grading.sceneBrightness = num2;
		MainModule main2 = EMono.scene.rain.main;
		MainModule main3 = EMono.scene.snow.main;
		MainModule main4 = EMono.scene.ether.main;
		bool flag5 = (main4.prewarm = false);
		bool prewarm = (main3.prewarm = flag5);
		main2.prewarm = prewarm;
		blossoms = EMono.scene.blossoms;
		for (int i = 0; i < blossoms.Length; i++)
		{
			MainModule main5 = blossoms[i].main;
			main5.prewarm = false;
		}
		camSupport.grading.SetGrading();
	}

	public void RefreshGrading()
	{
		//IL_017e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0183: Unknown result type (might be due to invalid IL or missing references)
		//IL_0184: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a3: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01bd: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c3: Unknown result type (might be due to invalid IL or missing references)
		//IL_0192: Unknown result type (might be due to invalid IL or missing references)
		//IL_0197: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d0: Unknown result type (might be due to invalid IL or missing references)
		//IL_01dd: Unknown result type (might be due to invalid IL or missing references)
		float num = (EMono.core.IsGameStarted ? EMono.scene.timeRatio : 0f);
		if (Object.op_Implicit((Object)(object)camSupport.grading.profile.overlay))
		{
			camSupport.grading.profile.overlay.Refresh(num, EMono._zone.IsSnowCovered);
		}
		ScreenGrading.blind = EMono.pc.isBlind;
		camSupport.grading.profile.sharpen.enable = EMono.core.config.graphic.sharpen > 0;
		camSupport.grading.profile.sharpen.Strength = Mathf.Clamp(0.1f * (float)EMono.core.config.graphic.sharpen, 0f, (this is GameScreen) ? 10f : 1f);
		camSupport.beautify.sharpen = Mathf.Clamp(0.01f * (float)EMono.core.config.graphic.sharpen2, 0f, (this is GameScreen) ? 10f : 0.5f);
		camSupport.grading.SetGrading();
		SceneTemplate sceneTemplate = SceneTemplate.Load(EMono._map.config.idSceneTemplate.IsEmpty(EMono._zone.IDSceneTemplate));
		Color val = EMono._map.config.colorScreen.Get();
		if (val.a == 0f)
		{
			val = sceneTemplate.colorScreen;
		}
		camSupport.beautify.tintColor = val;
		val = EMono._map.config.colorSea.Get();
		MATERIAL.sourceWaterSea.matColor = ((val.a == 0f) ? MATERIAL.sourceWaterSea.GetColor() : val);
		EMono.core.config.RefreshUIBrightness();
		float num2 = 0f;
		if (!EMono._map.IsIndoor)
		{
			num2 += 0.01f * EMono.core.config.test.brightnessNight * EMono.scene.profile.light.nightRatioCurve.Evaluate(EMono.scene.timeRatio);
		}
		camSupport.grading.nightBrightness = num2;
	}

	public void RefreshTilt()
	{
		((Behaviour)camSupport.tiltShift).enabled = ((ActionMode.Bird.IsActive || EMono._zone.IsRegion) ? EMono.game.config.tiltRegion : EMono.game.config.tilt);
		camSupport.tiltShift.blurArea = (ActionMode.Bird.IsActive ? 12f : (0.1f * (float)(EMono._zone.IsRegion ? EMono.game.config.tiltPowerRegion : EMono.game.config.tiltPower)));
	}

	public void ScrollMouse(float x, float y)
	{
		position.x += x / Zoom;
		position.y += y / Zoom;
		if (x > 0.1f || x < -0.1f || y > 0.1f || y < 0.1f)
		{
			RefreshPosition();
		}
	}

	public void ScrollAxis(Vector3 axis, bool direct = false)
	{
		//IL_0018: Unknown result type (might be due to invalid IL or missing references)
		//IL_001d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0047: Unknown result type (might be due to invalid IL or missing references)
		//IL_0052: Unknown result type (might be due to invalid IL or missing references)
		//IL_0057: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0005: Unknown result type (might be due to invalid IL or missing references)
		//IL_000a: Unknown result type (might be due to invalid IL or missing references)
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0010: Unknown result type (might be due to invalid IL or missing references)
		if (direct)
		{
			position += axis;
		}
		else
		{
			position += axis * Core.delta * camSpeed2 * EMono.core.config.camera.senseKeyboard / Zoom;
		}
	}

	public void Focus(Int3 ints)
	{
		//IL_0016: Unknown result type (might be due to invalid IL or missing references)
		//IL_001b: Unknown result type (might be due to invalid IL or missing references)
		position = new Vector3((float)ints.x, (float)ints.y, (float)ints.z);
	}

	public void Focus(int x, int y)
	{
		if (EMono.AdvMode)
		{
			SE.Beep();
			return;
		}
		position.x = (scrollX = x);
		position.y = (scrollY = y);
	}

	public void Focus(Card c)
	{
		if (c != null)
		{
			Focus(c.GetRootCard().pos);
		}
	}

	public void FocusCenter()
	{
		Point pos = new Point(EMono._map.Size / 2, EMono._map.Size / 2);
		Focus(pos);
	}

	public void Focus(Point pos)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		position = pos.PositionCenter();
	}

	public void FocusPC()
	{
		focusPos = null;
		Focus((EMono.pc.currentZone == EMono.game.activeZone) ? EMono.pc.pos : EMono._map.bounds.GetCenterPos());
		instantFocus = true;
		RefreshPosition();
	}

	public void FocusImmediate(Point pos)
	{
		focusPos = null;
		Focus(pos);
		instantFocus = true;
		RefreshPosition();
		RefreshPosition();
	}

	public void SnapScreen(ref Vector3 v, float zoom)
	{
		float num = snapSize.x / zoom;
		float num2 = snapSize.y / zoom;
		switch (EMono.core.config.fix.snapType)
		{
		case CoreConfig.ScreenSnapType.Default:
			v.x = num * (float)Mathf.RoundToInt(v.x / num);
			v.y = num2 * (float)Mathf.RoundToInt(v.y / num2);
			break;
		case CoreConfig.ScreenSnapType.Floor:
			v.x = num * (float)Mathf.FloorToInt(v.x / num);
			v.y = num2 * (float)Mathf.FloorToInt(v.y / num2);
			break;
		case CoreConfig.ScreenSnapType.Ceil:
			v.x = num * (float)Mathf.CeilToInt(v.x / num);
			v.y = num2 * (float)Mathf.CeilToInt(v.y / num2);
			break;
		case CoreConfig.ScreenSnapType.Hack3:
			num = snapSize.x;
			num2 = snapSize.y;
			v.x = num * (float)Mathf.RoundToInt(v.x / num);
			v.y = num2 * (float)Mathf.RoundToInt(v.y / num2);
			break;
		case CoreConfig.ScreenSnapType.Hack4:
			num = snapSize.x;
			num2 = snapSize.y;
			v.x = num * (float)Mathf.FloorToInt(v.x / num);
			v.y = num2 * (float)Mathf.FloorToInt(v.y / num2);
			break;
		case CoreConfig.ScreenSnapType.Hack5:
			num = snapSize.x;
			num2 = snapSize.y;
			v.x = num * (float)Mathf.CeilToInt(v.x / num);
			v.y = num2 * (float)Mathf.CeilToInt(v.y / num2);
			break;
		case CoreConfig.ScreenSnapType.Hack6:
			v.x = 0.01f * (float)Mathf.FloorToInt(v.x * 100f) + 0.001f;
			v.y = 0.01f * (float)Mathf.FloorToInt(v.y * 100f) + 0.001f;
			break;
		case CoreConfig.ScreenSnapType.Hack7:
			v.x = 0.01f * (float)Mathf.FloorToInt(v.x * 100f) - 0.001f;
			v.y = 0.01f * (float)Mathf.FloorToInt(v.y * 100f) - 0.001f;
			break;
		case CoreConfig.ScreenSnapType.Hack8:
			v.x = 0.01f * (float)Mathf.RoundToInt(v.x * 100f) + 0.005f;
			v.y = 0.01f * (float)Mathf.RoundToInt(v.y * 100f) + 0.005f;
			break;
		case CoreConfig.ScreenSnapType.Hack9:
			v.x = 0.01f * (float)Mathf.RoundToInt(v.x * 100f) + 0.025f;
			v.y = 0.01f * (float)Mathf.RoundToInt(v.y * 100f) + 0.025f;
			break;
		}
	}

	public void SetZoom(float z)
	{
		targetZoom = (Zoom = z);
		EMono.core.config.ApplyZoom(targetZoom);
		zoomTimer = 0f;
	}

	public void SetTargetZoomIndex(int index)
	{
		targetZoomIndex = index;
		float num = targetZoom;
		targetZoom = EMono.core.config.camera.listZoom[targetZoomIndex];
		if (num != targetZoom)
		{
			zoomTimer = 0f;
		}
	}

	public void ModTargetZoomIndex(int a)
	{
		//IL_009c: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a1: Unknown result type (might be due to invalid IL or missing references)
		if (!EMono.scene.elomapActor.IsActive)
		{
			int num = targetZoomIndex;
			targetZoomIndex -= a;
			int num2 = ((!EMono.core.config.camera.extendZoomMin) ? 2 : 0);
			int num3 = (EMono.core.config.camera.extendZoomMax ? 5 : 4);
			if (targetZoomIndex < num2)
			{
				targetZoomIndex = num2;
			}
			else if (targetZoomIndex >= num3)
			{
				targetZoomIndex = num3;
			}
			if (targetZoomIndex > num && EInput.buttonScroll != null && !EInput.buttonScroll.pressing)
			{
				zoomPos = EInput.mposWorld;
			}
			SetTargetZoomIndex(targetZoomIndex);
		}
	}
}
