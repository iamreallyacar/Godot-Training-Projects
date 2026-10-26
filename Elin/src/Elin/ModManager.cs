using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using HeathenEngineering.SteamworksIntegration;
using HeathenEngineering.SteamworksIntegration.API;
using IniParser.Model;
using Steamworks;
using UnityEngine;
using UnityEngine.Events;
using UnityEngine.UI;

[Serializable]
public class ModManager : ModManagerCore
{
	private sealed class WorkshopDownload
	{
		public readonly WorkshopItem item;

		public readonly BaseModPackage package;

		public readonly bool isUpdate;

		public float lastChange;

		public float progress;

		public string Title
		{
			get
			{
				//IL_0021: Unknown result type (might be due to invalid IL or missing references)
				//IL_0026: Unknown result type (might be due to invalid IL or missing references)
				return package.title.IsEmpty(item.Title).IsEmpty(((object)item.FileId/*cast due to constrained. prefix*/).ToString());
			}
		}

		public WorkshopDownload(BaseModPackage package, float now)
		{
			//IL_0014: Unknown result type (might be due to invalid IL or missing references)
			//IL_001e: Expected Obj, but got Unknown
			this.package = package;
			item = (WorkshopItem)package.item;
			isUpdate = package.installed;
			lastChange = now;
		}
	}

	public static List<object> ListPluginObject = new List<object>();

	public static bool disableMod;

	private LoadingScreen _loading;

	public List<FileInfo> replaceFiles = new List<FileInfo>();

	public readonly List<ModGroup> emptyGroups = new List<ModGroup>();

	private HashSet<ulong> _subscribedItems;

	private readonly HashSet<ulong> _blockedItems = new HashSet<ulong>();

	private int _missingContent;

	public static List<string> ListChainLoad => BaseModManager.listChainLoad;

	public static DirectoryInfo DirWorkshop => ((BaseModManager)(object)Instance).dirWorkshop;

	public static bool IsInitialized => BaseModManager.isInitialized;

	public static ModManager Instance => (ModManager)(object)BaseModManager.Instance;

	public override void Init(string path, string defaultPackage = "_Elona")
	{
		//IL_005d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0062: Unknown result type (might be due to invalid IL or missing references)
		((BaseModManager)this).Init(path, defaultPackage);
		Debug.Log((object)("IsOffline:" + BaseCore.IsOffline));
		IniData elinIni = Core.GetElinIni();
		if (elinIni != null)
		{
			if (BaseCore.IsOffline)
			{
				string key = elinIni.GetKey("path_workshop");
				if (!key.IsEmpty())
				{
					((BaseModManager)this).dirWorkshop = new DirectoryInfo(key);
				}
			}
			else
			{
				string path2 = Path.Combine(Client.GetAppInstallDirectory(AppData.op_Implicit(SteamSettings.behaviour.settings.applicationId)), "../../workshop/content/2135150");
				((BaseModManager)this).dirWorkshop = new DirectoryInfo(path2);
				elinIni.Global["path_workshop"] = ((BaseModManager)this).dirWorkshop.FullName;
				Core.SaveElinIni(elinIni);
			}
		}
		if ((!(((BaseModManager)this).dirWorkshop?.Exists)) ?? true)
		{
			((BaseModManager)this).dirWorkshop = null;
		}
		Debug.Log((object)("Workshop:" + ((BaseModManager)this).dirWorkshop));
		Debug.Log((object)("Packages:" + BaseModManager.rootMod));
		Debug.Log((object)("Core Mod:" + BaseModManager.rootDefaultPacakge));
	}

	public static string FormatLoadOrder(BaseModPackage p)
	{
		string arg = p.dirInfo?.FullName;
		int num = (p.willActivate ? 1 : 0);
		if (ModLoadOrderPreset.IsValidId(p.id))
		{
			return $"{arg},{num},{p.id.Trim()}";
		}
		return "";
	}

	public void SaveLoadOrder()
	{
		SplitGroups();
		if (disableMod)
		{
			return;
		}
		List<string> list = new List<string>();
		ModGroup modGroup = null;
		foreach (ModGroup emptyGroup in emptyGroups)
		{
			if (emptyGroup.after == null)
			{
				list.Add((modGroup = emptyGroup).ToString());
			}
		}
		foreach (BaseModPackage package in ((BaseModManager)this).packages)
		{
			string str = package.dirInfo?.FullName;
			string text = ((package.builtin || str.IsEmpty()) ? "" : FormatLoadOrder(package));
			if (!text.IsEmpty())
			{
				if (package.group != modGroup)
				{
					modGroup = package.group;
					list.Add(modGroup?.ToString() ?? "#group");
				}
				list.Add(text);
			}
			foreach (ModGroup emptyGroup2 in emptyGroups)
			{
				if (emptyGroup2.after == package)
				{
					list.Add((modGroup = emptyGroup2).ToString());
				}
			}
		}
		File.WriteAllLines(CorePath.PathLoadOrder, list);
	}

