using System;
using System.Collections;
using System.Collections.Generic;
using System.Diagnostics;
using System.Diagnostics.CodeAnalysis;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using NPOI.SS.UserModel;
using NPOI.XSSF.UserModel;
using Newtonsoft.Json;
using ReflexCLI;
using ReflexCLI.Attributes;
using UnityEngine;
using UnityEngine.Networking;

[ConsoleCommandClassCustomizer("Mod")]
public class ModUtil : EClass
{
	public static Dictionary<string, string> fallbackTypes = new Dictionary<string, string>();

	private static readonly Dictionary<string, ICustomContent> _customContent = new Dictionary<string, ICustomContent>();

	private static readonly List<Func<string, object, int>> _customCalcEvaluator = new List<Func<string, object, int>>();

	private static readonly HashSet<Type> _checkedAttributedTypes = new HashSet<Type>();

	private static readonly Dictionary<string, Texture2D> _cachedTextures = new Dictionary<string, Texture2D>();

	private static Effect _rodTemplate;

	public static SourceImporter sourceImporter = new SourceImporter(SourceMapping);

	public static readonly List<ContextMenuProxy> contextMenuProxies = new List<ContextMenuProxy>();

	public static IReadOnlyDictionary<string, SourceData> SourceMapping => (from f in typeof(SourceManager).GetFields()
		where typeof(SourceData).IsAssignableFrom(f.FieldType)
		select f).ToDictionary((FieldInfo f) => f.FieldType.Name, (FieldInfo f) => f.GetValue(EClass.sources) as SourceData);

	public static void LoadTypeFallback()
	{
		string text = "type_resolver.txt";
		string[] array = Array.Empty<string>();
		if (File.Exists(CorePath.RootData + text))
		{
			array = IO.LoadTextArray(CorePath.RootData + text);
		}
		else
		{
			array = new string[2] { "TrueArena,ArenaWaveEvent,ZoneEvent", "Elin-GeneRecombinator,Elin_GeneRecombinator.IncubationSacrifice,Chara" };
			IO.SaveTextArray(CorePath.RootData + text, array);
		}
		string[] array2 = array;
		for (int i = 0; i < array2.Length; i++)
		{
			string[] array3 = array2[i].Split(',');
			if (array3.Length >= 2)
			{
				RegisterSerializedTypeFallback(array3[0], array3[1], array3[2]);
			}
		}
	}

	public static void RegisterSerializedTypeFallback(string nameAssembly, string nameType, string nameFallbackType)
	{
		fallbackTypes[nameType] = nameFallbackType;
	}

	public static void LogModError(string message, BaseModPackage package = null)
	{
		string text = "#mod/" + package?.title + " (" + package?.id + ")\n" + message;
		Debug.LogWarning((object)text.RemoveAllTags());
		if ((package != null && package.isInPackages && !package.builtin) || Application.isEditor)
		{
			EGui.CreatePopup(text, 7.5f);
		}
	}

	public static void LogModError(string message, SourceData.BaseRow row)
	{
		LogModError(message, (BaseModPackage)(object)FindSourceRowPackage(row));
	}

	public static void LogModError(string message, Type type)
	{
		LogModError(message, (BaseModPackage)(object)FindFileProviderPackage(new FileInfo(type.Assembly.Location)));
	}

	public static void LogModError(string message, FileInfo file)
	{
		LogModError(message, (BaseModPackage)(object)FindFileProviderPackage(file));
	}

	public static void LogModError(string message, DirectoryInfo dir)
	{
		LogModError(message, (BaseModPackage)(object)FindDirectoryProviderPackage(dir));
	}

	public static ModPackage GetModPackage(string modId)
	{
		return ModManagerCore.Instance.MappedPackages.GetValueOrDefault(modId) as ModPackage;
	}

	public static ModPackage FindFileProviderPackage(FileInfo file)
	{
		string path = PathStringExtension.NormalizePath(file.FullName);
		return ((BaseModManager)(object)ModManager.Instance).packages.LastOrDefault((BaseModPackage p) => path.StartsWith(PathStringExtension.NormalizePath(p.dirInfo.FullName) + "/")) as ModPackage;
	}

	public static ModPackage FindDirectoryProviderPackage(DirectoryInfo dir)
	{
		string path = PathStringExtension.NormalizePath(dir.FullName) + "/";
		return ((BaseModManager)(object)ModManager.Instance).packages.LastOrDefault((BaseModPackage p) => path.StartsWith(PathStringExtension.NormalizePath(p.dirInfo.FullName) + "/")) as ModPackage;
	}

	public static ModPackage FindSourceRowPackage(SourceData.BaseRow row)
	{
		return ((BaseModManager)(object)ModManagerCore.Instance).packages.OfType<ModPackage>().LastOrDefault((ModPackage p) => ((EMod)p).sourceRows.Contains(row));
	}

	public static Zone FindZoneByFullName(string zoneFullName = "ntyris/0", bool useRandomFallback = false)
	{
		if (zoneFullName.IsEmpty())
		{
			return null;
		}
		var (zoneType, zoneId, destLv) = Zone.ParseZoneFullName(zoneFullName);
		if (zoneId.IsEmpty())
		{
			return null;
		}
		Zone zone = EClass.game.spatials.Find((Zone z) => z.GetType().Name == zoneType || z.id == zoneId)?.FindOrCreateLevel(destLv);
		if (zone == null && ((zoneId == "*") | useRandomFallback))
		{
			zone = (from z in EClass.game.spatials.map.Values.OfType<Zone>()
				where z.CanSpawnAdv
				select z).RandomItem();
		}
		return zone;
	}

	public static void OnModsActivated()
	{
		CommandRegistry.assemblies.Add(typeof(EScript).Assembly);
		SoundManager.current.soundLoaders.Add(LoadSoundData);
		UIBook.topicLoaders.Add(LoadTopicFiles);
		BookList.booklistLoaders.Add(LoadBookList);
		Lang.excelDialogLoaders.Add(LoadExcelDialog);
		LoadEffectTemplate();
		DynamicAsset<Effect>.assetLoaders.Add(LoadEffect);
		BaseModManager.SubscribeEvent<string>("elin.source.lang_set", OnSetLang);
		BaseModManager.SubscribeEvent<List<Religion>>("elin.religion_importing", OnReligionImporting);
		BaseModManager.SubscribeEvent("elin.source.importing", OnSourceImporting);
		BaseModManager.SubscribeEvent("elin.source.imported", OnSourceImported);
		BaseModManager.PublishEvent("elin.mods.activated");
		RegisterElinEventAttributes();
		CoroutineHelper.Deferred((Action)RegisterElinEventAttributes, 1);
	}

