using System;
using System.Collections.Generic;
using UnityEngine;

public class SourceChara : SourceDataString<SourceChara.Row>
{
	[Serializable]
	public class Row : CardRow
	{
		public int _id;

		public string aka_JP;

		public string aka;

		public int[] tiles_snow;

		public string hostility;

		public string biome;

		public string race;

		public string job;

		public string tactics;

		public string aiIdle;

		public int[] aiParam;

		public string[] actCombat;

		public string[] mainElement;

		public string equip;

		public string[] gachaFilter;

		public string tone;

		public string[] actIdle;

		public string bio;

		public string faith;

		public string[] works;

		public string[] hobbies;

		public string idText;

		public string moveAnime;

		public string[] recruitItems;

		public bool staticSkin;

		public int[] _tiles_snow;

		public int skinAntiSpider;

		[NonSerialized]
		public SourceRace.Row _race_row;

		[NonSerialized]
		public string name_L;

		[NonSerialized]
		public string detail_L;

		[NonSerialized]
		public string aka_L;

		public override bool UseAlias => false;

		public override string GetAlias => "n";

		public SourceRace.Row race_row
		{
			get
			{
				SourceRace.Row row = _race_row;
				if (row == null)
				{
					SourceRace.Row row2 = sources.races.map.TryGetValue(race) ?? sources.races.map["norland"];
					SourceRace.Row row3 = row2;
					_race_row = row2;
					row = row3;
				}
				return row;
			}
		}

		public override string RecipeID => id;

		public override string GetSearchName(bool jp)
		{
			string text;
			if (!jp)
			{
				text = _nameSearch;
				if (text == null)
				{
					return _nameSearch = (name.StartsWith("*") ? aka : name).ToLower();
				}
			}
			else
			{
				text = _nameSearchJP ?? (_nameSearchJP = (name_JP.StartsWith("*") ? GetText("aka") : GetText()).ToLower());
			}
			return text;
		}

		public override void SetTiles()
		{
			base.SetTiles();
			staticSkin = HasTag(CTAG.staticSkin);
			if (!Object.op_Implicit((Object)(object)renderData) || !Object.op_Implicit((Object)(object)renderData.pass))
			{
				return;
			}
			if (_tiles_snow == null || _tiles_snow.Length != tiles_snow.Length)
			{
				_tiles_snow = new int[tiles_snow.Length];
				for (int i = 0; i < tiles_snow.Length; i++)
				{
					_tiles_snow[i] = tiles_snow[i] / 100 * (int)renderData.pass.pmesh.tiling.x + tiles_snow[i] % 100;
				}
			}
			skinAntiSpider = ((staticSkin && HasTag(CTAG.antiSpider)) ? 1 : 0);
		}

		public override string GetName()
		{
			string text = GetText();
			text = text.Replace("#ele5", "").Replace("#ele4", "").Replace("#ele3", "")
				.Replace("#ele2", "")
				.Replace("#ele", "");
			if (text == "*r")
			{
				text = GetText("aka");
			}
			if (text[0] == ' ')
			{
				text = text.TrimStart(' ');
			}
			return text.Replace("  ", " ");
		}
	}

	public static readonly IReadOnlyDictionary<string, int> RowMapping;

	public static readonly IReadOnlyDictionary<string, string> TypeMapping;

	public Dictionary<string, Row> _rows = new Dictionary<string, Row>();

	public static Row rowDefaultPCC;

	public override string[] ImportFields => new string[1] { "aka" };

	public override Row CreateRow()
	{
		Row row = new Row();
		row.id = SourceData.GetString(0);
		row._id = SourceData.GetInt(1);
		row.name_JP = SourceData.GetString(2);
		row.name = SourceData.GetString(3);
		row.aka_JP = SourceData.GetString(4);
		row.aka = SourceData.GetString(5);
		row.idActor = SourceData.GetStringArray(6);
		row.sort = SourceData.GetInt(7);
		row.size = SourceData.GetIntArray(8);
		row._idRenderData = SourceData.GetString(9);
		row.tiles = SourceData.GetIntArray(10);
		row.tiles_snow = SourceData.GetIntArray(11);
		row.colorMod = SourceData.GetInt(12);
		row.components = SourceData.GetStringArray(13);
		row.defMat = SourceData.GetString(14);
		row.LV = SourceData.GetInt(15);
		row.chance = SourceData.GetInt(16);
		row.quality = SourceData.GetInt(17);
		row.hostility = SourceData.GetString(18);
		row.biome = SourceData.GetString(19);
		row.tag = SourceData.GetStringArray(20);
		row.trait = SourceData.GetStringArray(21);
		row.race = SourceData.GetString(22);
		row.job = SourceData.GetString(23);
		row.tactics = SourceData.GetString(24);
		row.aiIdle = SourceData.GetString(25);
		row.aiParam = SourceData.GetIntArray(26);
		row.actCombat = SourceData.GetStringArray(27);
		row.mainElement = SourceData.GetStringArray(28);
		row.elements = Core.ParseElements(SourceData.GetStr(29));
		row.equip = SourceData.GetString(30);
		row.loot = SourceData.GetStringArray(31);
		row.category = SourceData.GetString(32);
		row.filter = SourceData.GetStringArray(33);
		row.gachaFilter = SourceData.GetStringArray(34);
		row.tone = SourceData.GetString(35);
		row.actIdle = SourceData.GetStringArray(36);
		row.lightData = SourceData.GetString(37);
		row.idExtra = SourceData.GetString(38);
		row.bio = SourceData.GetString(39);
		row.faith = SourceData.GetString(40);
		row.works = SourceData.GetStringArray(41);
		row.hobbies = SourceData.GetStringArray(42);
		row.idText = SourceData.GetString(43);
		row.moveAnime = SourceData.GetString(44);
		row.factory = SourceData.GetStringArray(45);
		row.components = SourceData.GetStringArray(46);
		row.recruitItems = SourceData.GetStringArray(47);
		row.detail_JP = SourceData.GetString(48);
		row.detail = SourceData.GetString(49);
		return row;
	}

