using System;
using System.Collections.Generic;
using System.Threading;
using UnityEngine;
using UnityEngine.UI;

public class UIMapPreview : EMono
{
	public class GenThread : EClass
	{
		public ZoneBlueprint bp;

		public Map map;

		public bool done = true;

		public void Init()
		{
			bp = new ZoneBlueprint();
			bp.Create();
			Reset();
		}

		public void Reset()
		{
			done = false;
		}

		public void Start()
		{
			done = true;
		}
	}

	public Color colorDefault;

	public Color colorWater;

	public Color colorSurround;

	public Color colorEdge;

	public Color colorFog;

	public Color colorSky;

	public Color colorStairs;

	public Color colorVoid;

	public Color colorVoidWorld;

	public Material matMap;

	public RawImage image;

	public UIButton button;

	private Texture texDefault;

	private Texture2D tex;

	private Color[] px;

	private Cell[,] cells;

	[NonSerialized]
	public int Size;

	[NonSerialized]
	public int offsetX;

	[NonSerialized]
	public int offsetZ;

	public FilterMode filter = (FilterMode)1;

	public Map map;

	public bool monoColor;

	public bool createNewMaterial;

	public bool limitBounds;

	public GenThread thread;

	public float voidAlpha;

	public float minColor;

	public float maxColor;

	private void Awake()
	{
		if (Object.op_Implicit((Object)(object)image))
		{
			texDefault = image.texture;
		}
	}

	public void GenerateMap(ZoneBlueprint bp)
	{
		if (thread == null)
		{
			thread = new GenThread();
			thread.Init();
		}
		else
		{
			if (!thread.done)
			{
				return;
			}
			image.texture = texDefault;
			thread.Reset();
		}
		thread.bp.genSetting = bp.genSetting;
		thread.bp.zoneProfile = bp.zoneProfile;
		thread.bp.genSetting.seed = EMono.rnd(20000);
		ThreadPool.QueueUserWorkItem((object a) =>
		{
			thread.Start();
		});
		((MonoBehaviour)this).CancelInvoke();
		((MonoBehaviour)this).InvokeRepeating("CheckThread", 0f, 0.1f);
	}

	public void CheckThread()
	{
		if (thread.done)
		{
			SetMap(thread.bp.map);
			((MonoBehaviour)this).CancelInvoke();
		}
	}

	public void SetMap(Map _map)
	{
		//IL_013f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0144: Unknown result type (might be due to invalid IL or missing references)
		//IL_0146: Unknown result type (might be due to invalid IL or missing references)
		//IL_0150: Unknown result type (might be due to invalid IL or missing references)
		//IL_015c: Expected Obj, but got Unknown
		map = _map;
		if (_map == null)
		{
			image.texture = texDefault;
			return;
		}
		cells = map.cells;
		ref int size = ref Size;
		int num;
		if (limitBounds)
		{
			num = ((map.bounds.Width > map.bounds.Height) ? map.bounds.Width : map.bounds.Height);
		}
		else
		{
			num = map.Size;
		}
		int num2 = (size = num);
		offsetX = ((map.bounds.Width <= map.bounds.Height) ? ((num2 - _map.bounds.Width) / 2) : 0);
		offsetZ = ((map.bounds.Width > map.bounds.Height) ? ((num2 - _map.bounds.Height) / 2) : 0);
		px = new Color[Size * Size];
		if (Object.op_Implicit((Object)(object)tex))
		{
			Object.DestroyImmediate((Object)(object)tex);
		}
		tex = new Texture2D(Size, Size)
		{
			filterMode = filter,
			wrapMode = (TextureWrapMode)1
		};
		for (int i = 0; i < Size * Size; i++)
		{
			px[i].a = voidAlpha;
		}
		tex.SetPixels(px);
		if (limitBounds)
		{
			for (int j = 0; j < map.bounds.Height; j++)
			{
				for (int k = 0; k < map.bounds.Width; k++)
				{
					_RefreshPoint(map.bounds.x + k, map.bounds.z + j, apply: false);
				}
			}
		}
		else
		{
			for (int l = 0; l < Size; l++)
			{
				for (int m = 0; m < Size; m++)
				{
					_RefreshPoint(m, l, apply: false);
				}
			}
		}
		tex.SetPixels(px);
		tex.Apply();
		if (Object.op_Implicit((Object)(object)matMap))
		{
			matMap.SetTexture("_MainTex", (Texture)(object)tex);
		}
		if (Object.op_Implicit((Object)(object)image))
		{
			image.texture = (Texture)(object)tex;
		}
	}

	public void UpdateMap(int x, int z)
	{
		_RefreshPoint(x, z);
		tex.Apply();
	}

	public void UpdateMap(List<Cell> newPoints)
	{
		foreach (Cell newPoint in newPoints)
		{
			_RefreshPoint(newPoint.x, newPoint.z);
		}
		tex.Apply();
	}

