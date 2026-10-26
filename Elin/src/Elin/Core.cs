using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Text;
using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using IniParser;
using IniParser.Model;
using ReflexCLI;
using Steamworks;
using UnityEngine;

public class Core : BaseCore
{
	public new static Core Instance;

	public static float delta;

	public static float avgDelta;

	public static float gameDelta;

	public static float gameDeltaNoPause;

	public static float fixedFrame;

	public static bool spiked;

	private static SourceElement sourceElement;

	public CoreDebug debug;

	public SourceManager sources;

	public PathManager pathManager;

	public EffectManager effects;

	public ModManager mods = new ModManager();

	public PCCManager pccs;

	public SkinManager skins;

	public TextureManager textures = new TextureManager();

	public GameSetting gameSetting;

	public GameData gamedata;

	public CoreRef refs;

	public ColorProfile Colors;

	public Material matUI;

	public Steam steam;

	public bool useUImat;

	public bool trial;

	public UI ui;

	public Scene scene;

	public BaseGameScreen screen;

	[NonSerialized]
	public CoreConfig config;

	public Game game;

	[NonSerialized]
	public bool initialized;

	[NonSerialized]
	public string[] launchArgs;

	private bool? lastFullScreen;

	private float nextResolutionUpdate;

	private float skinTimer;

	public bool IsGameStarted
	{
		get
		{
			if (game != null)
			{
				return game.activeZone != null;
			}
			return false;
		}
	}

	public override float uiScale => ui.canvasScaler.scaleFactor;

	protected override void Awake()
	{
		//IL_02a5: Unknown result type (might be due to invalid IL or missing references)
		//IL_02ab: Unknown result type (might be due to invalid IL or missing references)
		//IL_03d7: Unknown result type (might be due to invalid IL or missing references)
		base.Awake();
		Debug.Log((object)"Core Awake");
		Debug.Log((object)("Version:" + version.GetText()));
		QualitySettings.vSyncCount = 0;
		Application.targetFrameRate = 60;
		IO.CreateDirectory(CorePath.Temp);
		SetCurrent();
		Lang.langCode = "";
		if (Application.isEditor && debug.langCode != Lang.LangCode.None)
		{
			forceLangCode = debug.langCode.ToString();
		}
		launchArgs = (Application.isEditor ? debug.command.Split(',') : Environment.GetCommandLineArgs());
		for (int i = 0; i < launchArgs.Length; i++)
		{
			string text = launchArgs[i].Replace("-", "").ToUpper();
			launchArgs[i] = text;
			Debug.Log((object)("Commandline args:" + text));
			if (text.StartsWith("LANG_"))
			{
				forceLangCode = text.Replace("LANG_", "");
				continue;
			}
			switch (text)
			{
			case "DEV":
				releaseMode = ReleaseMode.Debug;
				break;
			case "UPDATE_LANG":
				Lang.runUpdate = true;
				break;
			case "NOMOD":
				ModManager.disableMod = true;
				break;
			}
		}
		NewsList.dict = null;
		InvOwner.Trader = (InvOwner.Main = null);
		SpriteSheet.dict.Clear();
		SpriteSheet.loadedPath.Clear();
		SpriteReplacerAnimation.dict.Clear();
		LayerDrama.haltPlaylist = false;
		LayerDrama.keepBGM = false;
		BaseModManager.isInitialized = false;
		Net.isUploading = false;
		MapPiece.initialized = false;
		ActPlan.warning = false;
		Game.isPaused = false;
		if (Application.isEditor && BaseCore.resetRuntime)
		{
			ResetRuntime();
		}
		Window.dictData.Clear();
		LayerInventory.listInv.Clear();
		debug = Resources.Load<CoreDebug>("_Debug " + releaseMode);
		debug.enable = releaseMode != ReleaseMode.Public;
		if (useUImat)
		{
			Canvas.GetDefaultCanvasMaterial().CopyPropertiesFromMaterial(matUI);
			Canvas.GetDefaultCanvasMaterial().shader = matUI.shader;
		}
		if (!Object.op_Implicit((Object)(object)ui))
		{
			ui = Util.Instantiate<UI>("UI/UI", (Component)null);
		}
		if (!Object.op_Implicit((Object)(object)scene))
		{
			scene = Util.Instantiate<Scene>("Scene/Scene", (Component)null);
		}
		scene.screenNoMap.Activate();
		ui.ShowCover();
		canvas = ui.canvas;
		ui.OnCoreStart();
		BaseCore.BlockInput = () => ui.IsDragging;
		CommandRegistry.assemblies.Add(typeof(Core).Assembly);
		SoundData.EditorPlaySpatial = (SoundData a) =>
		{
			game.player.chara.PlaySound(((Object)a).name);
		};
		SoundManager.funcCanPlayBGM = () => !LayerDrama.haltPlaylist && !LayerDrama.keepBGM;
		FileDragAndDrop.onDrop = textures.OnDropFile;
		MOD.OnAddPcc = pccs.Add;
		MOD.ResetResources();
		Portrait.modPortraitBGFs = new ModItemList<Sprite>();
		Portrait.modPortraitBGs = new ModItemList<Sprite>();
		Portrait.modPortraits = new ModItemList<Sprite>(0, Portrait.loadOption);
		Portrait.modOverlays = new ModItemList<Sprite>(0, Portrait.loadOption);
		Portrait.modFull = new ModItemList<Sprite>(0, Portrait.loadOptionFull);
		Portrait.dictList = new Dictionary<string, List<ModItem<Sprite>>>();
		TileType.Init();
		screen.tileMap.rendererObjDummy.Init();
		Debug.Log((object)steam.steamworks.settings.applicationId);
	}

