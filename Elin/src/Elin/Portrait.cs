using System.Collections.Generic;
using System.Linq;
using UnityEngine;
using UnityEngine.UI;

public class Portrait : UIButton
{
	public static readonly Vector2Int standardSize = new Vector2Int(240, 320);

	public static readonly Vector2Int standardFullSize = new Vector2Int(529, 838);

	public static readonly SpriteLoadOption loadOption = new SpriteLoadOption
	{
		pivot = new Vector2(0.5f, 0f)
	};

	public static readonly SpriteLoadOption loadOptionFull = new SpriteLoadOption
	{
		pivot = new Vector2(0.5f, 0f)
	};

	public static ModItemList<Sprite> modPortraitBGFs = new ModItemList<Sprite>(3);

	public static ModItemList<Sprite> modPortraitBGs = new ModItemList<Sprite>(3);

	public static ModItemList<Sprite> modPortraits = new ModItemList<Sprite>(3, loadOption);

	public static ModItemList<Sprite> modOverlays = new ModItemList<Sprite>(3, loadOption);

	public static ModItemList<Sprite> modFull = new ModItemList<Sprite>(3, loadOptionFull);

	public static Dictionary<string, List<ModItem<Sprite>>> dictList = new Dictionary<string, List<ModItem<Sprite>>>();

	public static HashSet<string> allIds = new HashSet<string>();

	public Image portrait;

	public Image overlay;

	public Image imageChara;

	public Image imageFaith;

	public Image imageFull;

	public Image imageFrame;

	public Sprite spriteNoPortrait;

	public bool enableFull = true;

	public bool hideIfNoPortrait;

	public bool fixSpritePos = true;

	public bool showPortrait = true;

	public float charaScale = 1f;

	private bool defaultsCached;

	private Material defaultMaterial;

	private Color defaultColor;

	private Vector2 defaultPivot;

	private Vector2 defaultAnchoredPosition;

	private Vector3 defaultScale;

	private bool defaultPreserveAspect;

	public static bool UsePortraitAA
	{
		get
		{
			if (Object.op_Implicit((Object)(object)EClass.core) && EClass.core.config != null)
			{
				return EClass.core.config.test.aaPortrait;
			}
			return false;
		}
	}

	public static bool UsePortraitFilter
	{
		get
		{
			if (Object.op_Implicit((Object)(object)EClass.core) && EClass.core.config != null)
			{
				return EClass.core.config.test.aaPortraitFilter;
			}
			return false;
		}
	}

	public static List<ModItem<Sprite>> ListPlayerPortraits(int gender, bool nullPortrait = false)
	{
		List<ModItem<Sprite>> list = ListPortraits(gender, "c").Concat(ListPortraits(gender, "guard")).Concat(ListPortraits(gender, "special")).Concat(ListPortraits(gender, "foxfolk"))
			.ToList();
		if (nullPortrait)
		{
			list.Insert(0, new ModItem<Sprite>(null));
		}
		return list;
	}

	public static List<ModItem<Sprite>> ListPortraits(string idDict)
	{
		List<ModItem<Sprite>> list = dictList.TryGetValue(idDict);
		if (list == null || list.Count == 0)
		{
			list = new List<ModItem<Sprite>>();
			foreach (ModItem<Sprite> item in modPortraits.list)
			{
				if (item.id.Contains(idDict))
				{
					list.Add(item);
				}
			}
			dictList.Add(idDict, list);
		}
		return list;
	}

	public static List<ModItem<Sprite>> ListPortraits(int gender, string cat)
	{
		if (cat.IsEmpty())
		{
			cat = "c";
		}
		string key = cat + gender;
		List<ModItem<Sprite>> list = dictList.TryGetValue(key);
		if (list == null || list.Count == 0)
		{
			list = new List<ModItem<Sprite>>();
			foreach (ModItem<Sprite> item in modPortraits.list)
			{
				string[] array = item.id.Split('-')[0].Split('_');
				if (!(array[0] != cat))
				{
					int num = ((array.Length > 1) ? ((array[1] == "m") ? 2 : ((array[1] == "f") ? 1 : 0)) : 0);
					if (num == 0 || gender == 0 || gender == num)
					{
						list.Add(item);
					}
				}
			}
			dictList.Add(key, list);
		}
		return list;
	}

