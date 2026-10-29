using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

public class RenderRow : SourceData.BaseRow, IRenderSource
{
	public static Dictionary<string, RenderData> DictRenderData = new Dictionary<string, RenderData>();

	public int[] tiles;

	public int[] _tiles;

	public int[] skins;

	public int colorMod;

	public int sort;

	public int value;

	public int LV;

	public int chance;

	public int tempChance;

	public int snowTile;

	public string name;

	public string name_JP;

	public string detail;

	public string detail_JP;

	public string _idRenderData;

	public string _tileType;

	public string defMat;

	public string colorType;

	public string category;

	public string idSound;

	public string aliasPref;

	public string[] components;

	public string[] factory;

	public string[] recipeKey;

	public string[] tag;

	public int W = 1;

	public int H = 1;

	public bool multisize;

	public bool fixedMaterial;

	public SourcePref pref;

	[NonSerialized]
	public RenderData renderData;

	[NonSerialized]
	public Sprite[,] sprites;

	[NonSerialized]
	public TileType tileType;

	[NonSerialized]
	public bool useAltColor;

	[NonSerialized]
	public bool useRandomColor;

	[NonSerialized]
	public bool useDyeColor;

	[NonSerialized]
	public SourceMaterial.Row DefaultMaterial;

	[NonSerialized]
	public SpriteReplacer replacer;

	[NonSerialized]
	public string _nameSearch;

	[NonSerialized]
	public string _nameSearchJP;

	[NonSerialized]
	private SourceCategory.Row _category;

	[NonSerialized]
	private string _recipeCat;

	public virtual string idString => "";

	public virtual string RecipeID => "";

	public virtual string pathRenderData => "Scene/Render/Data/";

	public virtual string idRenderData => _idRenderData;

	public virtual RenderData defaultRenderData => ResourceCache.Load<RenderData>(pathRenderData + "_Default");

	public virtual string pathSprite => "Scene/Render/Data/";

	public virtual string idSprite => "";

	public virtual string prefabName => "ThingActor";

	public SourceCategory.Row Category
	{
		get
		{
			if (_category == null && !sources.categories.map.TryGetValue(category, out _category))
			{
				Debug.LogError((object)("#source unknown category '" + category + "' for " + GetType().DeclaringType?.Name + " " + RecipeID + ", using 'obj'"));
				_category = sources.categories.map["obj"];
			}
			return _category;
		}
	}

	public string RecipeCat => _recipeCat ?? (_recipeCat = Category.recipeCat);

	public SourceManager sources => Core.Instance.sources;

	public bool HasTag(CTAG _tag)
	{
		return tag.Contains(_tag.ToString());
	}

	public virtual string GetSearchName(bool jp)
	{
		string text;
		if (!jp)
		{
			text = _nameSearch;
			if (text == null)
			{
				return _nameSearch = name.ToLower();
			}
		}
		else
		{
			text = _nameSearchJP ?? (_nameSearchJP = GetText().ToLower());
		}
		return text;
	}

	public bool ContainsTag(string _tag)
	{
		return tag.Contains(_tag);
	}

	public override void OnImportData(SourceData data)
	{
		base.OnImportData(data);
		_tiles = new int[0];
		SetTiles();
		if (defMat.Length > 0 && defMat[0] == '!')
		{
			fixedMaterial = true;
			defMat = defMat.Substring(1, defMat.Length - 1);
		}
		else
		{
			fixedMaterial = false;
		}
	}