	private void Start()
	{
		config = CoreConfig.TryLoadConfig();
		Debug.Log((object)("Loading Config:" + CoreConfig.path + " - " + config));
		if (config != null && config.other.disableMods)
		{
			ModManager.disableMod = true;
		}
		try
		{
			steam.Init();
		}
		catch
		{
		}
		StartCase();
	}

	public void StartCase()
	{
		Debug.Log((object)("StartCase:" + ModManager.IsInitialized));
		if (!ModManager.IsInitialized)
		{
			((BaseModManager)(object)mods).Init(CorePath.rootMod, "_Elona");
			((MonoBehaviour)this).StartCoroutine(mods.RefreshMods(() =>
			{
				MOD.actorSources.Initialize();
				SpriteReplacer.dictSkins.Clear();
				SpriteReplacer.ListSkins();
				StartCase();
			}, !ModManager.disableMod && !BaseCore.IsOffline && !debug.skipModSync && (config == null || config.other.syncMods)));
			return;
		}
		Debug.Log((object)("Plugins:" + ModManager.ListPluginObject.Count));
		foreach (object item in ModManager.ListPluginObject)
		{
			Component val = (Component)((item is Component) ? item : null);
			if (!Object.op_Implicit((Object)(object)val))
			{
				Debug.Log((object)"no go");
				continue;
			}
			GameObject gameObject = val.gameObject;
			gameObject.SendMessage("OnStartCore");
			Component[] componentsInChildren = gameObject.GetComponentsInChildren<Component>();
			foreach (Component val2 in componentsInChildren)
			{
				Debug.Log((object)((object)val2).GetType().Assembly.GetName().Name);
				ClassCache.assemblies.Add(((object)val2).GetType().Assembly.GetName().Name);
			}
			break;
		}
		sources.Init();
		if (!forceLangCode.IsEmpty())
		{
			langCode = forceLangCode;
		}
		else if (config == null)
		{
			Debug.Log((object)"Config doesn't exist.");
			try
			{
				if (debug.enable || !SteamAPI.IsSteamRunning())
				{
					BookList.dict = null;
					BottleMessageList.list = null;
					ui.ShowLang();
					return;
				}
				string currentGameLanguage = SteamApps.GetCurrentGameLanguage();
				if (!(currentGameLanguage == "chinese"))
				{
					if (!(currentGameLanguage == "japanese"))
					{
						BookList.dict = null;
						BottleMessageList.list = null;
						ui.ShowLang();
						return;
					}
					langCode = "JP";
				}
				else
				{
					langCode = "CN";
				}
			}
			catch (Exception ex)
			{
				Debug.Log((object)ex);
			}
		}
		if (debug.showSceneSelector || (Input.GetKey((KeyCode)304) && debug.enable))
		{
			ui.ShowSceneSelector();
		}
		else
		{
			Init();
		}
	}