	public override Row CreateRowByMapping(IReadOnlyDictionary<string, int> mapping)
	{
		Row row = new Row();
		row.id = SourceData.GetString(mapping["id"]);
		row._id = SourceData.GetInt(mapping["_id"]);
		row.name_JP = SourceData.GetString(mapping["name_JP"]);
		row.name = SourceData.GetString(mapping["name"]);
		row.aka_JP = SourceData.GetString(mapping["aka_JP"]);
		row.aka = SourceData.GetString(mapping["aka"]);
		row.idActor = SourceData.GetStringArray(mapping["idActor"]);
		row.sort = SourceData.GetInt(mapping["sort"]);
		row.size = SourceData.GetIntArray(mapping["size"]);
		row._idRenderData = SourceData.GetString(mapping["_idRenderData"]);
		row.tiles = SourceData.GetIntArray(mapping["tiles"]);
		row.tiles_snow = SourceData.GetIntArray(mapping["tiles_snow"]);
		row.colorMod = SourceData.GetInt(mapping["colorMod"]);
		row.components = SourceData.GetStringArray(mapping["components"]);
		row.defMat = SourceData.GetString(mapping["defMat"]);
		row.LV = SourceData.GetInt(mapping["LV"]);
		row.chance = SourceData.GetInt(mapping["chance"]);
		row.quality = SourceData.GetInt(mapping["quality"]);
		row.hostility = SourceData.GetString(mapping["hostility"]);
		row.biome = SourceData.GetString(mapping["biome"]);
		row.tag = SourceData.GetStringArray(mapping["tag"]);
		row.trait = SourceData.GetStringArray(mapping["trait"]);
		row.race = SourceData.GetString(mapping["race"]);
		row.job = SourceData.GetString(mapping["job"]);
		row.tactics = SourceData.GetString(mapping["tactics"]);
		row.aiIdle = SourceData.GetString(mapping["aiIdle"]);
		row.aiParam = SourceData.GetIntArray(mapping["aiParam"]);
		row.actCombat = SourceData.GetStringArray(mapping["actCombat"]);
		row.mainElement = SourceData.GetStringArray(mapping["mainElement"]);
		row.elements = Core.ParseElements(SourceData.GetStr(mapping["elements"]));
		row.equip = SourceData.GetString(mapping["equip"]);
		row.loot = SourceData.GetStringArray(mapping["loot"]);
		row.category = SourceData.GetString(mapping["category"]);
		row.filter = SourceData.GetStringArray(mapping["filter"]);
		row.gachaFilter = SourceData.GetStringArray(mapping["gachaFilter"]);
		row.tone = SourceData.GetString(mapping["tone"]);
		row.actIdle = SourceData.GetStringArray(mapping["actIdle"]);
		row.lightData = SourceData.GetString(mapping["lightData"]);
		row.idExtra = SourceData.GetString(mapping["idExtra"]);
		row.bio = SourceData.GetString(mapping["bio"]);
		row.faith = SourceData.GetString(mapping["faith"]);
		row.works = SourceData.GetStringArray(mapping["works"]);
		row.hobbies = SourceData.GetStringArray(mapping["hobbies"]);
		row.idText = SourceData.GetString(mapping["idText"]);
		row.moveAnime = SourceData.GetString(mapping["moveAnime"]);
		row.factory = SourceData.GetStringArray(mapping["factory"]);
		row.components = SourceData.GetStringArray(mapping["components"]);
		row.recruitItems = SourceData.GetStringArray(mapping["recruitItems"]);
		row.detail_JP = SourceData.GetString(mapping["detail_JP"]);
		row.detail = SourceData.GetString(mapping["detail"]);
		return row;
	}

	public override void SetRow(Row r)
	{
		map[r.id] = r;
	}

	public override IReadOnlyDictionary<string, int> GetRowMapping()
	{
		return RowMapping;
	}

	public override IReadOnlyDictionary<string, string> GetTypeMapping()
	{
		return TypeMapping;
	}