	private static void OnSourceImporting()
	{
		ExcelParser.allowTrimming = true;
		ImportAllModSourceSheets();
	}

	private static void OnSourceImported()
	{
		_customContent.Clear();
		foreach (EMod activatedUserMod in ((ModManagerCore)ModManager.Instance).ActivatedUserMods)
		{
			try
			{
				activatedUserMod.GenerateCustomContentProfiles();
				foreach (ICustomContent item in activatedUserMod.customContent)
				{
					AddContent(item);
				}
			}
			catch (Exception ex)
			{
				LogModError("exception while generating custom source profiles\n" + ex.Message, (BaseModPackage)(object)activatedUserMod);
				Debug.LogException(ex);
			}
		}
		ImportAllGunEffectSettings();
		CustomReligionContent.managed.Clear();
		foreach (CustomReligionContent item2 in _customContent.Values.OfType<CustomReligionContent>())
		{
			item2.RegisterCustomReligion();
		}
		CustomReligionContent.Init();
		SourceCache.FinalizeCache(true);
		SourceCache.InvalidateCacheBlobs();
		SourceCache.ClearDetail();
		ExcelParser.ClearStaticRows();
		if (EClass.core.launchArgs.Contains("EXPORTSOURCE"))
		{
			string text = CorePath.rootExe + "/SourceExport/" + EClass.core.version.GetText();
			ExportAllSourceDataCsv(text);
			Debug.Log((object)("#source exported current version to " + text));
		}
	}

	[ElinPreLoad]
	private static void OnPreLoadInit(GameIOContext context)
	{
	}

	[ElinPostLoad]
	private static void OnPostLoadInit(GameIOContext context)
	{
		EClass.player.knownBGMs.RemoveWhere((int id) => !EClass.core.refs.dictBGM.ContainsKey(id));
		KeyValuePair<int, Spatial>[] array = EClass.game.spatials.map.ToArray();
		for (int num = 0; num < array.Length; num++)
		{
			var (num3, spatial2) = array[num];
			if (spatial2.source == null)
			{
				spatial2.Destroy();
				Debug.LogWarning((object)$"#mod-content removed invalid zone '{num3}', '{spatial2.id}', '{(spatial2 as Zone)?.ZoneFullName}'");
			}
		}
		List<ICustomContent> contents = new List<ICustomContent>();
		try
		{
			CustomReligionContent.LoadReligionData(context);
		}
		catch (Exception ex)
		{
			LogModError("exception while loading custom religion data\n" + ex.Message);
			Debug.LogException(ex);
		}
		LoadCustomContent<CustomZoneContent>();
		LoadCustomContent<CustomCharaContent>();
		LoadOtherCustomContent();
		void LoadCustomContent<T>() where T : class, ICustomContent
		{
			Debug.Log((object)("#mod-content loading " + typeof(T).Name + "..."));
			foreach (T item in _customContent.Values.OfType<T>())
			{
				contents.Add((ICustomContent)(object)item);
				try
				{
					((ICustomContent)item).OnGameLoad(context);
				}
				catch (Exception ex2)
				{
					LogModError("exception while loading custom content '" + ((ICustomContent)item).ContentId + "'\n" + ex2.Message, (BaseModPackage)(object)((ICustomContent)item).Owner);
					Debug.LogException(ex2);
				}
			}
		}
		void LoadOtherCustomContent()
		{
			foreach (ICustomContent item2 in _customContent.Values.Except(contents))
			{
				try
				{
					item2.OnGameLoad(context);
				}
				catch (Exception ex2)
				{
					LogModError("exception while loading custom content '" + item2.ContentId + "'\n" + ex2.Message, (BaseModPackage)(object)item2.Owner);
					Debug.LogException(ex2);
				}
			}
		}
	}

	[ElinPreSave]
	private static void OnPreSaveInit(GameIOContext context)
	{
	}

	[ElinPostSave]
	private static void OnPostSaveInit(GameIOContext context)
	{
		try
		{
			CustomReligionContent.SaveReligionData(context);
		}
		catch (Exception ex)
		{
			LogModError("exception while saving custom religion data\n" + ex.Message);
			Debug.LogException(ex);
		}
		foreach (ICustomContent value in _customContent.Values)
		{
			try
			{
				value.OnGameSave(context);
			}
			catch (Exception ex2)
			{
				LogModError("exception while saving custom content '" + value.ContentId + "'\n" + ex2.Message, (BaseModPackage)(object)value.Owner);
				Debug.LogException(ex2);
			}
		}
	}

	private static void OnReligionImporting(List<Religion> list)
	{
		list.AddRange(CustomReligionContent.GetCustomReligions());
	}

	[ElinCharaOnCreate]
	private static void OnCharaCreated(Chara chara)
	{
		if (TryGetContent<CustomCharaContent>("Chara/" + chara.id, out var content))
		{
			content.OnCharaCreated(chara);
		}
		if (TryGetContent<CustomBiographyContent>("Biography/" + chara.id, out var content2))
		{
			content2.RefreshCharaBio(chara);
		}
	}

	[ElinThingOnCreate]
	private static void OnThingCreated(Thing thing)
	{
		if (TryGetContent<CustomThingContent>("Thing/" + thing.id, out var content))
		{
			content.OnThingCreated(thing);
		}
	}

	[ElinActPerform]
	private static void OnActPerformed(Act act)
	{
		if (act.HasTag("godAbility"))
		{
			CustomReligionContent.managed.Values.FirstOrDefault((ReligionCustom r) => r.content.godAbilities.Contains(act.ID))?.Talk("ability");
		}
	}