	private void FixedUpdate()
	{
		fixedFrame++;
	}

	public void Update()
	{
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		frame++;
		SoundManager.requestCount = 0;
		InputModuleEX.UpdateEventData();
		EInput.uiMousePosition = Input.mousePosition / ui.canvasScaler.scaleFactor;
		if (!initialized)
		{
			return;
		}
		ui.OnUpdate();
		debug.UpdateAlways();
		PoolManager.ignorePool = debug.ignorePool;
		if (Object.op_Implicit((Object)(object)screen.tileMap) && !Object.op_Implicit((Object)(object)screen.tileMap.passBlock.mat.mainTexture))
		{
			textures.RefreshTextures();
		}
		if (useUImat)
		{
			Canvas.GetDefaultCanvasMaterial().CopyPropertiesFromMaterial(matUI);
		}
		avgDelta += (Time.smoothDeltaTime - delta) * 0.1f;
		delta = Time.smoothDeltaTime;
		if (delta > 0.1f)
		{
			delta = 0.1f;
		}
		EInput.delta = (ButtonState.delta = delta);
		if (lastFullScreen != Screen.fullScreen)
		{
			int num = Display.main.systemWidth;
			int num2 = Display.main.systemHeight;
			if (config != null && config.graphic.fixedResolution)
			{
				num = config.graphic.w;
				num2 = config.graphic.h;
			}
			if (Screen.fullScreen)
			{
				Screen.SetResolution(num, num2, true);
			}
			lastFullScreen = Screen.fullScreen;
			nextResolutionUpdate = 0f;
		}
		if (nextResolutionUpdate <= 0f)
		{
			if (config != null && config.graphic.fixedResolution)
			{
				int w = config.graphic.w;
				int h = config.graphic.h;
				if (Screen.width != w || Screen.height != h)
				{
					Screen.SetResolution(w, h, Screen.fullScreen);
				}
			}
			if (Screen.width != lastScreenWidth || Screen.height != lastScreenHeight)
			{
				OnChangeResolution();
			}
			nextResolutionUpdate = 0.1f;
		}
		else
		{
			nextResolutionUpdate -= delta;
		}
		if (IsGameStarted)
		{
			game.OnUpdate();
			gameDeltaNoPause = delta * scene.actionMode.gameSpeed;
			gameDelta = (FlockChild.delta = (ui.IsPauseGame ? 0f : gameDeltaNoPause));
		}
		else
		{
			gameDelta = 0f;
		}
		scene.OnUpdate();
		if (actionsNextFrame.Count > 0)
		{
			for (int num3 = actionsNextFrame.Count - 1; num3 >= 0; num3--)
			{
				Action action = actionsNextFrame[num3];
				actionsNextFrame.RemoveAt(num3);
				action?.Invoke();
			}
		}
	}

	private void LateUpdate()
	{
		if (!initialized)
		{
			return;
		}
		if (UIButton.actionTooltip != null)
		{
			UIButton.actionTooltip();
			UIButton.actionTooltip = null;
		}
		if (actionsLateUpdate.Count > 0)
		{
			for (int num = actionsLateUpdate.Count - 1; num >= 0; num--)
			{
				actionsLateUpdate[num]();
				actionsLateUpdate.RemoveAt(num);
			}
		}
		scene.OnLateUpdate();
	}