	public void _RefreshPoint(int x, int z, bool apply = true)
	{
		//IL_0130: Unknown result type (might be due to invalid IL or missing references)
		//IL_0135: Unknown result type (might be due to invalid IL or missing references)
		//IL_009d: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a2: Unknown result type (might be due to invalid IL or missing references)
		//IL_0150: Unknown result type (might be due to invalid IL or missing references)
		//IL_0155: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c1: Unknown result type (might be due to invalid IL or missing references)
		//IL_016f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0174: Unknown result type (might be due to invalid IL or missing references)
		//IL_00db: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e0: Unknown result type (might be due to invalid IL or missing references)
		//IL_0193: Unknown result type (might be due to invalid IL or missing references)
		//IL_0198: Unknown result type (might be due to invalid IL or missing references)
		//IL_02eb: Unknown result type (might be due to invalid IL or missing references)
		//IL_02f5: Unknown result type (might be due to invalid IL or missing references)
		//IL_02fa: Unknown result type (might be due to invalid IL or missing references)
		//IL_0111: Unknown result type (might be due to invalid IL or missing references)
		//IL_0116: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fa: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ff: Unknown result type (might be due to invalid IL or missing references)
		//IL_0316: Unknown result type (might be due to invalid IL or missing references)
		//IL_0320: Unknown result type (might be due to invalid IL or missing references)
		//IL_0325: Unknown result type (might be due to invalid IL or missing references)
		//IL_037f: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ee: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e6: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f3: Unknown result type (might be due to invalid IL or missing references)
		//IL_0212: Unknown result type (might be due to invalid IL or missing references)
		//IL_0230: Unknown result type (might be due to invalid IL or missing references)
		//IL_020b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0210: Unknown result type (might be due to invalid IL or missing references)
		//IL_024c: Unknown result type (might be due to invalid IL or missing references)
		//IL_026a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0286: Unknown result type (might be due to invalid IL or missing references)
		//IL_02a4: Unknown result type (might be due to invalid IL or missing references)
		//IL_02c7: Unknown result type (might be due to invalid IL or missing references)
		//IL_02c9: Unknown result type (might be due to invalid IL or missing references)
		if (x >= EMono._map.Size || z >= EMono._map.Size)
		{
			return;
		}
		Cell cell = cells[x, z];
		int num = x;
		int num2 = z;
		if (limitBounds)
		{
			num = x - EMono._map.bounds.x + offsetX;
			num2 = z - EMono._map.bounds.z + offsetZ;
		}
		int num3 = num2 * Size + num;
		if (num3 >= px.Length || num3 < 0)
		{
			return;
		}
		if (monoColor)
		{
			if (!cell.isSeen)
			{
				px[num3] = colorSurround;
			}
			else if (cell.isSurrounded)
			{
				px[num3] = colorSurround;
			}
			else if (cell.IsTopWater)
			{
				px[num3] = colorWater;
			}
			else if (cell.HasBlock)
			{
				px[num3] = colorEdge;
			}
			else
			{
				px[num3] = colorDefault;
			}
		}
		else if (!cell.isSeen)
		{
			px[num3] = colorSurround;
		}
		else if (cell.HasZoneStairs())
		{
			px[num3] = colorStairs;
		}
		else if (cell.isSurrounded)
		{
			px[num3] = colorSurround;
		}
		else if (cell.HasBlock)
		{
			px[num3] = cell.matBlock.GetColor();
		}
		else
		{
			SourceMaterial.Row row = ((cell.bridgeHeight != 0) ? cell.matBridge : cell.matFloor);
			if (!Application.isEditor && !EMono._zone.IsRegion && cell.IsSnowTile)
			{
				row = MATERIAL.sourceSnow;
			}
			Color val = (cell.IsSky ? colorSky : row.GetColor());
			if (row.id == 0 && EMono._zone.IsRegion)
			{
				val = colorVoidWorld;
			}
			if (val.r > maxColor)
			{
				val.r = maxColor;
			}
			else if (val.r < minColor)
			{
				val.r = minColor;
			}
			if (val.g > maxColor)
			{
				val.g = maxColor;
			}
			else if (val.g < minColor)
			{
				val.g = minColor;
			}
			if (val.b > maxColor)
			{
				val.b = maxColor;
			}
			else if (val.b < minColor)
			{
				val.b = minColor;
			}
			px[num3] = val;
		}
		if (cell.isSeen)
		{
			if (cell.HasBlock)
			{
				ref Color reference = ref px[num3];
				reference *= 0.4f;
			}
			else if (cell.room != null)
			{
				ref Color reference2 = ref px[num3];
				reference2 *= 0.9f;
			}
		}
		if (!EMono._map.bounds.Contains(x, z))
		{
			px[num3].a = voidAlpha;
		}
		else
		{
			px[num3].a = 1f;
		}
		if (apply)
		{
			tex.SetPixel(num, num2, px[num3]);
		}
	}

	public UIMapPreview()
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
	}
}