	public void SetRenderData()
	{
		replacer = new SpriteReplacer();
		if (idRenderData.IsEmpty())
		{
			this.renderData = defaultRenderData;
		}
		else if (idRenderData[0] == '@')
		{
			string[] array = idRenderData.Replace("@", "").Split('#');
			string text = array[0];
			if (array.Length > 1)
			{
				aliasPref = array[1];
			}
			this.renderData = DictRenderData.TryGetValue(text);
			if ((Object)(object)this.renderData == (Object)null)
			{
				RenderData renderData = (ResourceCache.Load<RenderData>(pathRenderData + text) ?? defaultRenderData).Instantiate();
				if (this is SourceChara.Row)
				{
					renderData.offset.x += renderData.pass.pmesh.size.x * 0.5f;
					renderData.offset.y += renderData.pass.pmesh.size.y * 0.5f;
				}
				else
				{
					float num = renderData.pass.pmesh.size.x * 0.5f + renderData.pass.pmesh.pos.x;
					float num2 = renderData.pass.pmesh.size.y * 0.5f + renderData.pass.pmesh.pos.y;
					renderData.offset.x += num;
					renderData.offset.y += num2;
					renderData.offsetBack.x += num;
					renderData.offsetBack.y += num2;
					renderData.heldPos.x += num * 0.7f;
					renderData.heldPos.y += num2 * 0.7f;
				}
				renderData.pass = null;
				this.renderData = renderData;
				DictRenderData[text] = renderData;
			}
		}
		else
		{
			this.renderData = ResourceCache.Load<RenderData>(pathRenderData + idRenderData) ?? defaultRenderData;
		}
		if (!Application.isEditor && !aliasPref.IsEmpty())
		{
			pref = sources.cards.map[aliasPref].pref;
		}
		if (pref == null)
		{
			pref = new SourcePref();
		}
		if (!this.renderData.initialized)
		{
			this.renderData.Init();
		}
		SetTiles();
		switch (colorType?.Split('/').TryGet(0))
		{
		case "alt":
			useAltColor = true;
			break;
		case "random":
			useRandomColor = true;
			break;
		case "dye":
			useDyeColor = true;
			break;
		}
		Dictionary<string, SourceMaterial.Row> alias = sources.materials.alias;
		if (!alias.TryGetValue(defMat.IsEmpty("granite"), out var defaultMaterial))
		{
			defaultMaterial = alias["granite"];
			Debug.LogError((object)$"#source failed to set def mat '{defMat}' - {ModUtil.FindSourceRowPackage(this)}");
		}
		DefaultMaterial = defaultMaterial;
	}

	public virtual void SetTiles()
	{
		if (!Object.op_Implicit((Object)(object)renderData) || !Object.op_Implicit((Object)(object)renderData.pass))
		{
			return;
		}
		if (tiles == null || tiles.Length == 0)
		{
			_tiles = new int[1];
		}
		else if (_tiles.Length != tiles.Length)
		{
			_tiles = new int[tiles.Length];
			for (int i = 0; i < tiles.Length; i++)
			{
				_tiles[i] = tiles[i] / 100 * (int)renderData.pass.pmesh.tiling.x + tiles[i] % 100;
			}
		}
	}

	public int ConvertTile(int tile)
	{
		return renderData.ConvertTile(tile);
	}

