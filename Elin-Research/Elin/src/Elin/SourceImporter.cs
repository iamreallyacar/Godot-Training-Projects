using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using NPOI.SS.UserModel;
using NPOI.XSSF.UserModel;
using UnityEngine;

public class SourceImporter : EClass
{
	private readonly IReadOnlyDictionary<string, SourceData> _sourceMapping;

	public Dictionary<string, EMod> fileProviders = new Dictionary<string, EMod>((IEqualityComparer<string>?)PathComparer.Default);

	public SourceImporter(IReadOnlyDictionary<string, SourceData> sourceMapping)
	{
		_sourceMapping = sourceMapping;
	}

	public SourceData FindSourceByName(string name)
	{
		string[] array = new string[3]
		{
			"Source" + name,
			"Lang" + name,
			name
		};
		foreach (string key in array)
		{
			if (_sourceMapping.TryGetValue(key, out var value))
			{
				return value;
			}
		}
		return null;
	}

	private (SourceData, SourceData.BaseRow[]) LoadBySheetName(ISheet sheet, string file)
	{
		//IL_00db: Unknown result type (might be due to invalid IL or missing references)
		string sheetName = sheet.SheetName;
		try
		{
			SourceData sourceData = FindSourceByName(sheetName);
			if (sourceData == null)
			{
				Debug.Log((object)("#source skipping sheet " + sheetName));
				return (null, null);
			}
			IList list;
			if (!(sourceData is SourceThingV))
			{
				list = sourceData.GetField<IList>("rows");
			}
			else
			{
				IList rows = EClass.sources.things.rows;
				list = rows;
			}
			IList source = list;
			HashSet<SourceData.BaseRow> existing = new HashSet<SourceData.BaseRow>(source.OfType<SourceData.BaseRow>());
			Debug.Log((object)("#source loading sheet " + sheetName));
			ExcelParser.path = file;
			ERROR.lastImported = 0;
			string fileNameWithoutExtension = Path.GetFileNameWithoutExtension(file);
			if (!sourceData.ImportData(sheet, fileNameWithoutExtension, overwrite: true))
			{
				throw new SourceParseException("#source failed to import data " + ((object)sourceData).GetType().Name + ":" + fileNameWithoutExtension + "/" + sheetName, (Exception)null);
			}
			if (ERROR.lastImported > 0)
			{
				SourceData.BaseRow[] item = (from r in source.OfType<SourceData.BaseRow>()
					where !existing.Contains(r)
					select r).Take(ERROR.lastImported).ToArray();
				return (sourceData, item);
			}
		}
		catch (Exception arg)
		{
			Debug.LogError((object)$"#source failed to load sheet {sheetName}\n{arg}");
		}
		return (null, Array.Empty<SourceData.BaseRow>());
	}

	public IEnumerable<SourceData> ImportFilesCached(IEnumerable<string> imports, bool resetData = true)
	{
		string[] prefetchSheetNames = new string[2] { "Element", "Material" };
		SourceCache[] array = imports.Select((Func<string, SourceCache>)SourceCache.GetOrCreate).Distinct().ToArray();
		Dictionary<SourceCache, (string, ISheet[], ISheet[])> dictionary = (from c in array
			where c.IsDirtyOrEmpty
			select PrefetchWorkbook(c.SheetFile.FullName, prefetchSheetNames)).ToArray().ToDictionary(((string file, ISheet[] sheets, ISheet[] fetched) p) => SourceCache.GetOrCreate(p.file));
		SourceElement elements = EClass.sources.elements;
		HashSet<SourceData> hashSet = new HashSet<SourceData> { elements };
		SourceCache[] array2 = array;
		SourceData.BaseRow[] array4 = default;
		foreach (SourceCache val in array2)
		{
			string arg = PathStringExtension.ShortPath(val.SheetFile);
			if (fileProviders.TryGetValue(val.SheetFile.FullName, out var value))
			{
				val.SetMod(value);
			}
			if (val.IsDirtyOrEmpty)
			{
				if (!dictionary.TryGetValue(val, out var value2) || value2.Item3.Length == 0)
				{
					continue;
				}
				ISheet[] item = value2.Item3;
				foreach (ISheet val2 in item)
				{
					ExcelParser.allowTrimming = true;
					try
					{
						SourceData.BaseRow[] item2 = LoadBySheetName(val2, value2.Item1).Item2;
						if (!item2.IsEmpty())
						{
							val.EmplaceCache(val2.SheetName, item2);
							value?.sourceRows.UnionWith(item2);
							Debug.Log((object)$"#source workbook {arg}:{val2.SheetName}:{item2.Length}");
						}
					}
					finally
					{
						ExcelParser.allowTrimming = false;
					}
				}
				continue;
			}
			string[] array3 = prefetchSheetNames;
			foreach (string text in array3)
			{
				if (val.TryGetCache(text, ref array4))
				{
					int num3 = elements.ImportRows(array4);
					value?.sourceRows.UnionWith(array4);
					Debug.Log((object)$"#source workbook-cache {arg}:{text}:{num3}");
				}
			}
		}
		array2 = array;
		foreach (SourceCache val3 in array2)
		{
			string text2 = PathStringExtension.ShortPath(val3.SheetFile);
			string key;
			if (val3.IsDirtyOrEmpty)
			{
				if (!dictionary.TryGetValue(val3, out var value3) || value3.Item2.Length == 0)
				{
					continue;
				}
				Debug.Log((object)("#source workbook " + text2));
				ISheet[] item = value3.Item2;
				foreach (ISheet val4 in item)
				{
					if (prefetchSheetNames.Contains(val4.SheetName))
					{
						continue;
					}
					key = val4.SheetName;
					int allowTrimming;
					switch (key)
					{
					default:
						allowTrimming = ((!(key == "Word")) ? 1 : 0);
						break;
					case "General":
					case "Game":
					case "Note":
					case "List":
						allowTrimming = 0;
						break;
					}
					ExcelParser.allowTrimming = (byte)allowTrimming != 0;
					try
					{
						var (sourceData, array5) = LoadBySheetName(val4, value3.Item1);
						if (sourceData != null)
						{
							int? num4 = array5?.Length;
							if (num4.HasValue && num4.GetValueOrDefault() > 0)
							{
								val3.EmplaceCache(val4.SheetName, array5);
								val3.Mod?.sourceRows.UnionWith(array5);
								hashSet.Add(sourceData);
							}
						}
					}
					finally
					{
						ExcelParser.allowTrimming = false;
					}
				}
				continue;
			}
			foreach (KeyValuePair<string, SourceData.BaseRow[]> item3 in val3.Source)
			{
				item3.Deconstruct(out key, out var value4);
				string text3 = key;
				SourceData.BaseRow[] array6 = value4;
				SourceData sourceData2 = FindSourceByName(text3);
				if (!(sourceData2 is SourceThingV))
				{
					if (sourceData2 is SourceElement || sourceData2 == null)
					{
						continue;
					}
				}
				else
				{
					sourceData2 = EClass.sources.things;
				}
				if (array6 == null)
				{
					Debug.Log((object)("#source cached rows are empty " + text2 + ":" + text3));
					continue;
				}
				int num5 = sourceData2.ImportRows(array6);
				val3.Mod?.sourceRows.UnionWith(array6);
				Debug.Log((object)$"#source workbook-cache {text2}:{text3}:{num5}");
				hashSet.Add(sourceData2);
			}
		}
		if (resetData)
		{
			HotInit(hashSet);
		}
		return hashSet;
	}