	public void SplitGroups()
	{
		HashSet<ModGroup> hashSet = new HashSet<ModGroup>();
		ModGroup modGroup = null;
		ModGroup modGroup2 = null;
		foreach (BaseModPackage package in ((BaseModManager)this).packages)
		{
			if (package.group != modGroup)
			{
				modGroup = package.group;
				modGroup2 = ((modGroup == null || hashSet.Add(modGroup)) ? modGroup : modGroup.Clone());
			}
			package.group = modGroup2;
		}
		foreach (ModGroup emptyGroup in emptyGroups)
		{
			foreach (BaseModPackage package2 in ((BaseModManager)this).packages)
			{
				if (package2.group != null && package2.group == emptyGroup.after?.group)
				{
					emptyGroup.after = package2;
				}
			}
		}
	}

	public void LoadLoadOrder()
	{
		emptyGroups.Clear();
		foreach (BaseModPackage package in ((BaseModManager)this).packages)
		{
			package.orderIndex = -1;
			package.group = null;
		}
		string pathLoadOrder = CorePath.PathLoadOrder;
		if (!File.Exists(pathLoadOrder))
		{
			return;
		}
		Dictionary<string, BaseModPackage> dictionary = new Dictionary<string, BaseModPackage>(StringComparer.OrdinalIgnoreCase);
		Dictionary<string, BaseModPackage> dictionary2 = new Dictionary<string, BaseModPackage>();
		foreach (BaseModPackage package2 in ((BaseModManager)this).packages)
		{
			if (!package2.builtin)
			{
				string text = NormalizeOrderPath(package2.dirInfo?.FullName);
				if (!text.IsEmpty())
				{
					dictionary.TryAdd(text, package2);
				}
				string text2 = BaseModPackage.NormalizeId(package2.id);
				if (!text2.IsEmpty())
				{
					dictionary2.TryAdd(text2, package2);
				}
			}
		}
		int num = 0;
		int num2 = 0;
		ModGroup modGroup = null;
		BaseModPackage after = null;
		HashSet<BaseModPackage> hashSet = new HashSet<BaseModPackage>();
		foreach (string item in File.ReadAllLines(pathLoadOrder).Append("#group"))
		{
			string path;
			bool activate;
			string id;
			if (ModGroup.TryParse(item, out var group))
			{
				if (modGroup != null && num2 == 0)
				{
					modGroup.after = after;
					emptyGroups.Add(modGroup);
				}
				modGroup = group;
				num2 = 0;
			}
			else if (ParseLoadOrderLine(item, out path, out activate, out id))
			{
				num2++;
				if (!dictionary.TryGetValue(NormalizeOrderPath(path), out var value))
				{
					dictionary2.TryGetValue(BaseModPackage.NormalizeId(id) ?? "", out value);
				}
				if (value != null && hashSet.Add(value))
				{
					value.orderIndex = num;
					value.willActivate = activate;
					value.group = modGroup;
					after = value;
					num++;
				}
			}
		}
		static bool ParseLoadOrderLine(string line, out string reference, out bool reference2, out string reference3)
		{
			reference = null;
			reference2 = true;
			reference3 = null;
			if (line.IsEmpty() || line.Trim().IsEmpty())
			{
				return false;
			}
			int num3 = line.LastIndexOf(',');
			if (num3 <= 0)
			{
				return false;
			}
			string text3 = line[(num3 + 1)..].Trim();
			if (text3 == "0" || text3 == "1")
			{
				reference = line[..num3];
				reference2 = text3 == "1";
				return !reference.IsEmpty();
			}
			int num4 = line.LastIndexOf(',', num3 - 1);
			if (num4 <= 0)
			{
				return false;
			}
			string text4 = line[(num4 + 1)..num3].Trim();
			if (text4 != "0" && text4 != "1")
			{
				return false;
			}
			reference = line[..num4];
			reference2 = text4 == "1";
			reference3 = text3;
			return !reference.IsEmpty();
		}
	}

	private static string NormalizeOrderPath(string path)
	{
		if (!path.IsEmpty())
		{
			return PathStringExtension.NormalizePath(path).TrimEnd('/');
		}
		return "";
	}

	public static string GetPresetPath(string name)
	{
		return CorePath.PathLoadOrderPreset + PathStringExtension.SanitizeFileName(name, '_') + ".txt";
	}

	public List<FileInfo> ListPresets()
	{
		if (!Directory.Exists(CorePath.PathLoadOrderPreset))
		{
			return new List<FileInfo>();
		}
		return new DirectoryInfo(CorePath.PathLoadOrderPreset).GetFiles("*.txt", SearchOption.TopDirectoryOnly).OrderBy((FileInfo f) => f.Name, StringComparer.OrdinalIgnoreCase).ToList();
	}

