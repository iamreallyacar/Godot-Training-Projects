using UnityEngine;

public class LiquidProfile : EScriptable
{
	public Color modColor;

	public float transparency;

	public Texture2D surface;

	public Vector4 surfaceAnime;

	public static LiquidProfile Get(string id)
	{
		return Resources.Load<LiquidProfile>("Scene/Profile/Liquid/" + id);
	}

	public static void Apply(string id)
	{
		Get(id).Apply();
	}

	public void Apply(Color? previewColor = null)
	{
		BaseTileMap tileMap = EClass.scene.screenElin.tileMap;
		Set(tileMap.passLiquid.mat);
		Set(tileMap.passFloorWater.mat);
		Set(tileMap.passAutoTileWater.mat);
		void Set(Material mat)
		{
			//IL_004b: Unknown result type (might be due to invalid IL or missing references)
			//IL_005c: Unknown result type (might be due to invalid IL or missing references)
			//IL_0042: Unknown result type (might be due to invalid IL or missing references)
			//IL_003b: Unknown result type (might be due to invalid IL or missing references)
			mat.SetFloat("_Transparency", transparency);
			mat.SetColor("_ModColor", previewColor ?? EClass._map.config.colorLiquid?.Get() ?? modColor);
			mat.SetVector("_SurfaceAnime", surfaceAnime);
			mat.SetTexture("_SurfaceTex", (Texture)(object)surface);
		}
	}

	public void ApplyColor()
	{
		//IL_0010: Unknown result type (might be due to invalid IL or missing references)
		//IL_0015: Unknown result type (might be due to invalid IL or missing references)
		modColor = EClass._map.config.colorLiquid.Get();
	}
}