	public Sprite GetSprite(int dir = 0, int skin = 0, bool snow = false)
	{
		//IL_01e4: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e9: Unknown result type (might be due to invalid IL or missing references)
		bool flag = this is SourceChara.Row;
		if (replacer.HasSprite(idSprite, renderData))
		{
			Sprite sprite = replacer.GetSprite(dir, skin, snow);
			if (Object.op_Implicit((Object)(object)sprite))
			{
				return sprite;
			}
		}
		int[] array = null ?? _tiles;
		if (sprites == null)
		{
			sprites = new Sprite[(skins == null) ? 1 : (skins.Length + 1), (array.Length == 0) ? 1 : array.Length];
		}
		if (flag)
		{
			dir = skin;
			skin = 0;
		}
		if (skin != 0 && skin >= sprites.GetLength(0))
		{
			skin = 0;
		}
		if (dir < 0)
		{
			dir *= -1;
		}
		if (dir >= array.Length)
		{
			dir = 0;
		}
		if (!Object.op_Implicit((Object)(object)sprites[skin, dir]))
		{
			MeshPass pass = renderData.pass;
			if (Object.op_Implicit((Object)(object)pass))
			{
				Texture texture = pass.mat.GetTexture("_MainTex");
				Texture2D val = (Texture2D)(object)((texture is Texture2D) ? texture : null);
				ProceduralMesh pmesh = pass.pmesh;
				int num = 0;
				num = ((skin != 0) ? Mathf.Abs(array[dir] + (skins[skin - 1] / 100 * (int)renderData.pass.pmesh.tiling.x + skins[skin - 1] % 100) * ((array[dir] > 0) ? 1 : (-1))) : Mathf.Abs(array[dir]));
				int num2 = (int)((float)((Texture)val).width / pmesh.tiling.x);
				int num3 = (int)((float)((Texture)val).height / pmesh.tiling.y);
				int num4 = (int)((float)num % pmesh.tiling.x);
				int num5 = (int)((float)num / pmesh.tiling.x);
				sprites[skin, dir] = Sprite.Create(val, new Rect((float)(num4 * num2), (float)(((Texture)val).height - (num5 + 1) * num3), (float)num2, (float)(num3 * ((!renderData.multiSize) ? 1 : 2))), Vector2.zero, 100f, 0u, (SpriteMeshType)0);
			}
			else
			{
				sprites[skin, dir] = SpriteSheet.Get(idSprite);
				if (!Object.op_Implicit((Object)(object)sprites[skin, dir]))
				{
					sprites[skin, dir] = Resources.Load<Sprite>(pathSprite + idSprite) ?? Resources.Load<Sprite>(pathSprite + idSprite + "_0");
				}
			}
			if (!Object.op_Implicit((Object)(object)sprites[skin, dir]))
			{
				sprites[skin, dir] = Core.Instance.refs.spriteNull;
			}
		}
		return sprites[skin, dir];
	}

	public void SetSpriteRenderer(SpriteRenderer sr, Sprite sprite = null, int matCol = 0, bool setTransform = true, int dir = 0, int idSkin = 0)
	{
		//IL_009c: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ae: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cb: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00de: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ee: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f2: Unknown result type (might be due to invalid IL or missing references)
		//IL_0110: Unknown result type (might be due to invalid IL or missing references)
		sr.sprite = sprite ?? GetSprite(dir, idSkin);
		if (renderData is RenderDataThing)
		{
			sr.sprite = EClass.core.refs.spriteThingActor;
		}
		int num = ((matCol == 0) ? 104025 : matCol);
		float num2 = (float)(num / 262144) * 0.01f;
		float num3 = 0.02f;
		float num4 = 0.3f;
		if (num2 != 0f)
		{
			num3 *= num2;
		}
		Color color = new Color(num3 * (float)(num % 262144 / 4096) + num4, num3 * (float)(num % 4096 / 64) + num4, num3 * (float)(num % 64) + num4, 1f);
		sr.color = color;
		if (setTransform)
		{
			Bounds bounds = ((Renderer)sr).bounds;
			float x = bounds.max.x;
			bounds = ((Renderer)sr).bounds;
			float num5 = x - bounds.min.x;
			bounds = ((Renderer)sr).bounds;
			_ = bounds.max;
			bounds = ((Renderer)sr).bounds;
			_ = bounds.min;
			((Component)sr).transform.localPosition = new Vector3(-0.5f * num5, 0f, 0f);
		}
	}

	public virtual SourcePref GetPref()
	{
		return pref;
	}

	public void SetImage(Image image, Sprite sprite = null, int matCol = 0, bool setNativeSize = true, int dir = 0, int idSkin = 0, Card card = null)
	{
		bool num = card != null && card.isChara && card.Chara.spriteReplacer != null && !card.HasHost;
		SourcePref sourcePref = ((card != null) ? card.Pref : GetPref());
		RenderData renderData = (num ? card.renderer.data : this.renderData);
		SetImage(image, sprite, matCol, setNativeSize, dir, idSkin, renderData, sourcePref);
	}