	public bool SavePreset(string name, out string path)
	{
		path = GetPresetPath(name);
		Preset val = ModLoadOrderPreset.Save((IEnumerable<BaseModPackage>)((BaseModManager)this).packages, name, EClass.core.version.GetText());
		if (disableMod || val.entries.Count == 0)
		{
			return false;
		}
		Directory.CreateDirectory(CorePath.PathLoadOrderPreset);
		File.WriteAllText(path, ModLoadOrderPreset.Serialize(val));
		return true;
	}

	public bool TryLoadPresetFile(FileInfo file, out Preset preset, out string error)
	{
		preset = null;
		string text;
		try
		{
			text = File.ReadAllText(file.FullName);
		}
		catch (Exception ex)
		{
			error = ex.Message;
			return false;
		}
		if (!ModLoadOrderPreset.TryParse(text, ref preset, ref error))
		{
			return false;
		}
		if (preset.name.IsEmpty())
		{
			preset.name = Path.GetFileNameWithoutExtension(file.Name);
		}
		return true;
	}

	public ApplyResult ApplyPreset(Preset preset, bool disableOthers = true)
	{
		ApplyResult result = ModLoadOrderPreset.Apply(((BaseModManager)this).packages, preset, disableOthers);
		SaveLoadOrder();
		return result;
	}

	public IEnumerator RefreshMods(Action onComplete, bool syncMods)
	{
		if (Object.op_Implicit((Object)(object)_loading))
		{
			Object.Destroy((Object)(object)((Component)_loading).gameObject);
		}
		_loading = Util.Instantiate<LoadingScreen>("LoadingScreen", (Component)null);
		bool flag = (!BaseCore.IsOffline & syncMods) && Client.GetNumSubscribedItems() != 0;
		WaitForEndOfFrame awaiter = new WaitForEndOfFrame();
		((BaseModManager)this).packages.Clear();
		_subscribedItems = null;
		_blockedItems.Clear();
		_missingContent = 0;
		disableMod |= Application.isEditor && EClass.debug.skipMod;
		LoadLocalPackages();
		LoadCustomPackage();
		if (!disableMod && ((BaseModManager)this).dirWorkshop != null)
		{
			_loading.Log("Loading workshop contents...");
			if (flag)
			{
				yield return LoadWorkshopPackages();
			}
			LoadCachedWorkshopPackages();
		}
		InitPackagesMeta();
		SortPackages();
		List<BaseModPackage> list = ((BaseModManager)this).packages.Where((BaseModPackage p) => p.CanActivate && !p.parseError.IsEmpty()).ToList();
		if (list.Count > 0)
		{
			Halt(list);
			yield break;
		}
		_loading.Log($"Total number of mods:{((BaseModManager)this).packages.Count}");
		_loading.Log("Activating Mods...");
		yield return awaiter;
		ActivatePackages();
		MapActivatedPackages();
		BaseModManager.isInitialized = true;
		yield return awaiter;
		onComplete?.Invoke();
		if (Object.op_Implicit((Object)(object)_loading))
		{
			Object.Destroy((Object)(object)((Component)_loading).gameObject);
		}
		yield return null;
	}

	private void Halt(List<BaseModPackage> broken)
	{
		List<string> list = broken.Select((BaseModPackage p) => p.title.IsEmpty(p.dirInfo?.Name) + ": package.xml does not parse - " + p.parseError).ToList();
		list.Add("Fix the package.xml, or unsubscribe / delete the mod, then restart the game.");
		string text = string.Join("\n", list);
		Debug.LogError((object)("#mod game will not start:\n" + text));
		EGui.CreatePopup((Func<UpdateInfo>)(() =>
		{
			//IL_0010: Unknown result type (might be due to invalid IL or missing references)
			//IL_0016: Expected Obj, but got Unknown
			return new UpdateInfo(text, (Texture2D)null, (Color?)null);
		}), (Func<EGui, bool>)((EGui _) => false), 10f);
	}

	private void SortPackages()
	{
		LoadLoadOrder();
		List<BaseModPackage> list = ModOrder.SolveOrder(((BaseModManager)this).packages, true);
		if (list.Count != ((BaseModManager)this).packages.Count)
		{
			Debug.LogError((object)$"#mod order {list.Count} of {((BaseModManager)this).packages.Count} packages");
			return;
		}
		((BaseModManager)this).packages.Clear();
		((BaseModManager)this).packages.AddRange(list);
		SplitGroups();
	}

	private void MapActivatedPackages()
	{
		foreach (BaseModPackage item in ((BaseModManager)this).packages.Where((BaseModPackage p) => p.activated && !p.id.IsEmpty()))
		{
			base.mappedPackages[item.id] = (EMod)(object)(item as ModPackage);
		}
	}

