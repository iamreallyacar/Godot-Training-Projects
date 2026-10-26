using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using NPOI;
using NPOI.SS.UserModel;
using NPOI.XSSF.UserModel;
using Newtonsoft.Json;
using UnityEngine;

public class ModPackage : EMod
{
	public struct SheetIndex
	{
		public int dest;

		public int old;
	}

	public Action<UINote> onBuildConfig;

	public Action onResetConfig;

	public string configPath;

	public void CopyContentTo(string dir)
	{
		IO.DeleteDirectory(dir);
		IO.CopyAll(((BaseModPackage)this).dirInfo.FullName, dir);
		EClass.ui.Say(dir);
	}

	public IReadOnlyList<FileInfo> ParseTalkText(DirectoryInfo dir)
	{
		List<FileInfo> list = new List<FileInfo>();
		FileInfo[] files = dir.GetFiles("*.xlsx", SearchOption.TopDirectoryOnly);
		foreach (FileInfo fileInfo in files)
		{
			ExcelData item = new ExcelData(fileInfo.FullName);
			TalkText.modList.Add(item);
			base.talkTexts.Add(item);
			list.Add(fileInfo);
		}
		if (list.Count > 0)
		{
			Debug.Log((object)$"TalkText: {base.talkTexts.Count}");
		}
		return list;
	}

	public IReadOnlyList<FileInfo> ParseMap(DirectoryInfo dir, bool addToList = true)
	{
		List<FileInfo> list = new List<FileInfo>();
		FileInfo[] files = dir.GetFiles("*.z", SearchOption.TopDirectoryOnly);
		foreach (FileInfo fileInfo in files)
		{
			string key = Path.ChangeExtension(fileInfo.Name, null);
			if (addToList)
			{
				MOD.listMaps.Add(fileInfo);
			}
			base.maps[key] = fileInfo;
			list.Add(fileInfo);
		}
		if (list.Count > 0)
		{
			Debug.Log((object)$"Map: {base.maps.Count}");
		}
		return list;
	}

	public IReadOnlyList<FileInfo> ParseMapPiece(DirectoryInfo dir, bool addToList = true)
	{
		List<FileInfo> list = new List<FileInfo>();
		FileInfo[] files = dir.GetFiles("*.mp", SearchOption.TopDirectoryOnly);
		foreach (FileInfo fileInfo in files)
		{
			string key = Path.ChangeExtension(fileInfo.Name, null);
			if (addToList)
			{
				MOD.listPartialMaps.Add(fileInfo);
			}
			base.partialMaps[key] = fileInfo;
			list.Add(fileInfo);
		}
		if (list.Count > 0)
		{
			Debug.Log((object)$"PartialMap: {base.partialMaps.Count}");
		}
		return list;
	}

	public IReadOnlyList<FileInfo> ParseTextureReplace(DirectoryInfo dir)
	{
		List<FileInfo> list = new List<FileInfo>();
		FileInfo[] files = dir.GetFiles("*.png", SearchOption.TopDirectoryOnly);
		foreach (FileInfo fileInfo in files)
		{
			string key = Path.ChangeExtension(fileInfo.Name, null);
			base.textureReplaces[key] = fileInfo;
			list.Add(fileInfo);
		}
		if (list.Count > 0)
		{
			Debug.Log((object)$"Texture Replace: {base.textureReplaces.Count}");
		}
		return list;
	}

	public IReadOnlyList<FileInfo> ParseTexture(DirectoryInfo dir)
	{
		List<FileInfo> list = new List<FileInfo>();
		FileInfo[] files = dir.GetFiles("*.png", SearchOption.AllDirectories);
		foreach (FileInfo fileInfo in files)
		{
			string key = Path.ChangeExtension(PathStringExtension.NormalizePath(Path.GetRelativePath(dir.FullName, fileInfo.FullName)), null);
			string text = Path.ChangeExtension(fileInfo.FullName, null);
			Dictionary<string, string> dictModItems = SpriteReplacer.dictModItems;
			string value = (base.textures[key] = text);
			dictModItems[key] = value;
			list.Add(fileInfo);
		}
		if (list.Count > 0)
		{
			Debug.Log((object)$"Texture: {base.textures.Count}");
		}
		return list;
	}