	private static void OnSetLang(string lang)
	{
		PackageIterator.ClearCache();
		PackageIterator.RebuildAllMappings(lang);
		SourceLocalization.SetLang(lang);
		foreach (EMod activatedUserMod in ((ModManagerCore)ModManager.Instance).ActivatedUserMods)
		{
			if (activatedUserMod.IsSourceLocalizable && (((BaseModPackage)(object)activatedUserMod).isInPackages || Application.isEditor))
			{
				activatedUserMod.UpdateSourceLocalizationFile(lang, false);
			}
		}
		AliasGen.list = null;
		AliasGen.listMix.Clear();
		AliasGen.listBuiltin.Clear();
		WordGen.listMix.Clear();
		WordGen.listBuiltin.Clear();
		foreach (string item in LoadAlias())
		{
			MOD.listAlias.Add(new ExcelData(item));
		}
		NameGen.list = null;
		foreach (string item2 in LoadName())
		{
			MOD.listName.Add(new ExcelData(item2));
		}
		foreach (string item3 in LoadGodTalk())
		{
			MOD.listGodTalk.Add(new ExcelData(item3));
		}
		foreach (string item4 in LoadCharaTalk())
		{
			MOD.listTalk.Add(new ExcelData(item4));
		}
		foreach (string item5 in LoadCharaTone())
		{
			MOD.tones.Add(new ExcelData(item5));
		}
		BookList.dict = null;
		BottleMessageList.list = null;
		Lang.excelDialog = null;
		foreach (CustomFileContent item6 in _customContent.Values.OfType<CustomFileContent>())
		{
			item6.OnSetLang(lang);
		}
	}

	public static bool TryGetContent<T>(string contentId, [NotNullWhen(true)] out T content) where T : class, ICustomContent
	{
		bool flag = _customContent.TryGetValue(contentId, out var value);
		content = value as T;
		if (flag)
		{
			return content != null;
		}
		return false;
	}

	public static bool HasContent(string contentId)
	{
		return _customContent.ContainsKey(contentId);
	}

	public static void AddContent(ICustomContent content)
	{
		Debug.Log((object)(_customContent.Remove(content.ContentId, out var value) ? ("#mod-content override '" + content.ContentId + "' from '" + ((BaseModPackage)(object)value.Owner).id + "' to '" + ((BaseModPackage)(object)content.Owner).id + "'") : ("#mod-content added '" + content.ContentId + "' from '" + ((BaseModPackage)(object)content.Owner).id + "'")));
		_customContent[content.ContentId] = content;
	}

	public static bool FixDefaultRenderRowPref(RenderRow r, string id)
	{
		FileInfo fileInfo = PackageIterator.GetFiles("Texture/" + id + ".pref", true).LastOrDefault();
		if (fileInfo == null)
		{
			return false;
		}
		r.pref = SourcePref.ReadFromIni(fileInfo.FullName);
		return true;
	}

	public static void FixDefaultCharaRowPref(SourceChara.Row r)
	{
		if (!r.tag.Contains("usePref") || !FixDefaultRenderRowPref(r, r.id))
		{
			r.pref = new SourcePref
			{
				pivotY = -10
			};
		}
	}

	public static void FixDefaultThingRowPref(SourceThing.Row r)
	{
		if (!r.tag.Contains("usePref") || !FixDefaultRenderRowPref(r, r.id))
		{
			r.pref = new SourcePref
			{
				shadow = 1
			};
		}
	}

	public static List<Thing> GenerateMerchantStock(Card owner, string stockId = null, bool forceRestock = false)
	{
		List<Thing> list = new List<Thing>();
		if (stockId.IsEmpty())
		{
			stockId = owner.GetStr("merchant_override");
		}
		if (stockId.IsEmpty())
		{
			return list;
		}
		string[] array = stockId.Split('|');
		HashSet<string> orCreate = EClass.player.noRestocks.GetOrCreate(owner.trait.IdNoRestock, () => new HashSet<string>());
		string[] array2 = array;
		foreach (string text in array2)
		{
			if (!TryGetContent<CustomMerchantStock>("MerchantStock/" + text, out var content))
			{
				continue;
			}
			foreach (Thing item in content.Generate(owner))
			{
				bool flag = item.GetBool(101);
				if (!(!forceRestock & flag) || !orCreate.Contains(item.trait.IdNoRestock))
				{
					if (flag)
					{
						orCreate.Add(item.trait.IdNoRestock);
					}
					list.Add(item);
				}
			}
		}
		return list;
	}

	public static void RegisterElinEventAttributes()
	{
		ClassCache.modTypes.Add(typeof(ModUtil));
		ClassCache.modTypes.Add(typeof(CustomDramaExpansion));
		foreach (var item3 in AccessorHelper.MembersWith<ElinEventBaseAttribute>(ClassCache.modTypes.Except(_checkedAttributedTypes), true))
		{
			MemberInfo item = item3.Item1;
			ElinEventBaseAttribute[] item2 = item3.Item2;
			foreach (ElinEventBaseAttribute elinEventBaseAttribute in item2)
			{
				try
				{
					if (!(item is PropertyInfo property))
					{
						if (item is MethodInfo method)
						{
							elinEventBaseAttribute.Register(method);
						}
					}
					else
					{
						elinEventBaseAttribute.Register(property);
					}
				}
				catch (Exception ex)
				{
					LogModError("exception while registering attribute '" + elinEventBaseAttribute.GetType().Name + "' from '" + StringHelper.TryToString((object)item, "") + "'\n" + ex.Message, item.DeclaringType);
					Debug.LogException(ex);
				}
			}
		}
		_checkedAttributedTypes.UnionWith(ClassCache.modTypes);
	}

	public static List<string> LoadBookList()
	{
		List<string> list = new List<string>();
		DirectoryInfo[] directories = PackageIterator.GetDirectories("Text", true);
		foreach (DirectoryInfo directoryInfo in directories)
		{
			list.AddRange(Directory.GetDirectories(directoryInfo.FullName));
			Debug.Log((object)("#mod-content loaded book list " + PathStringExtension.ShortPath(directoryInfo)));
		}
		return list;
	}

	public static List<string> LoadTopicFiles()
	{
		List<string> list = new List<string>();
		FileInfo[] files = PackageIterator.GetFiles("Text/Help/_topics.txt", true);
		foreach (FileInfo fileInfo in files)
		{
			list.AddRange(IO.LoadTextArray(fileInfo.FullName));
			Debug.Log((object)("#mod-content loaded book topics " + PathStringExtension.ShortPath(fileInfo)));
		}
		return list;
	}