	public ModPackage AddPackage(DirectoryInfo dir, bool isInPackages = false)
	{
		//IL_002b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0035: Expected Obj, but got Unknown
		ModPackage modPackage = new ModPackage
		{
			dirInfo = new DirectoryInfo(PathStringExtension.NormalizePath(dir.FullName)),
			installed = true,
			isInPackages = isInPackages,
			Mapping = new FileMapping(dir)
		};
		((BaseModManager)this).packages.Add((BaseModPackage)(object)modPackage);
		return modPackage;
	}

	public ModPackage AddWorkshopPackage(WorkshopItem item, bool isInPackages = false)
	{
		//IL_0001: Unknown result type (might be due to invalid IL or missing references)
		//IL_006c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0071: Unknown result type (might be due to invalid IL or missing references)
		//IL_0025: Unknown result type (might be due to invalid IL or missing references)
		//IL_002a: Unknown result type (might be due to invalid IL or missing references)
		ulong num = default;
		string text = default;
		DateTime dateTime = default;
		bool itemInstallInfo = Client.GetItemInstallInfo(item.FileId, ref num, ref text, ref dateTime);
		if (text.IsEmpty())
		{
			text = Path.Combine(DirWorkshop.FullName, ((object)item.FileId/*cast due to constrained. prefix*/).ToString());
		}
		DirectoryInfo directoryInfo = new DirectoryInfo(text);
		itemInstallInfo &= directoryInfo.Exists;
		ModPackage modPackage = AddPackage(directoryInfo, isInPackages);
		((BaseModPackage)(object)modPackage).installed = itemInstallInfo;
		((BaseModPackage)(object)modPackage).banned = item.IsBanned;
		((EMod)modPackage).workshopId = ((object)item.FileId/*cast due to constrained. prefix*/).ToString();
		((BaseModPackage)(object)modPackage).item = item;
		return modPackage;
	}

	public int CountUserMod()
	{
		return ((BaseModManager)this).packages.Count((BaseModPackage p) => !p.builtin);
	}

	public void LoadLocalPackages()
	{
		_loading.Log("Loading local Package...");
		DirectoryInfo[] directories = new DirectoryInfo(BaseModManager.rootMod).GetDirectories();
		Array.Reverse(directories);
		DirectoryInfo[] array = directories;
		foreach (DirectoryInfo directoryInfo in array)
		{
			if (!disableMod || BaseModPackage.IsBuiltinDir(directoryInfo.Name))
			{
				if (directoryInfo.Name == "Mod_FixedPackageLoader")
				{
					IO.DeleteDirectory(directoryInfo.FullName);
				}
				else
				{
					AddPackage(directoryInfo, isInPackages: true);
				}
			}
		}
	}

	public void LoadCustomPackage()
	{
		_loading.Log("Loading user Custom...");
		DirectoryInfo[] directories = new DirectoryInfo(CorePath.custom).GetDirectories();
		ModPackage package = new ModPackage();
		DirectoryInfo[] array = directories;
		foreach (DirectoryInfo dir in array)
		{
			((BaseModManager)(object)this).ParseExtra(dir, (BaseModPackage)(object)package);
		}
	}

	public void InitPackagesMeta()
	{
		Text status = _loading.Log("Initializing mods...");
		HashSet<BaseModPackage> hashSet = new HashSet<BaseModPackage>();
		int num = 0;
		foreach (BaseModPackage package in ((BaseModManager)this).packages)
		{
			num++;
			try
			{
				if (!package.Init())
				{
					hashSet.Add(package);
					Debug.LogWarning((object)("Not a package: " + package.dirInfo.FullName));
					continue;
				}
				if (package.parseError.IsEmpty() && package.id.IsEmpty())
				{
					hashSet.Add(package);
					Debug.LogWarning((object)("No <id> in package.xml, skipped: " + package.dirInfo.FullName));
					continue;
				}
				if (!package.id.IsEmpty())
				{
					base.mappedPackages[package.id] = (EMod)(object)(package as ModPackage);
				}
				Debug.Log((object)package.ToString());
				SetStatus(status, $"Initializing mods {num}/{((BaseModManager)this).packages.Count}: {package.title}");
			}
			catch (Exception ex)
			{
				_loading.Log("Mod " + package.title + "/" + package.id + " has failed to initialize, " + ex.Message);
				Debug.LogError((object)ex);
			}
		}
		if (hashSet.Count > 0)
		{
			((BaseModManager)this).packages.RemoveAll(hashSet.Contains);
			_loading.Log($"Ignored {hashSet.Count} folder(s) without a usable package.xml");
		}
		SetStatus(status, $"Initialized {((BaseModManager)this).packages.Count} mods");
	}

	public void ActivatePackages()
	{
		BaseModManager.listChainLoad.Clear();
		ListPluginObject.Clear();
		ActivatePackageList();
		ModUtil.OnModsActivated();
		ModUtil.LoadTypeFallback();
	}