	public IReadOnlyList<FileInfo> ParsePortrait(DirectoryInfo dir)
	{
		List<FileInfo> list = new List<FileInfo>();
		FileInfo[] files = dir.GetFiles("*.png", SearchOption.TopDirectoryOnly);
		foreach (FileInfo fileInfo in files)
		{
			string name = fileInfo.Name;
			if (name.StartsWith("BG_", StringComparison.Ordinal))
			{
				Portrait.modPortraitBGs.Add(fileInfo);
			}
			else if (name.StartsWith("BGF_", StringComparison.Ordinal))
			{
				Portrait.modPortraitBGFs.Add(fileInfo);
			}
			else if (name.EndsWith("-full.png", StringComparison.Ordinal))
			{
				Portrait.modFull.Add(fileInfo);
			}
			else if (name.EndsWith("-overlay.png", StringComparison.Ordinal))
			{
				Portrait.modOverlays.Add(fileInfo);
			}
			else
			{
				Portrait.modPortraits.Add(fileInfo);
			}
			Portrait.allIds.Add(name);
			base.portraits[name] = fileInfo;
			list.Add(fileInfo);
		}
		if (list.Count > 0)
		{
			Debug.Log((object)$"Portrait: {base.portraits.Count}");
		}
		return list;
	}

	public void ParseLangMod(DirectoryInfo dir)
	{
		//IL_000f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0019: Expected Obj, but got Unknown
		if (base.Mapping == null)
		{
			base.Mapping = new FileMapping(dir.Parent);
		}
		base.Mapping.RebuildLangModMapping(EClass.core.config?.lang ?? EClass.core.debug.langCode.ToString());
		Lang.excelDialog = null;
		Debug.Log((object)("LangMod: " + string.Join(", ", base.Mapping.OrderedLangMods)));
		if (base.Mapping.SourceSheets.Count > 0)
		{
			Debug.Log((object)$"Source Sheets: {base.Mapping.SourceSheets.Count}, {base.Mapping.SourceLangMod}");
		}
	}

	public IReadOnlyList<FileInfo> ParseSound(DirectoryInfo dir)
	{
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		List<FileInfo> list = new List<FileInfo>();
		FileInfo[] files = dir.GetFiles("*.*", SearchOption.AllDirectories);
		foreach (FileInfo fileInfo in files)
		{
			if ((int)ModUtil.GetAudioType(fileInfo.Extension) != 0)
			{
				string key = Path.ChangeExtension(PathStringExtension.NormalizePath(Path.GetRelativePath(dir.FullName, fileInfo.FullName)), null);
				Dictionary<string, FileInfo> sounds = MOD.sounds;
				FileInfo value = (base.sounds[key] = fileInfo);
				sounds[key] = value;
				list.Add(fileInfo);
			}
		}
		if (list.Count > 0)
		{
			Debug.Log((object)$"Sound: {base.sounds.Count}");
		}
		int num = base.sounds.Keys.Count((string k) => k.StartsWith("BGM/"));
		if (num > 0)
		{
			Debug.Log((object)$"BGM: {num}");
		}
		return list;
	}

	public override void GenerateCustomContentProfiles()
	{
		base.customContent.Clear();
		foreach (SourceData.BaseRow sourceRow in base.sourceRows)
		{
			if (!(sourceRow is SourceChara.Row r))
			{
				if (!(sourceRow is SourceReligion.Row row))
				{
					if (!(sourceRow is SourceZone.Row r2))
					{
						if (!(sourceRow is SourceElement.Row r3))
						{
							if (!(sourceRow is SourceMaterial.Row r4))
							{
								if (!(sourceRow is SourceStat.Row r5))
								{
									if (!(sourceRow is SourceThing.Row r6))
									{
										if (!(sourceRow is SourceBlock.Row r7))
										{
											if (!(sourceRow is SourceFloor.Row r8))
											{
												if (!(sourceRow is SourceObj.Row r9))
												{
													if (!(sourceRow is SourceDeco.Row r10))
													{
														if (!(sourceRow is SourceCellEffect.Row r11))
														{
															if (!(sourceRow is SourceFaction.Row) && sourceRow is SourceQuest.Row)
															{
															}
														}
														else
														{
															base.customContent.Add((ICustomContent)(object)CustomCellEffectContent.CreateFromRow(r11, this));
														}
													}
													else
													{
														base.customContent.Add((ICustomContent)(object)CustomDecoContent.CreateFromRow(r10, this));
													}
												}
												else
												{
													base.customContent.Add((ICustomContent)(object)CustomObjContent.CreateFromRow(r9, this));
												}
											}
											else
											{
												base.customContent.Add((ICustomContent)(object)CustomFloorContent.CreateFromRow(r8, this));
											}
										}
										else
										{
											base.customContent.Add((ICustomContent)(object)CustomBlockContent.CreateFromRow(r7, this));
										}
									}
									else
									{
										ModUtil.FixDefaultThingRowPref(r6);
										base.customContent.Add((ICustomContent)(object)CustomThingContent.CreateFromRow(r6, this));
									}
								}
								else
								{
									base.customContent.Add((ICustomContent)(object)CustomStatContent.CreateFromRow(r5, this));
								}
							}
							else
							{
								base.customContent.Add((ICustomContent)(object)CustomMaterialContent.CreateFromRow(r4, this));
							}
						}
						else
						{
							base.customContent.Add((ICustomContent)(object)CustomElementContent.CreateFromRow(r3, this));
						}
					}
					else
					{
						base.customContent.Add((ICustomContent)(object)CustomZoneContent.CreateFromRow(r2, this));
					}
				}
				else if (row.id.StartsWith("cwl") || row.id.StartsWith("custom"))
				{
					base.customContent.Add((ICustomContent)(object)CustomReligionContent.CreateFromRow(row, this));
				}
			}
			else
			{
				ModUtil.FixDefaultCharaRowPref(r);
				base.customContent.Add((ICustomContent)(object)CustomCharaContent.CreateFromRow(r, this));
			}
		}
		base.customContent.RemoveAll((ICustomContent p) => p == null);
	}