	public static string GetRandomPortrait(string idDict)
	{
		return ListPortraits(idDict).RandomItem().id;
	}

	public static string GetRandomPortrait(int gender, string cat)
	{
		return ListPortraits(gender, cat).RandomItem().id;
	}

	public static bool Exists(string id)
	{
		return modPortraits.dict.ContainsKey(id);
	}

	private void CacheDefaults()
	{
		//IL_0041: Unknown result type (might be due to invalid IL or missing references)
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		//IL_004d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0052: Unknown result type (might be due to invalid IL or missing references)
		//IL_0059: Unknown result type (might be due to invalid IL or missing references)
		//IL_005e: Unknown result type (might be due to invalid IL or missing references)
		//IL_006f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0074: Unknown result type (might be due to invalid IL or missing references)
		if (!defaultsCached && Object.op_Implicit((Object)(object)portrait))
		{
			defaultsCached = true;
			RectTransform rectTransform = ((Graphic)portrait).rectTransform;
			defaultMaterial = ((Graphic)portrait).material;
			defaultColor = ((Graphic)portrait).color;
			defaultPivot = rectTransform.pivot;
			defaultAnchoredPosition = rectTransform.anchoredPosition;
			defaultScale = ((Component)portrait).transform.localScale;
			defaultPreserveAspect = portrait.preserveAspect;
		}
	}

	private void RestoreDefaults()
	{
		//IL_0039: Unknown result type (might be due to invalid IL or missing references)
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_0050: Unknown result type (might be due to invalid IL or missing references)
		//IL_0066: Unknown result type (might be due to invalid IL or missing references)
		if (defaultsCached && Object.op_Implicit((Object)(object)portrait))
		{
			RectTransform rectTransform = ((Graphic)portrait).rectTransform;
			((Graphic)portrait).material = defaultMaterial;
			((Graphic)portrait).color = defaultColor;
			rectTransform.pivot = defaultPivot;
			rectTransform.anchoredPosition = defaultAnchoredPosition;
			((Component)portrait).transform.localScale = defaultScale;
			portrait.preserveAspect = defaultPreserveAspect;
		}
	}

	public void SetPerson(Person p)
	{
		//IL_0077: Unknown result type (might be due to invalid IL or missing references)
		//IL_009f: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a5: Unknown result type (might be due to invalid IL or missing references)
		((Component)this).gameObject.SetActive(true);
		if (p.hasChara && p.chara.GetIdPortrait() == p.idPortrait)
		{
			SetChara(p.chara);
		}
		else if (!p.idPortrait.IsEmpty())
		{
			Rand.SetSeed(p.uidChara);
			SetPortrait(p.idPortrait, PCCManager.current.GetBodySet("female").map["hair"].GetRandomColor());
			Rand.SetSeed();
		}
		else if (p.source != null)
		{
			SetPortrait(p.source.portrait);
		}
		else
		{
			((Component)this).gameObject.SetActive(false);
		}
	}

