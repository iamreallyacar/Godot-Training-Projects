using System;
using System.IO;
using System.Text;
using IniParser;
using IniParser.Model;
using Newtonsoft.Json;
using UnityEngine;

[Serializable]
public class SourcePref : EClass, ISerializationCallbackReceiver
{
	public const int TotalPrefInts = 26;

	[JsonProperty]
	public int[] ints = new int[26];

	public BitArray32 _bits1;

	public int test
	{
		get
		{
			Validate();
			return ints[0];
		}
	}

	public PrefFlag flags
	{
		get
		{
			return ints[1].ToEnum<PrefFlag>();
		}
		set
		{
			ints[1] = (int)value;
		}
	}

	public int shadow
	{
		get
		{
			return ints[0];
		}
		set
		{
			ints[0] = value;
		}
	}

	public float height
	{
		get
		{
			return (float)ints[3] * 0.01f;
		}
		set
		{
			ints[3] = (int)(value * 100f);
		}
	}

	public int liquidMod
	{
		get
		{
			return ints[16];
		}
		set
		{
			ints[16] = value;
		}
	}

	public int liquidModMax
	{
		get
		{
			return ints[21];
		}
		set
		{
			ints[21] = value;
		}
	}

	public float hatY
	{
		get
		{
			return (float)ints[23] * 0.01f;
		}
		set
		{
			ints[23] = (int)(value * 100f);
		}
	}

	public float stackX
	{
		get
		{
			return (float)ints[17] * 0.01f;
		}
		set
		{
			ints[17] = (int)(value * 100f);
		}
	}

	public float x
	{
		get
		{
			return (float)ints[4] * 0.01f;
		}
		set
		{
			ints[4] = (int)(value * 100f);
		}
	}

	public float y
	{
		get
		{
			return (float)ints[5] * 0.01f;
		}
		set
		{
			ints[5] = (int)(value * 100f);
		}
	}

	public float z
	{
		get
		{
			return (float)ints[2] * 0.01f;
		}
		set
		{
			ints[2] = (int)(value * 100f);
		}
	}

	public int pivotX
	{
		get
		{
			return ints[6];
		}
		set
		{
			ints[6] = value;
		}
	}

	public int pivotY
	{
		get
		{
			return ints[7];
		}
		set
		{
			ints[7] = value;
		}
	}

	public int shadowX
	{
		get
		{
			return ints[8];
		}
		set
		{
			ints[8] = value;
		}
	}

	public int shadowY
	{
		get
		{
			return ints[9];
		}
		set
		{
			ints[9] = value;
		}
	}

	public int shadowRX
	{
		get
		{
			return ints[10];
		}
		set
		{
			ints[10] = value;
		}
	}

	public int shadowRY
	{
		get
		{
			return ints[11];
		}
		set
		{
			ints[11] = value;
		}
	}

	public int shadowBX
	{
		get
		{
			return ints[12];
		}
		set
		{
			ints[12] = value;
		}
	}

	public int shadowBY
	{
		get
		{
			return ints[13];
		}
		set
		{
			ints[13] = value;
		}
	}

	public int shadowBRX
	{
		get
		{
			return ints[14];
		}
		set
		{
			ints[14] = value;
		}
	}

	public int shadowBRY
	{
		get
		{
			return ints[15];
		}
		set
		{
			ints[15] = value;
		}
	}

	public int equipX
	{
		get
		{
			return ints[18];
		}
		set
		{
			ints[18] = value;
		}
	}

	public int equipY
	{
		get
		{
			return ints[19];
		}
		set
		{
			ints[19] = value;
		}
	}

	public int scaleIcon
	{
		get
		{
			return ints[20];
		}
		set
		{
			ints[20] = value;
		}
	}

	public int defaultAltitude
	{
		get
		{
			return ints[23];
		}
		set
		{
			ints[23] = value;
		}
	}

	public float heightFix
	{
		get
		{
			return (float)ints[24] * 0.01f;
		}
		set
		{
			ints[24] = (int)(value * 100f);
		}
	}

	public int scaleTex
	{
		get
		{
			return ints[25];
		}
		set
		{
			ints[25] = value;
		}
	}

	public float ScaleTex
	{
		get
		{
			Validate();
			if (ints[25] > 0)
			{
				return (float)ints[25] * 0.01f;
			}
			return 1f;
		}
	}

	public bool bypassShadow
	{
		get
		{
			return _bits1[0];
		}
		set
		{
			_bits1[0] = value;
		}
	}

	public bool UsePref => (ints[1] & 1) != 0;

	public bool Float => (ints[1] & 4) != 0;