	public override SortedDictionary<string, string> ExportSourceLocalizations()
	{
		SortedDictionary<string, string> sortedDictionary = new SortedDictionary<string, string>();
		try
		{
			foreach (SourceData.BaseRow sourceRow in base.sourceRows)
			{
				foreach (var (key, value) in sourceRow.ExportTexts(sourceRow.UseAlias ? "alias" : "id"))
				{
					sortedDictionary[key] = value;
				}
			}
		}
		catch (Exception arg)
		{
			Debug.LogError((object)$"#source failed to export localization for {((BaseModPackage)this).title}/{((BaseModPackage)this).id}\n{arg}");
		}
		return sortedDictionary;
	}

	public override void ImportSourceLocalizations(IReadOnlyDictionary<string, string> texts)
	{
		foreach (SourceData.BaseRow sourceRow in base.sourceRows)
		{
			sourceRow.ImportTexts(texts, sourceRow.UseAlias ? "alias" : "id");
		}
	}

	public override void ClearSourceLocalizations(string lang)
	{
		base.Mapping.RebuildLangModMapping(lang);
		for (FileInfo fileInfo = base.Mapping.RelocateFile("SourceLocalization.json"); fileInfo != null; fileInfo = base.Mapping.RelocateFile("SourceLocalization.json"))
		{
			fileInfo.Delete();
			Debug.Log((object)("#source-localization deleted " + PathStringExtension.ShortPath(fileInfo)));
		}
		base.Mapping.RebuildLangModMapping(Lang.langCode);
	}

	public override string UpdateSourceLocalizationFile(string lang, bool force = false)
	{
		//IL_00d0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00dc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e5: Expected Obj, but got Unknown
		if (!((EMod)this).IsSourceLocalizable)
		{
			return null;
		}
		IReadOnlyDictionary<string, string> modEntries = SourceLocalization.GetModEntries(((BaseModPackage)this).id, lang);
		SortedDictionary<string, string> sortedDictionary = ((EMod)this).ExportSourceLocalizations();
		SortedDictionary<string, string> final = new SortedDictionary<string, string>();
		foreach (var (key, defaultValue) in sortedDictionary)
		{
			final[key] = modEntries.GetValueOrDefault(key, defaultValue);
		}
		string text3 = Path.Combine(((BaseModPackage)this).dirInfo.FullName, "LangMod/" + lang + "/SourceLocalization.json");
		if (force || modEntries.Count != final.Count || modEntries.Any((KeyValuePair<string, string> kv) => !final.ContainsKey(kv.Key)))
		{
			JsonSerializerSettings setting = new JsonSerializerSettings
			{
				PreserveReferencesHandling = (PreserveReferencesHandling)0,
				NullValueHandling = (NullValueHandling)1
			};
			IO.SaveFile(text3, final, compress: false, setting);
			SourceLocalization.UpdateModEntries(((BaseModPackage)this).id, lang, final);
		}
		return text3;
	}