	public void SetChara(Chara c, PCCData pccData = null)
	{
		//IL_00d5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ff: Unknown result type (might be due to invalid IL or missing references)
		//IL_011f: Unknown result type (might be due to invalid IL or missing references)
		//IL_013b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0140: Unknown result type (might be due to invalid IL or missing references)
		//IL_015b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0175: Unknown result type (might be due to invalid IL or missing references)
		//IL_017a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0072: Unknown result type (might be due to invalid IL or missing references)
		//IL_007d: Unknown result type (might be due to invalid IL or missing references)
		//IL_009c: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bb: Unknown result type (might be due to invalid IL or missing references)
		//IL_021e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0224: Unknown result type (might be due to invalid IL or missing references)
		//IL_0252: Unknown result type (might be due to invalid IL or missing references)
		//IL_02c6: Unknown result type (might be due to invalid IL or missing references)
		//IL_0203: Unknown result type (might be due to invalid IL or missing references)
		//IL_0209: Unknown result type (might be due to invalid IL or missing references)
		//IL_030f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0306: Unknown result type (might be due to invalid IL or missing references)
		//IL_0314: Unknown result type (might be due to invalid IL or missing references)
		//IL_0384: Unknown result type (might be due to invalid IL or missing references)
		//IL_0359: Unknown result type (might be due to invalid IL or missing references)
		//IL_035e: Unknown result type (might be due to invalid IL or missing references)
		//IL_034a: Unknown result type (might be due to invalid IL or missing references)
		//IL_034f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0354: Unknown result type (might be due to invalid IL or missing references)
		((Behaviour)portrait).enabled = true;
		((Behaviour)overlay).enabled = true;
		if (Object.op_Implicit((Object)(object)imageChara))
		{
			imageChara.sprite = c.GetSprite();
			((Graphic)imageChara).SetNativeSize();
			if (fixSpritePos)
			{
				if (c.IsPCC)
				{
					((Transform)((Graphic)imageChara).rectTransform).localScale = new Vector3(1.3f, 1.4f, 1f) * charaScale;
					((Graphic)imageChara).rectTransform.anchoredPosition = new Vector2(-25f, 10f);
					((Graphic)imageChara).rectTransform.pivot = new Vector2(0.5f, 0.3f);
				}
				else
				{
					((Transform)((Graphic)imageChara).rectTransform).localScale = Vector3.one * charaScale;
					((Graphic)imageChara).rectTransform.anchoredPosition = new Vector2(-25f, 28f);
					((Graphic)imageChara).rectTransform.pivot = c.source.renderData.imagePivot;
					SourcePref pref = c.Pref;
					Rect rect = imageChara.sprite.rect;
					float num = rect.height / 128f;
					RectTransform rectTransform = ((Graphic)imageChara).rectTransform;
					((Transform)rectTransform).localPosition = ((Transform)rectTransform).localPosition + new Vector3((float)pref.pivotX, (float)pref.pivotY * num, 0f);
				}
			}
		}
		if (Object.op_Implicit((Object)(object)imageFaith))
		{
			imageFaith.sprite = c.faith.GetSprite();
		}
		if (c.GetIdPortrait().IsEmpty() || modPortraits.GetItem(c.GetIdPortrait(), returnNull: true) == null)
		{
			if (hideIfNoPortrait)
			{
				((Behaviour)portrait).enabled = false;
				((Behaviour)overlay).enabled = false;
				return;
			}
			if (Object.op_Implicit((Object)(object)spriteNoPortrait))
			{
				SetPortrait(isPortrait: false, spriteNoPortrait);
				return;
			}
			SetPortrait(isPortrait: false, c.GetSprite());
			c.SetImage(portrait);
			((Component)portrait).transform.localScale = new Vector3(1f, 1f, 1f);
			portrait.preserveAspect = true;
			((Graphic)portrait).SetNativeSize();
			((Component)(object)portrait).Rect().SetAnchor(0.5f, 0f, 0.5f, 0f);
			((Component)(object)portrait).Rect().SetPivot(0.5f, 0f);
			((Component)(object)portrait).Rect().anchoredPosition = new Vector2(0f, 0f);
			((Graphic)portrait).material = EClass.core.refs.matUIPortraitChara;
			return;
		}
		if (pccData == null && c.isChara)
		{
			pccData = c.Chara.pccData;
		}
		Color colorOverlay = ((pccData != null) ? pccData.GetHairColor(true) : Color.white);
		((Behaviour)overlay).enabled = true;
		if (pccData == null)
		{
			if (c.GetInt(105) != 0)
			{
				colorOverlay = Color32.op_Implicit(IntColor.FromInt(c.GetInt(105)));
			}
			else
			{
				colorOverlay = GetRandomHairColor(c);
				if (c.id == "shojo")
				{
					((Behaviour)overlay).enabled = false;
				}
			}
		}
		SetPortrait(c.GetIdPortrait(), colorOverlay);
	}

	public Color GetRandomHairColor(Chara c)
	{
		//IL_0029: Unknown result type (might be due to invalid IL or missing references)
		Rand.SetSeed(c.uid);
		Color randomColor = PCCManager.current.GetBodySet("female").map["hair"].GetRandomColor();
		Rand.SetSeed();
		return randomColor;
	}