	public void OnApplicationFocus(bool focus)
	{
		Resources.UnloadUnusedAssets();
		GC.Collect();
		if (config == null)
		{
			return;
		}
		if (focus)
		{
			AudioListener.volume = 1f;
		}
		else if (config.other.muteBackground)
		{
			AudioListener.volume = 0f;
		}
		if (!focus || !Object.op_Implicit((Object)(object)Instance))
		{
			return;
		}
		if (actionsNextFrame.Count == 0)
		{
			actionsNextFrame.Add(() =>
			{
				textures.RefreshTextures();
				actionsNextFrame.Add(() =>
				{
					if (IsGameStarted)
					{
						if (Application.isEditor && Object.op_Implicit((Object)(object)WidgetMinimap.Instance))
						{
							WidgetMinimap.Instance.Reload();
						}
						foreach (CardRow row in sources.cards.rows)
						{
							if (row.replacer.isChecked.GetValueOrDefault(row.idSprite) && row.replacer.data != null)
							{
								row.replacer.Validate();
							}
						}
						foreach (SpriteReplacer value in SpriteReplacer.dictSkins.Values)
						{
							value.data?.LoadPrefAndFixDensity();
						}
						if (RenderObject.syncList != null)
						{
							foreach (ISyncScreen sync in RenderObject.syncList)
							{
								if (sync is CardRenderer { hasActor: not false } cardRenderer && !cardRenderer.actor.isPCC)
								{
									cardRenderer.actor.ReloadSprite();
								}
							}
						}
						WidgetRoster.SetDirty();
					}
				});
			});
		}
		if (IsGameStarted && debug.enable)
		{
			foreach (Part value2 in pccs.allParts.Values)
			{
				foreach (ModItem<Texture2D> value3 in value2.modTextures.Values)
				{
					value3.ClearCache();
				}
			}
			CharaActorPCC[] array = Object.FindObjectsOfType<CharaActorPCC>();
			for (int num = 0; num < array.Length; num++)
			{
				array[num].provider.Rebuild((PCCState)0);
			}
		}
		EInput.Consume();
		EInput.dragHack = 0f;
		EInput.DisableIME();
	}

	public void OnApplicationQuit()
	{
		try
		{
			Widget[] componentsInChildren = ((Component)ui.widgets).GetComponentsInChildren<Widget>(true);
			foreach (Widget widget in componentsInChildren)
			{
				if ((Object)(object)((Component)widget).gameObject != (Object)null)
				{
					Object.Destroy((Object)(object)((Component)widget).gameObject);
				}
			}
			IO.PrintLog();
		}
		catch (Exception ex)
		{
			Debug.Log((object)("Exception:" + ex));
		}
		try
		{
			if (SteamAPI.IsSteamRunning())
			{
				SteamAPI.Shutdown();
			}
		}
		catch (Exception ex2)
		{
			Debug.Log((object)("Exception:" + ex2));
		}
		try
		{
			IO.DeleteDirectory(CorePath.Temp);
			GameIO.DeleteEmptyGameFolders(CorePath.RootSave);
		}
		catch (Exception ex3)
		{
			Debug.Log((object)("Exception:" + ex3));
		}
	}

	public void ResetRuntime()
	{
		BaseCore.resetRuntime = false;
		BiomeProfile.forceInitialize = true;
		WidgetHotbar.registering = false;
		WidgetHotbar.registeringItem = null;
		WordGen.initialized = false;
		RecipeManager.rebuild = true;
		BookList.dict = null;
		BottleMessageList.list = null;
		SpawnList.allList.Clear();
	}

	public void Init()
	{
		Debug.Log((object)("Initializing:" + langCode + "/" + forceLangCode));
		((MonoBehaviour)this).StartCoroutine("OnEndOfFrame");
		((MonoBehaviour)this).InvokeRepeating("Update100ms", 0.1f, 0.1f);
		Object.DestroyImmediate((Object)(object)((Component)ui.layoutLang).gameObject);
		GameIO.Init();
		CoreConfig.Init();
		if (config.lang.IsEmpty())
		{
			config.lang = "EN";
		}
		SetLang(config.lang);
		refs.Init();
		debug.Init();
		SpriteSheet.Add("Media/Graphics/Icon/icons_48");
		Cal.Init();
		Colors.Init();
		gameSetting.Init();
		PCCManager.current.Init();
		SpriteVariationManager.current.Init();
		scene.InitPass();
		textures.Init();
		textures.RefreshTextures();
		TileManager.Apply();
		SoundManager.current.Reset();
		if (debug.validatePref)
		{
			SourcePrefInspector.Instance.ValidatePrefs();
		}
		if (debug.startScene == CoreDebug.StartScene.Title)
		{
			scene.Init(Scene.Mode.Title);
		}
		else
		{
			debug.QuickStart();
		}
		ui.HideCover(2f);
		initialized = true;
	}

	public void Quit()
	{
		Application.Quit();
		Debug.Log((object)"Quit");
	}

	public override void ConsumeInput()
	{
		EInput.Consume();
	}

	public static Core SetCurrent(Core _current = null)
	{
		if (Object.op_Implicit((Object)(object)Instance))
		{
			return Instance;
		}
		Instance = _current ?? Object.FindObjectOfType<Core>();
		BaseCore.Instance = Instance;
		if (Object.op_Implicit((Object)(object)Instance))
		{
			Instance.SetReferences();
		}
		return Instance;
	}