	public void AddOrUpdateLang(DirectoryInfo dir)
	{
		Core core = EClass.core;
		SourceManager sources = core.sources;
		DirectoryInfo[] directories = dir.GetDirectories();
		foreach (DirectoryInfo directoryInfo in directories)
		{
			if (!directoryInfo.Name.StartsWith("_") && !TryAddLang(directoryInfo, isNew: false))
			{
				Debug.Log((object)("Generating Language Mod Contents:" + directoryInfo.FullName));
				IO.CopyDir(CorePath.packageCore + "Lang/EN", directoryInfo.FullName);
				Directory.CreateDirectory(directoryInfo.FullName + "/Dialog");
				IO.CopyDir(CorePath.packageCore + "Lang/_Dialog", directoryInfo.FullName + "/Dialog");
				sources.ExportSourceTexts(directoryInfo.FullName + "/Game");
				IO.Copy(CorePath.packageCore + "Lang/lang.ini", directoryInfo.FullName + "/");
				TryAddLang(directoryInfo, isNew: true);
			}
		}
		bool TryAddLang(DirectoryInfo dirLang, bool isNew)
		{
			string name = dirLang.Name;
			FileInfo[] files = dirLang.GetFiles();
			foreach (FileInfo fileInfo in files)
			{
				if (fileInfo.Name == "lang.ini")
				{
					LangSetting langSetting = new LangSetting(fileInfo.FullName)
					{
						id = name,
						dir = dirLang.FullName + "/"
					};
					if (isNew)
					{
						langSetting.SetVersion();
					}
					else if ((Application.isEditor || Lang.runUpdate) && !Lang.IsBuiltin(dirLang.Name) && langSetting.GetVersion() < core.version.GetInt())
					{
						sources.Init();
						Log.system = "Updated Language Files:" + Environment.NewLine + Environment.NewLine;
						Debug.Log((object)("Updating Language:" + langSetting.name + "/" + langSetting.GetVersion() + "/" + core.version.GetInt()));
						string text = dirLang.FullName + "/Game";
						Directory.Move(text, text + "_temp");
						sources.ExportSourceTexts(text);
						sources.UpdateSourceTexts(text);
						IO.DeleteDirectory(text + "_temp");
						text = dirLang.FullName + "/Dialog";
						Directory.Move(text, text + "_temp");
						IO.CopyDir(CorePath.packageCore + "Lang/_Dialog", text);
						UpdateDialogs(new DirectoryInfo(text), text + "_temp");
						IO.DeleteDirectory(text + "_temp");
						text = dirLang.FullName + "/Data";
						IO.CopyDir(text, text + "_temp");
						IO.Copy(CorePath.packageCore + "Lang/EN/Data/god_talk.xlsx", text);
						IO.Copy(CorePath.packageCore + "Lang/EN/Data/chara_talk.xlsx", text);
						UpdateTalks(new DirectoryInfo(text), text + "_temp");
						IO.DeleteDirectory(text + "_temp");
						langSetting.SetVersion();
						IO.SaveText(dirLang.FullName + "/update.txt", Log.system);
					}
					MOD.langs[name] = langSetting;
					return true;
				}
			}
			return false;
		}
	}

	public void UpdateDialogs(DirectoryInfo dir, string dirTemp)
	{
		DirectoryInfo[] directories = dir.GetDirectories();
		foreach (DirectoryInfo directoryInfo in directories)
		{
			UpdateDialogs(directoryInfo, dirTemp + "/" + directoryInfo.Name);
		}
		FileInfo[] files = dir.GetFiles();
		foreach (FileInfo fileInfo in files)
		{
			if (fileInfo.Name.EndsWith("xlsx"))
			{
				UpdateExcelBook(fileInfo, dirTemp, updateOnlyText: true);
			}
		}
	}

	public void UpdateTalks(DirectoryInfo dir, string dirTemp)
	{
		FileInfo[] files = dir.GetFiles();
		foreach (FileInfo fileInfo in files)
		{
			if (fileInfo.Name == "god_talk.xlsx" || fileInfo.Name == "chara_talk.xlsx")
			{
				UpdateExcelBook(fileInfo, dirTemp, updateOnlyText: false);
			}
		}
	}