	public void ActivatePackageList()
	{
		Dictionary<string, BaseModPackage> loaded = new Dictionary<string, BaseModPackage>();
		Dictionary<string, BaseModPackage> claimed = new Dictionary<string, BaseModPackage>();
		int num = 0;
		foreach (BaseModPackage package in ((BaseModManager)this).packages)
		{
			package.blockedBy = null;
			package.langDepError = null;
		}
		Dictionary<string, BaseModPackage> dictionary = new Dictionary<string, BaseModPackage>();
		foreach (BaseModPackage package2 in ((BaseModManager)this).packages)
		{
			string text = BaseModPackage.NormalizeId(package2.id);
			if (text != null && !package2.hasPublishedPackage)
			{
				dictionary.TryAdd(text, package2);
			}
		}
		foreach (ModPackage item in from p in ((BaseModManager)this).packages.OfType<ModPackage>()
			where !disableMod || ((BaseModPackage)(object)p).builtin
			select p)
		{
			if (!((BaseModPackage)(object)item).IsValidVersion())
			{
				_loading?.Log("Skipped (made for game " + ((BaseModPackage)(object)item).version + "): " + ((BaseModPackage)(object)item).title + "/" + ((BaseModPackage)(object)item).id);
			}
			else
			{
				if (((BaseModPackage)(object)item).banned)
				{
					continue;
				}
				if (((BaseModPackage)(object)item).CanActivate)
				{
					BaseModPackage baseModPackage = FindIncompatible((BaseModPackage)(object)item, loaded, claimed);
					if (baseModPackage != null)
					{
						((BaseModPackage)(object)item).blockedBy = baseModPackage;
						num++;
						_loading?.Log("Blocked: " + ((BaseModPackage)(object)item).title + "/" + ((BaseModPackage)(object)item).id + " <-> " + baseModPackage.title + "/" + baseModPackage.id);
						continue;
					}
					string text2 = UnmetDependency((BaseModPackage)(object)item, loaded, dictionary);
					if (text2 != null)
					{
						((BaseModPackage)(object)item).langDepError = text2;
						_loading?.Log("Skipped (" + text2 + "): " + ((BaseModPackage)(object)item).title + "/" + ((BaseModPackage)(object)item).id);
						continue;
					}
				}
				try
				{
					((BaseModPackage)(object)item).Activate();
				}
				catch (Exception ex)
				{
					_loading?.Log("Failed to activate mod " + ((BaseModPackage)(object)item).title + ": " + ex.Message);
				}
				finally
				{
					if (((BaseModPackage)(object)item).activated)
					{
						BaseModManager.listChainLoad.Add(((BaseModPackage)(object)item).dirInfo.FullName);
						RegisterLoaded((BaseModPackage)(object)item, loaded, claimed);
					}
				}
			}
		}
		if (num > 0)
		{
			Debug.LogWarning((object)$"#mod {num} package(s) skipped due to incompatibility");
		}
	}

	private string UnmetDependency(BaseModPackage p, Dictionary<string, BaseModPackage> loaded, Dictionary<string, BaseModPackage> installed)
	{
		if (p.dependency == null)
		{
			return null;
		}
		string[][] dependency = p.dependency;
		foreach (string[] array in dependency)
		{
			if (array == null || array.Length == 0)
			{
				continue;
			}
			BaseModPackage baseModPackage = null;
			BaseModPackage baseModPackage2 = null;
			bool flag = false;
			string[] array2 = array;
			for (int j = 0; j < array2.Length; j++)
			{
				string text = BaseModPackage.NormalizeId(array2[j]);
				if (text == null)
				{
					continue;
				}
				if (loaded.ContainsKey(text))
				{
					flag = true;
					break;
				}
				if (!installed.TryGetValue(text, out var value) || value == p)
				{
					continue;
				}
				if (((BaseModManager)this).packages.IndexOf(value) > ((BaseModManager)this).packages.IndexOf(p))
				{
					if (baseModPackage == null)
					{
						baseModPackage = value;
					}
				}
				else if (baseModPackage2 == null)
				{
					baseModPackage2 = value;
				}
			}
			if (!flag)
			{
				if (baseModPackage != null)
				{
					return "mod_info_dep_order\t" + baseModPackage.title.IsEmpty(baseModPackage.dirInfo?.Name);
				}
				if (baseModPackage2 != null)
				{
					return "mod_info_dep_failed\t" + baseModPackage2.title.IsEmpty(baseModPackage2.dirInfo?.Name);
				}
				return "mod_info_dep_missing\t" + string.Join('\t', array);
			}
		}
		return null;
	}