	public override void BackupPref()
	{
		SourceAsset._SavePrefs("prefs_auto");
		_rows.Clear();
		foreach (Row row in rows)
		{
			_rows[row.id] = row;
		}
	}

	public override void RestorePref()
	{
		foreach (Row row in rows)
		{
			row.pref = _rows.TryGetValue(row.id)?.pref ?? new SourcePref();
		}
	}

	public override void ValidatePref()
	{
		foreach (Row row in rows)
		{
			row.pref.Validate();
		}
	}

	static SourceChara()
	{
		Dictionary<string, int> dictionary = new Dictionary<string, int>();
		dictionary["id"] = 0;
		dictionary["_id"] = 1;
		dictionary["name_JP"] = 2;
		dictionary["name"] = 3;
		dictionary["aka_JP"] = 4;
		dictionary["aka"] = 5;
		dictionary["idActor"] = 6;
		dictionary["sort"] = 7;
		dictionary["size"] = 8;
		dictionary["_idRenderData"] = 9;
		dictionary["tiles"] = 10;
		dictionary["tiles_snow"] = 11;
		dictionary["colorMod"] = 12;
		dictionary["components"] = 13;
		dictionary["defMat"] = 14;
		dictionary["LV"] = 15;
		dictionary["chance"] = 16;
		dictionary["quality"] = 17;
		dictionary["hostility"] = 18;
		dictionary["biome"] = 19;
		dictionary["tag"] = 20;
		dictionary["trait"] = 21;
		dictionary["race"] = 22;
		dictionary["job"] = 23;
		dictionary["tactics"] = 24;
		dictionary["aiIdle"] = 25;
		dictionary["aiParam"] = 26;
		dictionary["actCombat"] = 27;
		dictionary["mainElement"] = 28;
		dictionary["elements"] = 29;
		dictionary["equip"] = 30;
		dictionary["loot"] = 31;
		dictionary["category"] = 32;
		dictionary["filter"] = 33;
		dictionary["gachaFilter"] = 34;
		dictionary["tone"] = 35;
		dictionary["actIdle"] = 36;
		dictionary["lightData"] = 37;
		dictionary["idExtra"] = 38;
		dictionary["bio"] = 39;
		dictionary["faith"] = 40;
		dictionary["works"] = 41;
		dictionary["hobbies"] = 42;
		dictionary["idText"] = 43;
		dictionary["moveAnime"] = 44;
		dictionary["factory"] = 45;
		dictionary["components"] = 46;
		dictionary["recruitItems"] = 47;
		dictionary["detail_JP"] = 48;
		dictionary["detail"] = 49;
		RowMapping = dictionary;
		Dictionary<string, string> dictionary2 = new Dictionary<string, string>();
		dictionary2["id"] = "string";
		dictionary2["_id"] = "int";
		dictionary2["name_JP"] = "string";
		dictionary2["name"] = "string";
		dictionary2["aka_JP"] = "string";
		dictionary2["aka"] = "string";
		dictionary2["idActor"] = "string[]";
		dictionary2["sort"] = "int";
		dictionary2["size"] = "int[]";
		dictionary2["_idRenderData"] = "string";
		dictionary2["tiles"] = "int[]";
		dictionary2["tiles_snow"] = "int[]";
		dictionary2["colorMod"] = "int";
		dictionary2["components"] = "string[]";
		dictionary2["defMat"] = "string";
		dictionary2["LV"] = "int";
		dictionary2["chance"] = "int";
		dictionary2["quality"] = "int";
		dictionary2["hostility"] = "string";
		dictionary2["biome"] = "string";
		dictionary2["tag"] = "string[]";
		dictionary2["trait"] = "string[]";
		dictionary2["race"] = "string";
		dictionary2["job"] = "string";
		dictionary2["tactics"] = "string";
		dictionary2["aiIdle"] = "string";
		dictionary2["aiParam"] = "int[]";
		dictionary2["actCombat"] = "string[]";
		dictionary2["mainElement"] = "string[]";
		dictionary2["elements"] = "elements";
		dictionary2["equip"] = "string";
		dictionary2["loot"] = "string[]";
		dictionary2["category"] = "string";
		dictionary2["filter"] = "string[]";
		dictionary2["gachaFilter"] = "string[]";
		dictionary2["tone"] = "string";
		dictionary2["actIdle"] = "string[]";
		dictionary2["lightData"] = "string";
		dictionary2["idExtra"] = "string";
		dictionary2["bio"] = "string";
		dictionary2["faith"] = "string";
		dictionary2["works"] = "string[]";
		dictionary2["hobbies"] = "string[]";
		dictionary2["idText"] = "string";
		dictionary2["moveAnime"] = "string";
		dictionary2["factory"] = "string[]";
		dictionary2["components"] = "string[]";
		dictionary2["recruitItems"] = "string[]";
		dictionary2["detail_JP"] = "string";
		dictionary2["detail"] = "string";
		TypeMapping = dictionary2;
	}
}