	public static void HotInit(IEnumerable<SourceData> sourceData)
	{
		Debug.Log((object)"#source resetting data...");
		SourceData[] order = new SourceData[7]
		{
			EClass.sources.elements,
			EClass.sources.materials,
			EClass.sources.floors,
			EClass.sources.decos,
			EClass.sources.blocks,
			EClass.sources.cellEffects,
			EClass.sources.objs
		};
		List<SourceData> list = sourceData.Distinct().OrderBy((SourceData s) =>
		{
			int num = Array.IndexOf(order, s);
			return (num >= 0) ? num : order.Length;
		}).ToList();
		if (list.Any((SourceData s) => Array.IndexOf(order, s) > 0))
		{
			if (!list.Contains(EClass.sources.elements))
			{
				EClass.sources.elements.Init();
			}
			if (!list.Contains(EClass.sources.materials))
			{
				EClass.sources.materials.Init();
			}
		}
		if (list.Contains(EClass.sources.blocks) && !list.Contains(EClass.sources.floors))
		{
			EClass.sources.floors.Init();
		}
		foreach (SourceData item in list)
		{
			try
			{
				item.Reset();
				item.Init();
			}
			catch (Exception arg)
			{
				Debug.LogError((object)$"#source failed to reset dirty data {((object)item).GetType().Name}\n{arg}");
			}
		}
		if (EClass.sources.blocks.initialized && (list.Contains(EClass.sources.floors) || list.Contains(EClass.sources.blocks)))
		{
			EClass.sources.floors.OnAfterInit();
		}
		if (list.Any((SourceData s) => (Object)(object)s == (Object)(object)EClass.sources.things || (Object)(object)s == (Object)(object)EClass.sources.charas || s is SourceThingV))
		{
			EClass.sources.things.Init();
			EClass.sources.charas.Init();
			EClass.sources.cards.Init();
		}
		if (list.Any((SourceData s) => (Object)(object)s == (Object)(object)EClass.sources.blocks || (Object)(object)s == (Object)(object)EClass.sources.floors || (Object)(object)s == (Object)(object)EClass.sources.objs || (Object)(object)s == (Object)(object)EClass.sources.decos || (Object)(object)s == (Object)(object)EClass.sources.cellEffects))
		{
			TileManager.ReapplyRows();
		}
		RecipeManager.rebuild = true;
		Debug.Log((object)"#source initialized data");
	}

	private (string file, ISheet[] sheets, ISheet[] fetched) PrefetchWorkbook(string file, string[] prefetchNames)
	{
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0011: Expected Obj, but got Unknown
		using FileStream fileStream = File.Open(file, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
		XSSFWorkbook val = new XSSFWorkbook((Stream)fileStream);
		List<ISheet> list = new List<ISheet>();
		List<ISheet> list2 = new List<ISheet>();
		for (int i = 0; i < val.NumberOfSheets; i++)
		{
			ISheet sheetAt = val.GetSheetAt(i);
			if ((Object)(object)FindSourceByName(sheetAt.SheetName) != (Object)null && prefetchNames.Contains(sheetAt.SheetName))
			{
				list2.Add(sheetAt);
			}
			else
			{
				list.Add(sheetAt);
			}
		}
		Debug.Log((object)("#source workbook-prefetch " + PathStringExtension.ShortPath(file)));
		return (file: file, sheets: list.ToArray(), fetched: list2.ToArray());
	}
}