	private static BaseModPackage FindIncompatible(BaseModPackage p, Dictionary<string, BaseModPackage> loaded, Dictionary<string, BaseModPackage> claimed)
	{
		if (p.builtin)
		{
			return null;
		}
		string text = BaseModPackage.NormalizeId(p.id);
		if (text == null)
		{
			return null;
		}
		string[][] incompatible = p.incompatible;
		if (incompatible != null)
		{
			string[][] array = incompatible;
			foreach (string[] array2 in array)
			{
				if (array2 == null)
				{
					continue;
				}
				string[] array3 = array2;
				for (int j = 0; j < array3.Length; j++)
				{
					string text2 = BaseModPackage.NormalizeId(array3[j]);
					if (text2 == null)
					{
						continue;
					}
					BaseModPackage value;
					if (text2 == text)
					{
						Debug.Log((object)("#mod incompatible: '" + p.id + "' self decl, ignored"));
					}
					else if (loaded.TryGetValue(text2, out value) && value != null)
					{
						if (!value.builtin)
						{
							return value;
						}
						Debug.Log((object)("#mod incompatible: '" + p.id + "' targets builtin '" + value.id + "', ignored"));
					}
				}
			}
		}
		if (claimed.TryGetValue(text, out var value2) && value2 != null && !value2.builtin)
		{
			return value2;
		}
		return null;
	}

	private static void RegisterLoaded(BaseModPackage p, Dictionary<string, BaseModPackage> loaded, Dictionary<string, BaseModPackage> claimed)
	{
		if (p.builtin)
		{
			return;
		}
		string text = BaseModPackage.NormalizeId(p.id);
		if (text == null)
		{
			return;
		}
		loaded[text] = p;
		string[][] incompatible = p.incompatible;
		if (incompatible == null)
		{
			return;
		}
		string[][] array = incompatible;
		foreach (string[] array2 in array)
		{
			if (array2 == null)
			{
				continue;
			}
			string[] array3 = array2;
			for (int j = 0; j < array3.Length; j++)
			{
				string text2 = BaseModPackage.NormalizeId(array3[j]);
				if (text2 != null && !(text2 == text))
				{
					claimed.TryAdd(text2, p);
				}
			}
		}
	}

	public IEnumerator LoadWorkshopPackages()
	{
		PublishedFileId_t[] subscribedItems = Client.GetSubscribedItems();
		if (!subscribedItems.IsEmpty())
		{
			_subscribedItems = subscribedItems.Select((PublishedFileId_t id) =>
			{
				//IL_0000: Unknown result type (might be due to invalid IL or missing references)
				return id.m_PublishedFileId;
			}).ToHashSet();
			yield return QuerySubscriptions(subscribedItems);
			yield return DownloadSubscriptions();
			if (_missingContent > 0)
			{
				yield return (object)new WaitForSecondsRealtime(3f);
			}
		}
	}

	private IEnumerator QuerySubscriptions(PublishedFileId_t[] subscribed)
	{
		WaitForEndOfFrame awaiter = new WaitForEndOfFrame();
		Text status = _loading.Log("Fetching subscriptions...");
		Dictionary<ulong, WorkshopItem> fetched = new Dictionary<ulong, WorkshopItem>();
		bool aborted = false;
		for (int i = 0; i < subscribed.Length; i += 50)
		{
			PublishedFileId_t[] array = subscribed.Skip(i).Take(50).ToArray();
			UgcQuery query = UgcQuery.Get(array);
			bool completed = false;
			bool discard = false;
			SetStatus(status, $"Fetching subscriptions {i + array.Length}/{subscribed.Length}...(Hit ESC to cancel)");
			if (query == null || !query.Execute((UnityAction<UgcQuery>)OnQueryCompleted))
			{
				Debug.LogWarning((object)"Workshop: steam rejected the subscription query");
				if (query != null)
				{
					query.Dispose();
				}
				aborted = true;
				break;
			}
			float deadline = Time.realtimeSinceStartup + 30f;
			while (!completed)
			{
				if (IsCancelRequested() || Time.realtimeSinceStartup > deadline)
				{
					discard = true;
					aborted = true;
					query.Dispose();
					break;
				}
				yield return awaiter;
			}
			if (aborted)
			{
				Debug.LogWarning((object)"Workshop: subscription query cancelled or timed out");
				break;
			}
			void OnQueryCompleted(UgcQuery result)
			{
				//IL_0027: Unknown result type (might be due to invalid IL or missing references)
				//IL_002c: Unknown result type (might be due to invalid IL or missing references)
				//IL_002d: Unknown result type (might be due to invalid IL or missing references)
				//IL_002e: Unknown result type (might be due to invalid IL or missing references)
				//IL_0034: Invalid comparison between Unknown and I4
				//IL_0036: Unknown result type (might be due to invalid IL or missing references)
				//IL_0037: Unknown result type (might be due to invalid IL or missing references)
				//IL_004e: Unknown result type (might be due to invalid IL or missing references)
				//IL_004f: Unknown result type (might be due to invalid IL or missing references)
				completed = true;
				if (discard)
				{
					return;
				}
				foreach (WorkshopItem results in result.ResultsList)
				{
					SteamUGCDetails_t sourceItemDetails = results.SourceItemDetails;
					if ((int)sourceItemDetails.m_eResult == 1 && sourceItemDetails.m_nPublishedFileId.m_PublishedFileId != 0L)
					{
						fetched[sourceItemDetails.m_nPublishedFileId.m_PublishedFileId] = results;
					}
				}
			}
		}
		foreach (WorkshopItem value in fetched.Values)
		{
			if (value.IsBanned)
			{
				_blockedItems.Add(value.FileId.m_PublishedFileId);
				_missingContent++;
			}
			else
			{
				AddWorkshopPackage(value);
			}
		}
		SetStatus(status, $"Fetched {fetched.Count}/{subscribed.Length} subscriptions");
		if (aborted)
		{
			yield break;
		}
		for (int j = 0; j < subscribed.Length; j++)
		{
			PublishedFileId_t val = subscribed[j];
			if (!fetched.ContainsKey(val.m_PublishedFileId) && !Directory.Exists(Path.Combine(((BaseModManager)this).dirWorkshop.FullName, ((object)val/*cast due to constrained. prefix*/).ToString())))
			{
				_missingContent++;
			}
		}
	}