	public static Core GetCurrent()
	{
		return Instance ?? SetCurrent();
	}

	public void SetReferences()
	{
		CorePath.Init();
		SourceData.dataPath = CorePath.packageCore + "/Data/Source/";
		Instance = (EClass.core = (EMono.core = this));
		SkinManager._Instance = skins;
		PathManager.Instance = pathManager;
		EffectManager.Instance = effects;
		sources.InitLang();
	}

	public void SetReleaseMode(ReleaseMode m)
	{
		if (releaseMode != m)
		{
			releaseMode = m;
			debug = Resources.Load<CoreDebug>("_Debug " + releaseMode);
		}
	}

	private IEnumerator OnEndOfFrame()
	{
		while (true)
		{
			yield return (object)new WaitForEndOfFrame();
			if (Object.op_Implicit((Object)(object)screen.guide))
			{
				screen.guide.OnEndOfFrame();
			}
		}
	}

	private void Update100ms()
	{
		if (IsGameStarted)
		{
			game.updater.Update100ms();
		}
	}

	public void OnChangeResolution()
	{
		if (config != null)
		{
			config.OnChangeResolution();
		}
		screen.RefreshScreenSize();
		lastScreenWidth = Screen.width;
		lastScreenHeight = Screen.height;
		IChangeResolution[] componentsInChildren = ((Component)ui).GetComponentsInChildren<IChangeResolution>();
		for (int i = 0; i < componentsInChildren.Length; i++)
		{
			componentsInChildren[i].OnChangeResolution();
		}
		scene.camSupport.OnChangeResolution();
	}

	public void Halt()
	{
	}

	public override void FreezeScreen(float duration = 0.2f)
	{
		ui.FreezeScreen(duration);
	}

	public override void UnfreezeScreen()
	{
		ui.UnfreezeScreen();
	}

	public override void RebuildBGMList()
	{
		refs.RebuildBGMList();
	}

	public override void StopEventSystem(Component c, Action action, float duration = 0.12f)
	{
		//IL_0035: Unknown result type (might be due to invalid IL or missing references)
		//IL_0047: Unknown result type (might be due to invalid IL or missing references)
		//IL_0051: Expected Obj, but got Unknown
		//IL_0058: Unknown result type (might be due to invalid IL or missing references)
		//IL_0062: Expected Obj, but got Unknown
		((Behaviour)eventSystem).enabled = false;
		TweenSettingsExtensions.SetEase<TweenerCore<Vector3, Vector3, VectorOptions>>(TweenSettingsExtensions.OnComplete<TweenerCore<Vector3, Vector3, VectorOptions>>(TweenSettingsExtensions.OnKill<TweenerCore<Vector3, Vector3, VectorOptions>>(ShortcutExtensions.DOScale(c.transform, new Vector3(1f, 0f, 1f), duration), (TweenCallback)(() =>
		{
			((Behaviour)eventSystem).enabled = true;
		})), (TweenCallback)(() =>
		{
			action();
		})), (Ease)1);
	}

	public override void StopEventSystem(float duration = 0.2f)
	{
		((Behaviour)eventSystem).enabled = false;
		TweenUtil.Tween(duration, (Action)null, (Action)(() =>
		{
			((Behaviour)eventSystem).enabled = true;
		}));
	}

	public void SetLang(string langCode, bool force = false)
	{
		if (!(Lang.langCode == langCode) || !Object.op_Implicit((Object)(object)sources) || !Object.op_Implicit((Object)(object)sources.langGeneral))
		{
			Lang.Init(langCode);
			AliasGen.list = null;
			NameGen.list = null;
			WordGen.initialized = false;
			sources.OnChangeLang();
			if (game != null && !IsGameStarted)
			{
				game.Kill();
			}
			config.OnSetLang();
			((BaseModManager)(object)mods).InitLang();
			if (!Lang.isBuiltin)
			{
				sources.ImportSourceTexts();
			}
			BaseModManager.PublishEvent("elin.source.lang_set", langCode);
		}
	}