	public static List<string> LoadExcelDialog()
	{
		List<string> list = new List<string>();
		FileInfo[] files = PackageIterator.GetFiles("Dialog/dialog.xlsx", true);
		foreach (FileInfo fileInfo in files)
		{
			list.Add(fileInfo.FullName);
			Debug.Log((object)("#mod-content loaded dialog " + PathStringExtension.ShortPath(fileInfo)));
		}
		return list;
	}

	public static List<string> LoadAlias()
	{
		List<string> list = new List<string>();
		FileInfo[] files = PackageIterator.GetFiles(Lang.langCode + "/Data/Alias.xlsx", true);
		foreach (FileInfo fileInfo in files)
		{
			list.Add(fileInfo.FullName);
			Debug.Log((object)("#mod-content loaded Alias " + PathStringExtension.ShortPath(fileInfo)));
		}
		return list;
	}

	public static List<string> LoadName()
	{
		List<string> list = new List<string>();
		FileInfo[] files = PackageIterator.GetFiles(Lang.langCode + "/Data/Name.xlsx", true);
		foreach (FileInfo fileInfo in files)
		{
			list.Add(fileInfo.FullName);
			Debug.Log((object)("#mod-content loaded Name " + PathStringExtension.ShortPath(fileInfo)));
		}
		return list;
	}

	public static List<string> LoadCharaTalk()
	{
		List<string> list = new List<string>();
		FileInfo[] files = PackageIterator.GetFiles("Data/chara_talk.xlsx", true);
		foreach (FileInfo fileInfo in files)
		{
			list.Add(fileInfo.FullName);
			Debug.Log((object)("#mod-content loaded chara talk " + PathStringExtension.ShortPath(fileInfo)));
		}
		return list;
	}

	public static List<string> LoadCharaTone()
	{
		List<string> list = new List<string>();
		FileInfo[] files = PackageIterator.GetFiles("Data/chara_tone.xlsx", true);
		foreach (FileInfo fileInfo in files)
		{
			list.Add(fileInfo.FullName);
			Debug.Log((object)("#mod-content loaded chara tone " + PathStringExtension.ShortPath(fileInfo)));
		}
		return list;
	}

	public static Sprite LoadSprite(string spritePath, Vector2? pivot = null, string name = null, int resizeWidth = 0, int resizeHeight = 0)
	{
		//IL_006a: Unknown result type (might be due to invalid IL or missing references)
		//IL_006f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0086: Unknown result type (might be due to invalid IL or missing references)
		//IL_008d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0180: Unknown result type (might be due to invalid IL or missing references)
		//IL_0187: Unknown result type (might be due to invalid IL or missing references)
		if (spritePath.IsEmpty())
		{
			return null;
		}
		if (!spritePath.EndsWith(".png"))
		{
			if (SpriteReplacer.dictModItems.TryGetValue(spritePath, out var value))
			{
				spritePath = value;
			}
			spritePath += ".png";
		}
		if (!File.Exists(spritePath))
		{
			FileInfo[] files = PackageIterator.GetFiles(Path.Combine("Texture", spritePath), true);
			if (files.IsEmpty())
			{
				return null;
			}
			spritePath = files[^1].FullName;
		}
		Vector2 valueOrDefault = pivot.GetValueOrDefault();
		if (!pivot.HasValue)
		{
			valueOrDefault = new Vector2(0.5f, 0.5f);
			pivot = valueOrDefault;
		}
		string text = string.Format("{0}/{1}/{2}/{3}", new object[4] { spritePath, pivot, resizeWidth, resizeHeight });
		if (name == null)
		{
			name = text;
		}
		try
		{
			if (!_cachedTextures.TryGetValue(text, out var value2))
			{
				value2 = IO.LoadPNG(spritePath, (FilterMode)0);
				if ((Object)(object)value2 == (Object)null)
				{
					return null;
				}
				if (resizeWidth != 0 && resizeHeight != 0 && (((Texture)value2).width != resizeWidth || ((Texture)value2).height != resizeHeight))
				{
					Texture2D val = SpriteHelper.Rescale(value2, resizeWidth, resizeHeight, (Material)null);
					Object.Destroy((Object)(object)value2);
					value2 = val;
					((Object)value2).name = text;
				}
			}
			_cachedTextures[text] = value2;
		}
		catch (Exception arg)
		{
			Debug.LogError((object)$"#mod-content failed to load sprite {PathStringExtension.ShortPath(spritePath)}\n{arg}");
			return null;
		}
		Texture2D val2 = _cachedTextures[text];
		Sprite val3 = Sprite.Create(val2, new Rect(0f, 0f, (float)((Texture)val2).width, (float)((Texture)val2).height), pivot.Value, 100f, 0u, (SpriteMeshType)0);
		((Object)val3).name = name;
		return val3;
	}

	public static Sprite AppendSpriteSheet(string id, int resizeWidth = 0, int resizeHeight = 0, string pattern = "@")
	{
		Dictionary<string, string> dictModItems = SpriteReplacer.dictModItems;
		if (!dictModItems.TryGetValue(id, out var value) && pattern != "")
		{
			value = dictModItems.Where((KeyValuePair<string, string> kv) => kv.Key.StartsWith(pattern)).FirstOrDefault((KeyValuePair<string, string> kv) => id.StartsWith(kv.Key[pattern.Length..])).Value;
		}
		string spritePath = value;
		string name = id;
		Sprite val = LoadSprite(spritePath, null, name, resizeWidth, resizeHeight);
		if ((Object)(object)val == (Object)null)
		{
			return null;
		}
		if (SpriteSheet.dict.TryGetValue(id, out var value2) && ((Texture)value2.texture).width == ((Texture)val.texture).width && ((Texture)value2.texture).height == ((Texture)val.texture).height)
		{
			return value2;
		}
		return SpriteSheet.dict[((Object)val).name] = val;
	}

	public static List<string> LoadGodTalk()
	{
		List<string> list = new List<string>();
		FileInfo[] files = PackageIterator.GetFiles("Data/god_talk.xlsx", true);
		foreach (FileInfo fileInfo in files)
		{
			list.Add(fileInfo.FullName);
			Debug.Log((object)("#mod-content loaded god talk " + PathStringExtension.ShortPath(fileInfo)));
		}
		return list;
	}