	private IEnumerator DownloadSubscriptions()
	{
		float now = Time.realtimeSinceStartup;
		List<WorkshopDownload> queue = (from p in ((BaseModManager)this).packages.Where((BaseModPackage p) =>
			{
				object item2 = p.item;
				WorkshopItem val = (WorkshopItem)((item2 is WorkshopItem) ? item2 : null);
				return val != null && (!p.installed || val.IsNeedsUpdate);
			})
			select new WorkshopDownload(p, now)).ToList();
		if (queue.Count == 0)
		{
			yield break;
		}
		WaitForEndOfFrame awaiter = new WaitForEndOfFrame();
		Text status = _loading.Log($"Downloading {queue.Count} mods...");
		Dictionary<ulong, EResult> results = new Dictionary<ulong, EResult>();
		int total = queue.Count;
		int completed = 0;
		float lastActivity = now;
		float nextStatus = 0f;
		((UnityEvent<DownloadItemResult_t>)(object)Client.EventItemDownloaded).AddListener((UnityAction<DownloadItemResult_t>)OnItemDownloaded);
		try
		{
			while (queue.Count > 0)
			{
				now = Time.realtimeSinceStartup;
				for (int num = queue.Count - 1; num >= 0; num--)
				{
					WorkshopDownload workshopDownload = queue[num];
					WorkshopItem item = workshopDownload.item;
					ulong publishedFileId = item.FileId.m_PublishedFileId;
					string path = null;
					string reason = null;
					bool flag = false;
					EResult value;
					if (!workshopDownload.package.downloadStarted)
					{
						workshopDownload.package.downloadStarted = true;
						workshopDownload.lastChange = now;
						if (item.DownloadItem(true))
						{
							Debug.Log((object)("Start downloading: " + workshopDownload.Title + " | " + $"Installed={item.IsInstalled}, " + $"Update={item.IsNeedsUpdate}, " + $"Downloading={item.IsDownloading}, " + $"Pending={item.IsDownloadPending}"));
							continue;
						}
						reason = "cannot start the download";
					}
					else if (results.TryGetValue(publishedFileId, out value) && (int)value != 1)
					{
						reason = $"download failed ({value})";
					}
					else if (IsItemReady(item, out path))
					{
						flag = true;
					}
					else
					{
						if (item.IsDownloadPending)
						{
							workshopDownload.lastChange = now;
							continue;
						}
						if (item.IsDownloading)
						{
							float downloadCompletion = item.DownloadCompletion;
							if (downloadCompletion > workshopDownload.progress)
							{
								workshopDownload.progress = downloadCompletion;
								float lastChange;
								lastActivity = (lastChange = now);
								workshopDownload.lastChange = lastChange;
							}
							continue;
						}
						if (!(now - workshopDownload.lastChange > 20f))
						{
							continue;
						}
						reason = "cannot start the download";
					}
					queue.RemoveAt(num);
					lastActivity = now;
					if (flag)
					{
						completed++;
						InstallWorkshopPackage(workshopDownload, path);
					}
					else
					{
						FailWorkshopPackage(workshopDownload, reason);
					}
				}
				if (queue.Count == 0)
				{
					break;
				}
				if (IsCancelRequested())
				{
					AbortDownloads(queue, "cancelled");
					break;
				}
				if (now - lastActivity > 90f)
				{
					AbortDownloads(queue, "not responding");
					break;
				}
				if (now >= nextStatus)
				{
					nextStatus = now + 0.5f;
					WorkshopDownload workshopDownload2 = queue.Find((WorkshopDownload d) => d.item.IsDownloading) ?? queue[0];
					SetStatus(status, $"Downloading mods {completed}/{total}: " + $"{workshopDownload2.Title} {Mathf.FloorToInt(workshopDownload2.progress * 100f)}%...(Hit ESC to cancel)");
				}
				yield return awaiter;
			}
		}
		finally
		{
			((UnityEvent<DownloadItemResult_t>)(object)Client.EventItemDownloaded).RemoveListener((UnityAction<DownloadItemResult_t>)OnItemDownloaded);
		}
		SetStatus(status, $"Downloaded {completed}/{total} mods");
		((BaseModManager)this).packages.RemoveAll((BaseModPackage p) => p.item is WorkshopItem && !p.installed);
		void OnItemDownloaded(DownloadItemResult_t result)
		{
			//IL_0006: Unknown result type (might be due to invalid IL or missing references)
			//IL_0007: Unknown result type (might be due to invalid IL or missing references)
			//IL_0011: Unknown result type (might be due to invalid IL or missing references)
			//IL_0012: Unknown result type (might be due to invalid IL or missing references)
			results[result.m_nPublishedFileId.m_PublishedFileId] = result.m_eResult;
		}
	}