	public bool Surface => (ints[1] & 8) != 0;

	public bool FloatUnderwater => (ints[1] & 0x10) != 0;

	public void OnAfterDeserialize()
	{
		Validate();
		_bits1.SetInt(ints[22]);
	}

	public void OnBeforeSerialize()
	{
		Validate();
		ints[22] = _bits1.ToInt();
	}

	public void Validate()
	{
		if (ints.Length < 26)
		{
			Array.Resize(ref ints, 26);
		}
	}

	public void WriteIni(string path)
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Expected Obj, but got Unknown
		Validate();
		FileIniDataParser val = new FileIniDataParser();
		if (File.Exists(path))
		{
			EClass.ui.Say("Ini file already exists.");
			return;
		}
		File.CreateText(path).Close();
		IniData val2 = val.ReadFile(path, Encoding.UTF8);
		val2.Global["x"] = ints[4].ToString();
		val2.Global["y"] = ints[5].ToString();
		val2.Global["z"] = ints[2].ToString();
		val2.Global["pivotX"] = pivotX.ToString();
		val2.Global["pivotY"] = pivotY.ToString();
		val2.Global["shadow"] = shadow.ToString();
		val2.Global["shadowX"] = shadowX.ToString();
		val2.Global["shadowY"] = shadowY.ToString();
		val2.Global["shadowRX"] = shadowRX.ToString();
		val2.Global["shadowRY"] = shadowRY.ToString();
		val2.Global["shadowBX"] = shadowBX.ToString();
		val2.Global["shadowBY"] = shadowBY.ToString();
		val2.Global["shadowBRX"] = shadowBRX.ToString();
		val2.Global["shadowBRY"] = shadowBRY.ToString();
		val2.Global["height"] = ints[3].ToString();
		val2.Global["heightFix"] = ints[24].ToString();
		val2.Global["scaleIcon"] = scaleIcon.ToString();
		val2.Global["scaleTex"] = scaleTex.ToString();
		val2.Global["liquidMod"] = liquidMod.ToString();
		val2.Global["liquidModMax"] = liquidModMax.ToString();
		val2.Global["hatY"] = ints[23].ToString();
		val2.Global["equipX"] = equipX.ToString();
		val2.Global["equipY"] = equipY.ToString();
		val2.Global["stackX"] = ints[17].ToString();
		val.WriteFile(path, val2, (Encoding)null);
	}

	public static SourcePref ReadFromIni(string path)
	{
		//IL_0005: Unknown result type (might be due to invalid IL or missing references)
		SourcePref sourcePref = new SourcePref();
		IniData val = new FileIniDataParser().ReadFile(path, Encoding.UTF8);
		sourcePref.ints[4] = val.Global["x"].ToInt();
		sourcePref.ints[5] = val.Global["y"].ToInt();
		sourcePref.ints[2] = val.Global["z"].ToInt();
		sourcePref.pivotX = val.Global["pivotX"].ToInt();
		sourcePref.pivotY = val.Global["pivotY"].ToInt();
		sourcePref.shadow = val.Global["shadow"].ToInt();
		sourcePref.shadowX = val.Global["shadowX"].ToInt();
		sourcePref.shadowY = val.Global["shadowY"].ToInt();
		sourcePref.shadowRX = val.Global["shadowRX"].ToInt();
		sourcePref.shadowRY = val.Global["shadowRY"].ToInt();
		sourcePref.shadowBX = val.Global["shadowBX"].ToInt();
		sourcePref.shadowBY = val.Global["shadowBY"].ToInt();
		sourcePref.shadowBRX = val.Global["shadowBRX"].ToInt();
		sourcePref.shadowBRY = val.Global["shadowBRY"].ToInt();
		sourcePref.ints[3] = val.Global["height"].ToInt();
		sourcePref.ints[24] = val.Global["heightFix"].ToInt();
		sourcePref.scaleIcon = val.Global["scaleIcon"].ToInt();
		sourcePref.scaleTex = val.Global["scaleTex"].ToInt();
		sourcePref.liquidMod = val.Global["liquidMod"].ToInt();
		sourcePref.liquidModMax = val.Global["liquidModMax"].ToInt();
		sourcePref.ints[23] = val.Global["hatY"].ToInt();
		sourcePref.equipX = val.Global["equipX"].ToInt();
		sourcePref.equipY = val.Global["equipY"].ToInt();
		sourcePref.ints[17] = val.Global["stackX"].ToInt();
		sourcePref.ints[1] = val.Global["flags"].ToInt();
		return sourcePref;
	}
}