	public static int[] ParseElements(string str)
	{
		if (string.IsNullOrEmpty(str))
		{
			return Array.Empty<int>();
		}
		string[] array = str.Replace("\n", "").Split(',');
		int[] array2 = new int[array.Length * 2];
		for (int i = 0; i < array.Length; i++)
		{
			string[] array3 = array[i].Split('/');
			array2[i * 2] = GetElement(array3[0]);
			array2[i * 2 + 1] = ((!int.TryParse(array3.TryGet(1, returnNull: true), out var result)) ? 1 : result);
		}
		return array2;
	}

	public static int GetElement(string id)
	{
		SetCurrent();
		if ((Object)(object)sourceElement == (Object)null)
		{
			sourceElement = ((Component)Object.FindObjectOfType<SourceManager>()).GetComponent<SourceManager>().elements;
		}
		if (!sourceElement.initialized)
		{
			sourceElement.Init();
		}
		id = id?.Trim() ?? "_void";
		if (!sourceElement.alias.TryGetValue(id, out var value))
		{
			if (sourceElement.fuzzyAlias.TryGetValue(id, out var value2))
			{
				Debug.Log((object)("#element lookup: '" + id + "' -> '" + value2 + "'"));
				value = sourceElement.alias[value2];
			}
			else
			{
				Debug.LogWarning((object)("#element not found: '" + id + "'"));
				value = sourceElement.rows[0];
			}
		}
		return value.id;
	}

	public void ApplySkins()
	{
		IUISkin[] componentsInChildren = ((Component)ui).GetComponentsInChildren<IUISkin>(true);
		for (int i = 0; i < componentsInChildren.Length; i++)
		{
			componentsInChildren[i].ApplySkin();
		}
	}

	public static IniData GetElinIni()
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0012: Expected Obj, but got Unknown
		string pathIni = CorePath.PathIni;
		string ie = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
		try
		{
			FileIniDataParser val = new FileIniDataParser();
			if (!File.Exists(pathIni))
			{
				File.CreateText(pathIni).Close();
			}
			IniData val2 = val.ReadFile(pathIni, Encoding.UTF8);
			if (val2.GetKey("pass").IsEmpty())
			{
				string text = "";
				for (int i = 0; i < 4; i++)
				{
					text += ie.RandomItem();
				}
				val2.Global["pass"] = text;
				val.WriteFile(pathIni, val2, (Encoding)null);
			}
			return val2;
		}
		catch (Exception ex)
		{
			Debug.Log((object)ex);
			Debug.Log((object)("exception: Failed to parse:" + pathIni));
			IO.DeleteFile(pathIni);
			File.CreateText(pathIni).Close();
			return null;
		}
	}

	public static void SaveElinIni(IniData ini)
	{
		//IL_0000: Unknown result type (might be due to invalid IL or missing references)
		new FileIniDataParser().WriteFile(CorePath.PathIni, ini, (Encoding)null);
	}

	public static void TryWarnMod(Action action, bool warn = true)
	{
		if (warn)
		{
			IniData ini = GetElinIni();
			if (ini.Global["agreed_usercontens_usage_terms"] != "yes")
			{
				string[] items = new string[3] { "readTerms", "agree", "disagree" };
				Dialog.List("dialogTermsOfUseUGC".lang(), items, (string j) => j, (int c, string d) =>
				{
					switch (c)
					{
					case 0:
						LayerHelp.Toggle("custom", "terms2");
						return false;
					case 1:
						ini.Global["agreed_usercontens_usage_terms"] = "yes";
						SaveElinIni(ini);
						action();
						break;
					}
					return true;
				}, canCancel: true);
				return;
			}
		}
		action();
	}

	public static void TryWarnUpload(Action action)
	{
		IniData ini = GetElinIni();
		if (ini.Global["agreed_usercontents_upload_terms"] != "yes")
		{
			string[] items = new string[3] { "readTerms", "agree", "disagree" };
			Dialog.List("dialogTermsOfUse".lang(), items, (string j) => j, (int c, string d) =>
			{
				switch (c)
				{
				case 0:
					LayerHelp.Toggle("custom", "terms");
					return false;
				case 1:
					ini.Global["agreed_usercontents_upload_terms"] = "yes";
					SaveElinIni(ini);
					action();
					break;
				}
				return true;
			}, canCancel: true);
		}
		else
		{
			action();
		}
	}
}