	public void SetImage(Image image, Sprite sprite, int matCol, bool setNativeSize, int dir, int idSkin, RenderData _renderData, SourcePref _pref)
	{
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_006e: Unknown result type (might be due to invalid IL or missing references)
		//IL_007e: Unknown result type (might be due to invalid IL or missing references)
		//IL_009f: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f7: Unknown result type (might be due to invalid IL or missing references)
		//IL_0113: Unknown result type (might be due to invalid IL or missing references)
		//IL_011d: Unknown result type (might be due to invalid IL or missing references)
		//IL_016c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0193: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b9: Unknown result type (might be due to invalid IL or missing references)
		image.sprite = sprite ?? GetSprite(dir, idSkin);
		int num = ((matCol == 0) ? 104025 : matCol);
		float num2 = 0.02f;
		Color color = new Color(num2 * (float)(num % 262144 / 4096), num2 * (float)(num % 4096 / 64), num2 * (float)(num % 64), (float)(num / 262144) * 0.01f);
		color.a = 1f;
		((Graphic)image).color = color;
		RectTransform val = ((Component)(object)image).Rect();
		val.pivot = _renderData.imagePivot - new Vector2(0.01f * (float)_pref.pivotX, 0.01f * (float)_pref.pivotY);
		float num3 = Mathf.Abs(((Component)image).transform.localScale.x) * (float)((_tiles == null || _tiles.Length == 0 || _tiles[dir % _tiles.Length] >= 0) ? 1 : (-1));
		float y = ((Component)image).transform.localScale.y;
		((Component)image).transform.localScale = new Vector3(num3, y, ((Component)image).transform.localScale.z);
		_pref.Validate();
		if (setNativeSize)
		{
			((Graphic)image).SetNativeSize();
			if (_renderData.imageScale.x != 1f || _renderData.imageScale.y != 1f || _pref.scaleIcon != 0)
			{
				val.sizeDelta = new Vector2(val.sizeDelta.x * (_renderData.imageScale.x + (float)_pref.scaleIcon * 0.01f), val.sizeDelta.y * (_renderData.imageScale.y + (float)_pref.scaleIcon * 0.01f));
			}
		}
	}

	public void SetRenderParam(RenderParam p, SourceMaterial.Row mat, int dir)
	{
		p.tile = GetTile(mat ?? DefaultMaterial, dir);
		p.matColor = GetColorInt(mat ?? DefaultMaterial);
		p.mat = mat ?? DefaultMaterial;
		p.liquidLv = 0;
		p.dir = dir;
		p.cell = null;
	}

	public virtual RenderParam GetRenderParam(SourceMaterial.Row mat, int dir, Point point = null, int bridgeHeight = -1)
	{
		//IL_00a4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a9: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0061: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ab: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c3: Unknown result type (might be due to invalid IL or missing references)
		RenderParam shared = RenderParam.shared;
		shared.tile = GetTile(mat, dir);
		shared.matColor = GetColorInt(mat);
		shared.mat = mat;
		shared.liquidLv = 0;
		shared.dir = dir;
		shared.cell = null;
		Vector3 val;
		if (point == null)
		{
			shared.color = 11010048f;
			val = Core.Instance.scene.camSupport.renderPos;
			if (renderData.multiSize)
			{
				val.y -= 0.8f;
			}
		}
		else
		{
			shared.color = 10485760f;
			_ = Core.Instance.screen.tileMap;
			val = point.Position(bridgeHeight);
		}
		shared.x = val.x;
		shared.y = val.y;
		shared.z = val.z;
		return shared;
	}

	public virtual int GetTile(SourceMaterial.Row mat, int dir = 0)
	{
		return _tiles[dir % _tiles.Length];
	}

	public int GetColorInt(SourceMaterial.Row mat)
	{
		if (useAltColor)
		{
			if (colorMod != 0)
			{
				return BaseTileMap.GetColorInt(ref mat.altColor, colorMod);
			}
			return 104025;
		}
		if (colorMod != 0)
		{
			return BaseTileMap.GetColorInt(ref mat.matColor, colorMod);
		}
		return 104025;
	}
}