	public void LoadCachedWorkshopPackages()
	{
		HashSet<string> hashSet = ((BaseModManager)this).packages.Select((BaseModPackage p) => p.dirInfo.FullName).ToHashSet(StringComparer.OrdinalIgnoreCase);
		DirectoryInfo[] directories = ((BaseModManager)this).dirWorkshop.GetDirectories();
		foreach (DirectoryInfo directoryInfo in directories)
		{
			bool flag = ulong.TryParse(directoryInfo.Name, out var result);
			if ((!flag || !_blockedItems.Contains(result)) && (_subscribedItems == null || (flag && _subscribedItems.Contains(result))) && !hashSet.Contains(new DirectoryInfo(PathStringExtension.NormalizePath(directoryInfo.FullName)).FullName))
			{
				ModPackage modPackage = AddPackage(directoryInfo);
				if (flag)
				{
					((EMod)modPackage).workshopId = directoryInfo.Name;
				}
			}
		}
	}

	private void InstallWorkshopPackage(WorkshopDownload download, string path)
	{
		//IL_0030: Unknown result type (might be due to invalid IL or missing references)
		//IL_003a: Expected Obj, but got Unknown
		BaseModPackage package = download.package;
		package.installed = true;
		package.dirInfo = new DirectoryInfo(PathStringExtension.NormalizePath(path));
		if (package is ModPackage modPackage)
		{
			((EMod)modPackage).Mapping = new FileMapping(package.dirInfo);
		}
		Debug.Log((object)("Downloaded: " + download.Title + " -> " + package.dirInfo.FullName));
	}

	private void FailWorkshopPackage(WorkshopDownload download, string reason)
	{
		if (download.isUpdate)
		{
			Debug.LogWarning((object)("Workshop update failed: " + download.Title + ", " + reason));
			return;
		}
		_missingContent++;
		Debug.LogWarning((object)("Workshop download failed: " + download.Title + ", " + reason));
	}

	private void AbortDownloads(List<WorkshopDownload> queue, string reason)
	{
		foreach (WorkshopDownload item in queue)
		{
			FailWorkshopPackage(item, reason);
		}
		queue.Clear();
	}

	private static bool IsItemReady(WorkshopItem item, out string path)
	{
		//IL_0026: Unknown result type (might be due to invalid IL or missing references)
		path = null;
		if (!item.IsInstalled || item.IsNeedsUpdate || item.IsDownloading || item.IsDownloadPending)
		{
			return false;
		}
		ulong num = default;
		DateTime dateTime = default;
		if (Client.GetItemInstallInfo(item.FileId, ref num, ref path, ref dateTime) && !path.IsEmpty())
		{
			return Directory.Exists(path);
		}
		return false;
	}

	private static bool IsCancelRequested()
	{
		return Input.GetKey((KeyCode)27);
	}

	private static void SetStatus(Text status, string message)
	{
		if (Object.op_Implicit((Object)(object)status))
		{
			status.text = message;
		}
	}

	public override void ParseExtra(DirectoryInfo dir, BaseModPackage package)
	{
		ModPackage modPackage = (ModPackage)(object)package;
		switch (dir.Name.ToLower())
		{
		case "talktext":
			modPackage.ParseTalkText(dir);
			break;
		case "map":
			if (!package.builtin)
			{
				modPackage.ParseMap(dir);
			}
			break;
		case "map piece":
			if (!package.builtin)
			{
				modPackage.ParseMapPiece(dir);
			}
			break;
		case "texture replace":
			replaceFiles.AddRange(modPackage.ParseTextureReplace(dir));
			break;
		case "texture":
			modPackage.ParseTexture(dir);
			break;
		case "portrait":
			modPackage.ParsePortrait(dir);
			break;
		case "langmod":
			modPackage.ParseLangMod(dir);
			break;
		case "sound":
			modPackage.ParseSound(dir);
			break;
		case "lang":
			modPackage.AddOrUpdateLang(dir);
			break;
		}
	}
}