	public void SetPortrait(string id, Color colorOverlay = default(Color), bool applyColorMod = true)
	{
		//IL_006d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0061: Unknown result type (might be due to invalid IL or missing references)
		//IL_0062: Unknown result type (might be due to invalid IL or missing references)
		//IL_0067: Unknown result type (might be due to invalid IL or missing references)
		Sprite spritePortrait = modPortraits.GetItem(id).GetObject();
		Sprite spriteOverlay = modOverlays.GetObject(id + "-overlay");
		Sprite spriteFull = ((enableFull && Object.op_Implicit((Object)(object)imageFull)) ? modFull.GetObject(id + "-full") : null);
		if (applyColorMod)
		{
			colorOverlay = PCCManager.current.ApplyColorMod(colorOverlay);
		}
		SetPortrait(isPortrait: true, spritePortrait, spriteOverlay, colorOverlay, spriteFull);
	}

	public void SetPortrait(bool isPortrait, Sprite spritePortrait, Sprite spriteOverlay = null, Color colorOverlay = default(Color), Sprite spriteFull = null)
	{
		//IL_004a: Unknown result type (might be due to invalid IL or missing references)
		//IL_006a: Unknown result type (might be due to invalid IL or missing references)
		//IL_008a: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fe: Unknown result type (might be due to invalid IL or missing references)
		//IL_0105: Unknown result type (might be due to invalid IL or missing references)
		CacheDefaults();
		if (isPortrait)
		{
			RestoreDefaults();
		}
		bool aa = UsePortraitAA;
		bool filter = UsePortraitFilter;
		((Graphic)portrait).rectTransform.anchorMin = ((Graphic)overlay).rectTransform.anchorMin;
		((Graphic)portrait).rectTransform.anchorMax = ((Graphic)overlay).rectTransform.anchorMax;
		((Graphic)portrait).rectTransform.sizeDelta = ((Graphic)overlay).rectTransform.sizeDelta;
		if (Object.op_Implicit((Object)(object)spritePortrait))
		{
			portrait.sprite = spritePortrait;
			FixTexture(spritePortrait);
		}
		if (Object.op_Implicit((Object)(object)overlay))
		{
			FixTexture(spriteOverlay);
			overlay.sprite = spriteOverlay;
			((Graphic)overlay).color = new Color(colorOverlay.r * 1.1f, colorOverlay.g * 1.1f, colorOverlay.b * 1.1f, colorOverlay.a);
			((Component)(object)overlay).SetActive(Object.op_Implicit((Object)(object)spriteOverlay));
		}
		if (enableFull && Object.op_Implicit((Object)(object)imageFull))
		{
			FixTexture(spriteFull);
			imageFull.sprite = spriteFull;
			((Component)this).gameObject.SetActive(!Object.op_Implicit((Object)(object)spriteFull));
			((Component)(object)imageFull).SetActive(Object.op_Implicit((Object)(object)spriteFull));
		}
		if (!showPortrait)
		{
			((Component)(object)portrait).SetActive(enable: false);
			((Component)(object)overlay).SetActive(enable: false);
		}
		void FixTexture(Sprite s)
		{
			//IL_003f: Unknown result type (might be due to invalid IL or missing references)
			//IL_0041: Unknown result type (might be due to invalid IL or missing references)
			//IL_0046: Unknown result type (might be due to invalid IL or missing references)
			//IL_004a: Unknown result type (might be due to invalid IL or missing references)
			if (Object.op_Implicit((Object)(object)s) && isPortrait)
			{
				Texture2D texture = s.texture;
				((Texture)texture).wrapMode = (TextureWrapMode)1;
				FilterMode val = (FilterMode)((filter && ((Texture)texture).mipmapCount > 1) ? 2 : (aa ? 1 : 0));
				if (((Texture)texture).filterMode != val)
				{
					((Texture)texture).filterMode = val;
				}
			}
		}
	}

	static Portrait()
	{
		//IL_000a: Unknown result type (might be due to invalid IL or missing references)
		//IL_000f: Unknown result type (might be due to invalid IL or missing references)
		//IL_001e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_0038: Unknown result type (might be due to invalid IL or missing references)
		//IL_003d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0057: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
	}
}