	public static Dictionary<string, CustomGunEffectData> LoadGunEffects()
	{
		Dictionary<string, CustomGunEffectData> dictionary = new Dictionary<string, CustomGunEffectData>();
		(FileInfo, EMod)[] filesEx = PackageIterator.GetFilesEx("Data/EffectSetting.guns.json", true);
		for (int i = 0; i < filesEx.Length; i++)
		{
			(FileInfo, EMod) tuple = filesEx[i];
			FileInfo item = tuple.Item1;
			EMod item2 = tuple.Item2;
			CustomGunEffectSetting customGunEffectSetting = CustomGunEffectSetting.CreateFromFile(item, item2 as ModPackage);
			_customContent[customGunEffectSetting.ContentId] = (ICustomContent)(object)customGunEffectSetting;
		}
		foreach (CustomGunEffectSetting item3 in _customContent.Values.OfType<CustomGunEffectSetting>())
		{
			item3.Load();
			DictExtension.Merge<string, CustomGunEffectData, Dictionary<string, CustomGunEffectData>>(dictionary, (IDictionary<string, CustomGunEffectData>)item3.items);
			Debug.Log((object)$"#mod-content loaded {item3}");
		}
		return dictionary;
	}

	public static void ImportAllGunEffectSettings()
	{
		foreach (var (key, customGunEffectData2) in LoadGunEffects())
		{
			customGunEffectData2.ResolveSprite();
			EClass.setting.effect.guns[key] = customGunEffectData2;
		}
	}

	public static string ExportAllGunEffectSettings()
	{
		string text = CorePath.rootExe + "/guns.json";
		Dictionary<string, GameSetting.EffectData> dictionary = new Dictionary<string, GameSetting.EffectData>();
		foreach (var (key, effectData2) in EClass.setting.effect.guns)
		{
			GameSetting.EffectData effectData3 = effectData2.Clone();
			if (effectData3.idSprite.IsEmpty() && Object.op_Implicit((Object)(object)effectData2.sprite))
			{
				effectData3.idSprite = ((Object)effectData2.sprite).name;
			}
			dictionary[key] = effectData3;
		}
		File.WriteAllText(text, JsonConvert.SerializeObject((object)dictionary, (Formatting)1, CustomGunEffectData.JsonSettings));
		return $"dumped {dictionary.Count} guns data to {text}";
	}

	private static Effect LoadEffect(string id)
	{
		if (id.IsEmpty())
		{
			return null;
		}
		if (!Object.op_Implicit((Object)(object)_rodTemplate))
		{
			return null;
		}
		string effectId = id.Split('/')[^1];
		Sprite sprite = LoadSprite(effectId);
		if (!Object.op_Implicit((Object)(object)sprite))
		{
			return null;
		}
		Effect effect = Object.Instantiate<Effect>(_rodTemplate);
		((Object)effect).name = effectId;
		effect.sprites = Slice().ToArray();
		Object.DontDestroyOnLoad((Object)(object)effect);
		Debug.Log((object)("#mod-content loaded custom effect '" + effectId + "'"));
		return effect;
		IEnumerable<Sprite> Slice()
		{
			Rect rect = sprite.rect;
			int height = (int)rect.height;
			rect = sprite.rect;
			float frames = rect.width / (float)height;
			if (frames != 0f)
			{
				int i = 0;
				while ((float)i < frames)
				{
					Rect val = new Rect((float)(i * height), 0f, (float)height, (float)height);
					Sprite val2 = Sprite.Create(sprite.texture, val, new Vector2(0.5f, 0.5f * (128f / (float)height)), 100f, 0u, (SpriteMeshType)0);
					((Object)val2).name = $"{effectId}{i:D4}";
					yield return val2;
					int num = i + 1;
					i = num;
				}
			}
		}
	}

	private static void LoadEffectTemplate()
	{
		_rodTemplate = Resources.Load<Effect>("Media/Effect/General/rod");
		if (!Object.op_Implicit((Object)(object)_rodTemplate))
		{
			Debug.LogWarning((object)"#mod-content cannot initialize rod effect template");
		}
	}

	public static DynamicInvoker Call(object instance, params string[] names)
	{
		//IL_000f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0015: Expected Obj, but got Unknown
		return new DynamicInvoker(instance?.GetType(), instance, names, false);
	}

	public static DynamicInvoker Call(Type type, params string[] names)
	{
		//IL_0004: Unknown result type (might be due to invalid IL or missing references)
		//IL_000a: Expected Obj, but got Unknown
		return new DynamicInvoker(type, (object)null, names, false);
	}

	public static DynamicInvoker Call<T>(params string[] names)
	{
		//IL_000d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0013: Expected Obj, but got Unknown
		return new DynamicInvoker(typeof(T), (object)null, names, false);
	}

	public static DynamicInvoker CallType(string typeName, params string[] names)
	{
		//IL_0009: Unknown result type (might be due to invalid IL or missing references)
		//IL_000f: Expected Obj, but got Unknown
		return new DynamicInvoker(DynamicReflection.FindType(typeName), (object)null, names, false);
	}

	public static DynamicInvoker Construct(Type type)
	{
		return DynamicInvoker.Constructor(type);
	}

	public static DynamicInvoker Construct<T>()
	{
		return DynamicInvoker.Constructor(typeof(T));
	}

	public static DynamicInvoker ConstructType(string typeName)
	{
		return DynamicInvoker.Constructor(DynamicReflection.FindType(typeName));
	}

	public static DynamicAccessor Access(object instance, params string[] names)
	{
		//IL_000e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0014: Expected Obj, but got Unknown
		return new DynamicAccessor(instance?.GetType(), instance, names);
	}

	public static DynamicAccessor Access(Type type, params string[] names)
	{
		//IL_0003: Unknown result type (might be due to invalid IL or missing references)
		//IL_0009: Expected Obj, but got Unknown
		return new DynamicAccessor(type, (object)null, names);
	}