	public void UpdateExcelBook(FileInfo f, string dirTemp, bool updateOnlyText)
	{
		//IL_0026: Unknown result type (might be due to invalid IL or missing references)
		//IL_002c: Expected Obj, but got Unknown
		//IL_004a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0050: Expected Obj, but got Unknown
		string path = dirTemp + "/" + f.Name;
		if (!File.Exists(path))
		{
			return;
		}
		XSSFWorkbook val;
		using (FileStream fileStream = File.Open(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
		{
			val = new XSSFWorkbook((Stream)fileStream);
		}
		XSSFWorkbook val2;
		using (FileStream fileStream2 = File.Open(f.FullName, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
		{
			val2 = new XSSFWorkbook((Stream)fileStream2);
		}
		for (int i = 0; i < val2.NumberOfSheets; i++)
		{
			ISheet sheetAt = val2.GetSheetAt(i);
			ISheet sheet = val.GetSheet(sheetAt.SheetName);
			if (sheet == null)
			{
				Log.system = Log.system + "Old sheet not found:" + sheetAt.SheetName + Environment.NewLine;
				continue;
			}
			int num = UpdateExcelSheet(sheetAt, sheet, updateOnlyText);
			Log.system = Log.system + ((num == 0) ? "(No Changes) " : "(Updated) ") + f.FullName + "(" + sheetAt.SheetName + ")" + Environment.NewLine;
			if (num != 0)
			{
				Log.system = Log.system + num + Environment.NewLine;
			}
			Log.system += Environment.NewLine;
		}
		using FileStream fileStream3 = new FileStream(f.FullName, FileMode.Create, FileAccess.Write, FileShare.ReadWrite);
		((POIXMLDocument)val2).Write((Stream)fileStream3);
	}

	public int UpdateExcelSheet(ISheet destSheet, ISheet oldSheet, bool updateOnlytext)
	{
		//IL_0187: Unknown result type (might be due to invalid IL or missing references)
		//IL_0265: Unknown result type (might be due to invalid IL or missing references)
		Dictionary<string, string[]> dictionary = new Dictionary<string, string[]>();
		int num = 0;
		int num2 = 0;
		int num3 = 10;
		IRow row = destSheet.GetRow(0);
		IRow row2 = oldSheet.GetRow(0);
		List<SheetIndex> list = new List<SheetIndex>();
		int num4 = FindField(row, "id");
		int num5 = FindField(row2, "id");
		for (int i = 0; i < row.LastCellNum; i++)
		{
			ICell cell = row.GetCell(i);
			if (cell == null)
			{
				break;
			}
			string stringCellValue = cell.StringCellValue;
			if (stringCellValue == "id" || (updateOnlytext && stringCellValue != "text"))
			{
				continue;
			}
			for (int j = 0; j < row2.LastCellNum; j++)
			{
				cell = row2.GetCell(j);
				if (cell == null)
				{
					break;
				}
				if (cell.StringCellValue == stringCellValue)
				{
					list.Add(new SheetIndex
					{
						dest = i,
						old = j
					});
					Debug.Log((object)(destSheet.SheetName + "/" + stringCellValue + "/" + i + "/" + j));
					break;
				}
			}
		}
		for (int k = 2; k <= oldSheet.LastRowNum; k++)
		{
			IRow row3 = oldSheet.GetRow(k);
			if (row3 == null)
			{
				if (num2 >= num3)
				{
					break;
				}
				num2++;
				continue;
			}
			num2 = 0;
			ICell cell2 = row3.GetCell(num5);
			if (cell2 == null)
			{
				continue;
			}
			string text = (((int)cell2.CellType == 0) ? cell2.NumericCellValue.ToString() : cell2.StringCellValue);
			if (text.IsEmpty())
			{
				continue;
			}
			string[] array = new string[list.Count];
			for (int l = 0; l < list.Count; l++)
			{
				ICell cell3 = row3.GetCell(list[l].old);
				if (cell3 != null)
				{
					string stringCellValue2 = cell3.StringCellValue;
					if (!stringCellValue2.IsEmpty())
					{
						array[l] = stringCellValue2;
					}
				}
			}
			dictionary.Add(text, array);
		}
		num2 = 0;
		for (int m = 2; m <= destSheet.LastRowNum; m++)
		{
			IRow row4 = destSheet.GetRow(m);
			if (row4 == null)
			{
				if (num2 >= num3)
				{
					break;
				}
				num2++;
				continue;
			}
			num2 = 0;
			ICell cell4 = row4.GetCell(num4);
			if (cell4 == null)
			{
				continue;
			}
			string text2 = (((int)cell4.CellType == 0) ? cell4.NumericCellValue.ToString() : cell4.StringCellValue);
			if (text2.IsEmpty() || !dictionary.ContainsKey(text2))
			{
				continue;
			}
			string[] array2 = dictionary[text2];
			for (int n = 0; n < list.Count; n++)
			{
				ICell val = row4.GetCell(list[n].dest) ?? row4.CreateCell(list[n].dest, (CellType)1);
				if (val != null)
				{
					val.SetCellValue(array2[n]);
					val.SetCellType((CellType)1);
					val.SetAsActiveCell();
					num++;
				}
			}
		}
		return num;
		static int FindField(IRow val2, string id)
		{
			for (int num6 = 0; num6 < val2.LastCellNum; num6++)
			{
				ICell cell5 = val2.GetCell(num6);
				if (cell5 == null)
				{
					break;
				}
				if (cell5.StringCellValue == id)
				{
					return num6;
				}
			}
			return -1;
		}
	}
}
