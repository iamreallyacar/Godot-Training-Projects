using System;
using System.IO;
using System.Text;
using IniParser;
using IniParser.Model;
using UnityEngine;

public class SpriteData
{
	public const float DefaultPPU = 100f;

	public string id;

	public string path;

	public Texture2D tex;

	public Sprite[] sprites;

	public DateTime dateTex;

	public DateTime dateIni;

	public DateTime datePref;

	public int frame = 1;

	public int scale = 50;

	public float time = 0.2f;

	public SourcePref pref;

	public bool tryFixPrefNotLoadedAtStart;

	public static float BaseWidth(Sprite s)
	{
		//IL_0001: Unknown result type (might be due to invalid IL or missing references)
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		Rect rect = s.rect;
		return rect.width * 100f / s.pixelsPerUnit;
	}

	public static float BaseHeight(Sprite s)
	{
		//IL_0001: Unknown result type (might be due to invalid IL or missing references)
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		Rect rect = s.rect;
		return rect.height * 100f / s.pixelsPerUnit;
	}

	public void Init()
	{
		try
		{
			id = Path.GetFileNameWithoutExtension(path);
			LoadAnimationIni();
			LoadPref();
		}
		catch (Exception ex)
		{
			Debug.LogException(ex);
			Debug.LogError((object)("#sprite failed " + id + "/" + path));
		}
	}

	public void LoadPref()
	{
		pref = null;
		if (File.Exists(path + ".pref"))
		{
			pref = SourcePref.ReadFromIni(path + ".pref");
		}
	}

	public void LoadPrefAndFixDensity()
	{
		float num = pref?.ScaleTex ?? 1f;
		LoadPref();
		if (sprites != null && !Mathf.Approximately(num, pref?.ScaleTex ?? 1f))
		{
			LoadSprites();
		}
	}

	public void LoadAnimationIni()
	{
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		if (!File.Exists(path + ".ini"))
		{
			frame = 1;
			scale = 50;
			time = 0.2f;
			return;
		}
		try
		{
			IniData val = new FileIniDataParser().ReadFile(path + ".ini", Encoding.UTF8);
			frame = Mathf.Max(1, (!int.TryParse(val.GetKey("frame"), out var result)) ? 1 : result);
			scale = (int.TryParse(val.GetKey("scale"), out var result2) ? result2 : 50);
			time = (float.TryParse(val.GetKey("time"), out var result3) ? Mathf.Max(0.016f, result3) : 0.2f);
		}
		catch (Exception ex)
		{
			Debug.LogException(ex);
		}
	}

	public void LoadSprites()
	{
		//IL_01ae: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d4: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d9: Unknown result type (might be due to invalid IL or missing references)
		//IL_0145: Unknown result type (might be due to invalid IL or missing references)
		//IL_014a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0164: Unknown result type (might be due to invalid IL or missing references)
		//IL_0169: Unknown result type (might be due to invalid IL or missing references)
		Texture2D val = IO.LoadPNG(path + ".png", (FilterMode)0);
		Debug.Log((object)(((Texture)val).width + "/" + ((Texture)val).height + "/" + path));
		if (Object.op_Implicit((Object)(object)tex))
		{
			if (((Texture)val).width != ((Texture)tex).width || ((Texture)val).height != ((Texture)tex).height)
			{
				tex.Reinitialize(((Texture)val).width, ((Texture)val).height);
			}
			tex.SetPixels32(val.GetPixels32());
			tex.Apply();
			Object.Destroy((Object)(object)val);
		}
		else
		{
			tex = val;
		}
		int num = ((Texture)tex).width / frame;
		int height = ((Texture)tex).height;
		float num2 = 100f * (pref?.ScaleTex ?? 1f);
		if (sprites != null && sprites.Length == frame && Object.op_Implicit((Object)(object)sprites[0]))
		{
			Rect rect = sprites[0].rect;
			if (Mathf.Approximately(rect.width, (float)num))
			{
				rect = sprites[0].rect;
				if (Mathf.Approximately(rect.height, (float)height) && Mathf.Approximately(sprites[0].pixelsPerUnit, num2))
				{
					return;
				}
			}
		}
		sprites = new Sprite[frame];
		Vector2 val2 = new Vector2(0.5f, 0.5f);
		for (int i = 0; i < frame; i++)
		{
			sprites[i] = Sprite.Create(tex, new Rect((float)(i * num), 0f, (float)num, (float)height), val2, num2, 0u, (SpriteMeshType)0);
		}
	}

	public Sprite[] GetSprites()
	{
		if (sprites == null)
		{
			Load();
		}
		return sprites;
	}

	public Sprite GetSprite()
	{
		if (sprites == null)
		{
			Load();
		}
		return sprites.TryGet(0, returnNull: true);
	}

	public void Validate()
	{
		if (IsDirty(".png", ref dateTex) || IsDirty(".ini", ref dateIni) || IsDirty(".pref", ref datePref))
		{
			Load();
		}
		bool IsDirty(string p, ref DateTime lastChecked)
		{
			string text = path + p;
			if (!File.Exists(text))
			{
				return false;
			}
			DateTime lastWriteTimeUtc = File.GetLastWriteTimeUtc(text);
			if (lastWriteTimeUtc == lastChecked)
			{
				return false;
			}
			lastChecked = lastWriteTimeUtc;
			return true;
		}
	}

	public void Load()
	{
		LoadAnimationIni();
		LoadPref();
		LoadSprites();
	}
}