	public static DynamicAccessor Access<T>(params string[] names)
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0012: Expected Obj, but got Unknown
		return new DynamicAccessor(typeof(T), (object)null, names);
	}

	public static DynamicAccessor AccessType(string typeName, params string[] names)
	{
		//IL_0008: Unknown result type (might be due to invalid IL or missing references)
		//IL_000e: Expected Obj, but got Unknown
		return new DynamicAccessor(DynamicReflection.FindType(typeName), (object)null, names);
	}

	public static DynamicTarget Target(Type type, params string[] names)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0008: Expected Obj, but got Unknown
		return new DynamicTarget(type, names);
	}

	public static DynamicTarget Target<T>(params string[] names)
	{
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0011: Expected Obj, but got Unknown
		return new DynamicTarget(typeof(T), names);
	}

	public static DynamicTarget TargetType(string typeName, params string[] names)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000d: Expected Obj, but got Unknown
		return new DynamicTarget(DynamicReflection.FindType(typeName), names);
	}

	public static MethodInfo FindMethod(Type type, params string[] names)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		return new DynamicTarget(type, names).Get();
	}

	public static MethodInfo FindMethod<T>(params string[] names)
	{
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		return new DynamicTarget(typeof(T), names).Get();
	}

	public static MethodInfo FindGetter(Type type, params string[] names)
	{
		return DynamicTarget.Accessor(type, names, false);
	}

	public static MethodInfo FindGetter<T>(params string[] names)
	{
		return DynamicTarget.Accessor(typeof(T), names, false);
	}

	public static MethodInfo FindSetter(Type type, params string[] names)
	{
		return DynamicTarget.Accessor(type, names, true);
	}

	public static MethodInfo FindSetter<T>(params string[] names)
	{
		return DynamicTarget.Accessor(typeof(T), names, true);
	}

	public static ConstructorInfo FindConstructor(Type type, params Type[] paramTypes)
	{
		return DynamicTarget.Constructor(type, paramTypes);
	}

	public static ConstructorInfo FindConstructor<T>(params Type[] paramTypes)
	{
		return DynamicTarget.Constructor(typeof(T), paramTypes);
	}

	public static Type FindType(string typeName)
	{
		return DynamicReflection.FindType(typeName);
	}

	public static T Coerce<T>(object value)
	{
		return DynamicReflection.Coerce<T>(value);
	}

	public static SerializableSoundData GetSoundMeta(string soundPath)
	{
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0034: Expected Obj, but got Unknown
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0049: Unknown result type (might be due to invalid IL or missing references)
		//IL_004f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0054: Unknown result type (might be due to invalid IL or missing references)
		//IL_005b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0065: Expected Obj, but got Unknown
		//IL_006f: Expected Obj, but got Unknown
		string path = Path.ChangeExtension(soundPath, ".json");
		SerializableSoundData val;
		if (File.Exists(path))
		{
			try
			{
				val = IO.LoadFile<SerializableSoundData>(path);
				if ((int)val.dataVersion == 0)
				{
					return val;
				}
			}
			catch
			{
			}
		}
		val = new SerializableSoundData();
		if (PathStringExtension.NormalizePath(soundPath).Contains("/Sound/BGM/"))
		{
			((SerializableSoundDataV1)val).type = (Type)10;
			((SerializableSoundDataV1)val).bgmDataOptional = new SerializableBGMData
			{
				parts = new List<Part>
				{
					new Part()
				}
			};
		}
		IO.SaveFile(path, val);
		return val;
	}

	public static AudioType GetAudioType(string extension)
	{
		//IL_0043: Unknown result type (might be due to invalid IL or missing references)
		//IL_0057: Unknown result type (might be due to invalid IL or missing references)
		//IL_0048: Unknown result type (might be due to invalid IL or missing references)
		//IL_004d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0052: Unknown result type (might be due to invalid IL or missing references)
		//IL_0056: Unknown result type (might be due to invalid IL or missing references)
		return extension.ToLowerInvariant().Trim() switch
		{
			".acc" => (AudioType)1, 
			".mp3" => (AudioType)13, 
			".ogg" => (AudioType)14, 
			".wav" => (AudioType)20, 
			_ => (AudioType)0, 
		};
	}

	public static SoundData LoadSoundData(string soundId)
	{
		if (!MOD.sounds.TryGetValue(soundId, out var value) || !value.Exists)
		{
			return null;
		}
		return LoadSoundData(value);
	}

	public static SoundData LoadSoundData(FileInfo soundFile)
	{
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		//IL_0034: Invalid comparison between Unknown and I4
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_0080: Unknown result type (might be due to invalid IL or missing references)
		//IL_0086: Invalid comparison between Unknown and I4
		//IL_00f6: Unknown result type (might be due to invalid IL or missing references)
		//IL_017f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0148: Unknown result type (might be due to invalid IL or missing references)
		//IL_0152: Expected Obj, but got Unknown
		//IL_015e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0168: Expected Obj, but got Unknown
		string fileNameWithoutExtension = Path.GetFileNameWithoutExtension(soundFile.FullName);
		string fullName = soundFile.FullName;
		AudioType audioType = GetAudioType(soundFile.Extension);
		bool flag = PathStringExtension.NormalizePath(fullName).Contains("/BGM/") && (int)audioType == 14;
		UnityWebRequest audioClip = AudioClipStream.GetAudioClip("file://" + fullName, audioType, false, flag);
		try
		{
			audioClip.SendWebRequest();
			Stopwatch stopwatch = Stopwatch.StartNew();
			while (!audioClip.isDone && stopwatch.ElapsedMilliseconds < 5000)
			{
				Thread.Sleep(1);
			}
			if ((int)audioClip.result != 1)
			{
				Debug.LogError((object)("#sound '" + fileNameWithoutExtension + "' failed to load: " + audioClip.error.IsEmpty("timeout")));
				return null;
			}
			AudioClip content = DownloadHandlerAudioClip.GetContent(audioClip);
			int? num = ((content != null) ? new int?(content.samples) : ((int?)null));
			if (!num.HasValue || num.GetValueOrDefault() <= 0)
			{
				Debug.LogError((object)$"#sound '{fileNameWithoutExtension}' sample is null: {audioType}");
				return null;
			}
			((Object)content).name = fileNameWithoutExtension;
			SoundData val = GetSoundMeta(fullName).ToSoundData();
			BGMData val2 = (BGMData)(object)((val is BGMData) ? val : null);
			if (val2 != null)
			{
				val2._name = Path.GetFileNameWithoutExtension(fullName);
				if (val2.song == null)
				{
					val2.song = new SongData();
					val2.song.parts.Add(new Part());
				}
			}
			val.clip = content;
			((Object)val).name = fileNameWithoutExtension;
			Debug.Log((object)$"#sound '{fileNameWithoutExtension}' loaded: {audioType}/{content.length}s");
			SoundManager.current.dictData[fileNameWithoutExtension] = val;
			return val;
		}
		finally
		{
			((IDisposable)audioClip)?.Dispose();
		}
	}

	public static void AddOrReplaceBGM(string bgmId)
	{
		List<BGMData> bgms = Core.Instance.refs.bgms;
		Dictionary<int, BGMData> dictBGM = Core.Instance.refs.dictBGM;
		SoundData val = LoadSoundData(bgmId);
		BGMData val2 = (BGMData)(object)((val is BGMData) ? val : null);
		if ((Object)(object)val2 == (Object)null)
		{
			return;
		}
		((Object)val2).name = bgmId.Replace("BGM/", "");
		if (val2.id <= 0)
		{
			Match match = Regex.Match(((Object)val2).name, "^(\\d+)(?:_(.*))?$");
			if (match.Success)
			{
				int id = match.Groups[1].Value.ToInt();
				string text = (match.Groups[2].Success ? match.Groups[2].Value : null);
				val2.id = id;
				if (!text.IsEmpty())
				{
					((Object)val2).name = text;
				}
			}
			else
			{
				val2.id = bgms.Count + 1;
				Debug.Log((object)$"#sound bgm unassigned/{val2.id}/{((Object)val2).name}");
			}
		}
		if (dictBGM.TryGetValue(val2.id, out var value))
		{
			((SoundData)value).clip = ((SoundData)val2).clip;
			Debug.Log((object)$"#sound bgm replace/{val2.id}/{((Object)value).name}/>/{((Object)val2).name}");
		}
		else
		{
			bgms.Add(val2);
			dictBGM[val2.id] = val2;
			Debug.Log((object)$"#sound bgm addon/{val2.id}/{((Object)val2).name}");
		}
	}

	public static ModPackage FindSoundPackage(string soundId)
	{
		return ((BaseModManager)(object)ModManagerCore.Instance).packages.OfType<ModPackage>().LastOrDefault((ModPackage p) => Enumerable.Contains(((EMod)p).sounds.Keys, soundId));
	}

	public static Playlist CreatePlaylist(ref List<int> bgmIds, Playlist mold = null)
	{
		//IL_00a2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b3: Expected Obj, but got Unknown
		Playlist val = EClass.Sound.plBlank.Instantiate<Playlist>();
		if (bgmIds.Count == 0 && Object.op_Implicit((Object)(object)mold))
		{
			bgmIds = mold.ToInts();
			val.shuffle = mold.shuffle;
			val.minSwitchTime = mold.minSwitchTime;
			val.nextBGMOnSwitch = mold.nextBGMOnSwitch;
			val.ignoreLoop = mold.ignoreLoop;
			val.keepBGMifSamePlaylist = mold.keepBGMifSamePlaylist;
			((Object)val).name = ((Object)mold).name;
		}
		foreach (int bgmId in bgmIds)
		{
			if (EClass.core.refs.dictBGM.TryGetValue(bgmId, out var value))
			{
				val.list.Add(new Item
				{
					data = value
				});
			}
		}
		return val;
	}

	public static void SetBGMKnown(int bgmId, bool known = true)
	{
		known &= EClass.core.refs.dictBGM.ContainsKey(bgmId);
		if (known)
		{
			EClass.player.knownBGMs.Add(bgmId);
		}
		else
		{
			EClass.player.knownBGMs.Remove(bgmId);
		}
	}

	[Obsolete("use ImportModSourceSheets for proper caching and localizaiton support")]
	public static void ImportExcel(string pathToExcelFile, string sheetName, SourceData source)
	{
		//IL_002d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Expected Obj, but got Unknown
		Debug.Log((object)("ImportExcel source:" + ((object)source)?.ToString() + " Path:" + pathToExcelFile));
		using FileStream fileStream = File.Open(pathToExcelFile, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
		XSSFWorkbook val = new XSSFWorkbook((Stream)fileStream);
		for (int i = 0; i < val.NumberOfSheets; i++)
		{
			ISheet sheetAt = val.GetSheetAt(i);
			if (sheetAt.SheetName != sheetName)
			{
				continue;
			}
			Debug.Log((object)("Importing Sheet:" + sheetName));
			try
			{
				ExcelParser.path = pathToExcelFile;
				if (!source.ImportData(sheetAt, new FileInfo(pathToExcelFile).Name, overwrite: true))
				{
					Debug.LogError((object)ERROR.msg);
					break;
				}
				Debug.Log((object)("Imported " + sheetAt.SheetName));
				source.Reset();
			}
			catch (Exception ex)
			{
				Debug.LogError((object)("[Error] Skipping import " + sheetAt.SheetName + " :" + ex.Message + "/" + ex.Source + "/" + ex.StackTrace));
				break;
			}
		}
	}

	public static SourceData FindSourceByName(string sourceData)
	{
		return sourceImporter.FindSourceByName(sourceData);
	}

	public static void ImportModSourceSheets(string modId)
	{
		try
		{
			SourceCache.InvalidateCacheVersion();
			EMod valueOrDefault = ((ModManagerCore)ModManager.Instance).MappedPackages.GetValueOrDefault(modId);
			if (valueOrDefault == null)
			{
				return;
			}
			List<string> list = new List<string>();
			foreach (FileInfo sourceSheet in valueOrDefault.Mapping.SourceSheets)
			{
				sourceImporter.fileProviders[sourceSheet.FullName] = valueOrDefault;
				list.Add(sourceSheet.FullName);
			}
			sourceImporter.ImportFilesCached(list);
			Debug.Log((object)("#source finished importing workbooks from " + modId));
		}
		catch (Exception ex)
		{
			Debug.LogException(ex);
		}
	}

	public static void ImportAllModSourceSheets()
	{
		try
		{
			SourceCache.InvalidateCacheVersion();
			SourceImporter.HotInit(new SourceData[2]
			{
				EClass.sources.elements,
				EClass.sources.materials
			});
			List<string> list = new List<string>();
			foreach (BaseModPackage package in ((BaseModManager)(object)ModManager.Instance).packages)
			{
				if (!(package is ModPackage modPackage) || !package.activated || package.id == null)
				{
					continue;
				}
				foreach (FileInfo sourceSheet in ((EMod)modPackage).Mapping.SourceSheets)
				{
					if (!sourceSheet.Name.StartsWith(".") && !sourceSheet.Name.Contains('~'))
					{
						sourceImporter.fileProviders[sourceSheet.FullName] = (EMod)(object)modPackage;
						list.Add(sourceSheet.FullName);
					}
				}
			}
			sourceImporter.ImportFilesCached(list);
		}
		catch (Exception ex)
		{
			Debug.LogException(ex);
		}
		Debug.Log((object)"#source finished importing workbooks");
	}

	public static string ExportSourceDataCsv(string sourceData, string delimiter = ",")
	{
		SourceData sourceData2 = FindSourceByName(sourceData);
		if ((Object)(object)sourceData2 == (Object)null)
		{
			return "";
		}
		IReadOnlyDictionary<string, string> typeMapping = sourceData2.GetTypeMapping();
		(string, string)[] array = (from kv in sourceData2.GetRowMapping()
			orderby kv.Value
			select (column: kv.Key, type: typeMapping[kv.Key])).ToArray();
		StringBuilder stringBuilder = new StringBuilder();
		stringBuilder.AppendLine(string.Join(delimiter, array.Select(((string column, string type) p) => p.column)));
		stringBuilder.AppendLine(string.Join(delimiter, array.Select(((string column, string type) p) => p.type)));
		SourceData.BaseRow[] array2 = sourceData2.ExportRows();
		foreach (SourceData.BaseRow baseRow in array2)
		{
			List<string> list = new List<string>();
			(string, string)[] array3 = array;
			for (int num2 = 0; num2 < array3.Length; num2++)
			{
				(string, string) tuple = array3[num2];
				string item = tuple.Item1;
				string item2 = tuple.Item2;
				object value = baseRow.GetRowFields()[item].GetValue(baseRow);
				object obj = value;
				IEnumerable enumerable;
				if (!(obj is int[] array4))
				{
					if (!(obj is int key))
					{
						if (obj is string item3)
						{
							list.Add(item3);
							continue;
						}
						enumerable = obj as IEnumerable;
						if (enumerable != null)
						{
							goto IL_024a;
						}
					}
					else if (item2 == "element_id")
					{
						list.Add(EClass.sources.elements.map[key].alias);
						continue;
					}
					list.Add(value.ToString());
					continue;
				}
				if (!(item2 == "elements"))
				{
					enumerable = (IEnumerable)obj;
					goto IL_024a;
				}
				List<string> list2 = new List<string>();
				for (int num3 = 0; num3 < array4.Length - 1; num3 += 2)
				{
					string alias = EClass.sources.elements.map[array4[num3]].alias;
					string text = array4[num3 + 1].ToString();
					list2.Add(alias + "/" + text);
				}
				string item4 = string.Join(',', list2);
				list.Add(item4);
				continue;
				IL_024a:
				string item5 = string.Join(',', enumerable.OfType<object>());
				list.Add(item5);
			}
			IEnumerable<string> values = list.Select((string f) =>
			{
				string text2 = f.Replace("\r", "").Replace("\n", "\\n").Replace("\"", "\"\"");
				return (!text2.IsEmpty()) ? ("\"" + text2 + "\"") : "";
			});
			stringBuilder.AppendLine(string.Join(delimiter, values));
		}
		return stringBuilder.ToString();
	}

	public static void ExportAllSourceDataCsv(string dir)
	{
		IO.CreateDirectory(dir);
		foreach (string key in SourceMapping.Keys)
		{
			File.WriteAllText(Path.Combine(dir, key + ".csv"), ExportSourceDataCsv(key));
		}
	}

	public static string ExportSourceDataJson(string sourceData, Formatting format = (Formatting)1)
	{
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		SourceData sourceData2 = FindSourceByName(sourceData);
		if ((Object)(object)sourceData2 == (Object)null)
		{
			return "";
		}
		return JsonConvert.SerializeObject((object)sourceData2.ExportRows(), format, GameIOContext.Settings);
	}

	public static void ExportAllSourceDataJson(string dir)
	{
		IO.CreateDirectory(dir);
		foreach (string key in SourceMapping.Keys)
		{
			File.WriteAllText(Path.Combine(dir, key + ".json"), ExportSourceDataJson(key, (Formatting)1));
		}
	}

	public static void AddContextMenuEntry(Action onClick, string menuEntry, string displayName = "")
	{
		if (onClick == null || menuEntry.IsEmpty())
		{
			return;
		}
		string[] array = menuEntry.Split('/', StringSplitOptions.RemoveEmptyEntries);
		List<ContextMenuProxy> children = contextMenuProxies;
		for (int i = 0; i < array.Length; i++)
		{
			bool flag = i < array.Length - 1;
			string part = array[i];
			ContextMenuProxy contextMenuProxy = children.Find((ContextMenuProxy p) => p.MenuEntry == part);
			if (contextMenuProxy == null)
			{
				contextMenuProxy = new ContextMenuProxy(flag ? part : displayName, part)
				{
					onClick = (((i == array.Length - 1) & flag) ? null : new Action(SafeInvoke)),
					isMenu = flag
				};
				children.Add(contextMenuProxy);
			}
			else if (contextMenuProxy.isMenu != flag)
			{
				Debug.LogWarning((object)("#mod-content attempt to add context menu entry with same name but different types\n" + part + " -> " + (contextMenuProxy.isMenu ? "submenu" : "button")));
				return;
			}
			children = contextMenuProxy.children;
		}
		Debug.Log((object)("#mod-content added context menu entry '" + menuEntry + "' from '" + StringHelper.TryToString((object)onClick.Method, "") + "'"));
		void SafeInvoke()
		{
			try
			{
				onClick();
			}
			catch (Exception ex)
			{
				Debug.LogException(ex);
			}
		}
	}

	public static void RemoveContextMenuEntry(string entry)
	{
		string[] array = entry.Split('/', StringSplitOptions.RemoveEmptyEntries);
		if (array.Length == 0)
		{
			return;
		}
		List<ContextMenuProxy> children = contextMenuProxies;
		ContextMenuProxy contextMenuProxy = null;
		List<ContextMenuProxy> list = null;
		string[] array2 = array;
		foreach (string part in array2)
		{
			contextMenuProxy = children.Find((ContextMenuProxy p) => p.MenuEntry == part);
			if (contextMenuProxy == null)
			{
				return;
			}
			list = children;
			children = contextMenuProxy.children;
		}
		list?.Remove(contextMenuProxy);
	}
}
