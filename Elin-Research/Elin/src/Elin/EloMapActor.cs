using System.Collections.Generic;
using CreativeSpore.SuperTilemapEditor;
using UnityEngine;

public class EloMapActor : EMono
{
	public EloMap elomap;

	public Transform transMap;

	public Transform transLight;

	public Transform moldLight;

	public Tileset tileset;

	public EloMapTileSelector selector;

	public List<EloMapLight> lights = new List<EloMapLight>();

	public bool IsActive => ((Component)this).gameObject.activeSelf;

	private void Awake()
	{
		((Component)(object)this).SetActive(enable: false);
	}

	public void Initialize(EloMap _elomap)
	{
		//IL_0111: Unknown result type (might be due to invalid IL or missing references)
		elomap = _elomap;
		if (!Object.op_Implicit((Object)(object)transMap))
		{
			transMap = Util.Instantiate<Transform>(elomap.idMap, (Component)null);
			transLight = Object.Instantiate<Transform>(moldLight);
			lights.Clear();
			((Component)(object)transMap).SetActive(enable: false);
			((Component)(object)transLight).SetActive(enable: false);
			EMono.scene.screenElona.SetUnitSize();
		}
		if (!elomap.initialized)
		{
			elomap.Init(this);
		}
		STETilemap fogmap = elomap.fogmap;
		transMap.position = new Vector3((float)(-fogmap.MinGridX) * EMono.scene.screenElona.tileAlign.x + EMono.scene.screenElona.actorPos.x, (float)(-fogmap.MinGridY) * EMono.scene.screenElona.tileAlign.y + EMono.scene.screenElona.actorPos.y, EMono.scene.screenElona.actorPos.z);
	}

	public void OnActivate()
	{
		//IL_0044: Unknown result type (might be due to invalid IL or missing references)
		((Component)(object)transLight).SetActive(enable: true);
		foreach (EloMapLight light in lights)
		{
			((Component)light.sr).transform.position = TilemapUtils.GetGridWorldPos(elomap.fogmap, light.gx, light.gy);
		}
		OnChangeHour();
		elomap.objmap.UpdateMesh();
	}

	public void OnDeactivate()
	{
		if (Object.op_Implicit((Object)(object)transMap))
		{
			((Component)(object)transMap).SetActive(enable: false);
		}
		if (Object.op_Implicit((Object)(object)transLight))
		{
			((Component)(object)transLight).SetActive(enable: false);
		}
	}

	public void OnChangeHour()
	{
		//IL_0000: Unknown result type (might be due to invalid IL or missing references)
		//IL_0005: Unknown result type (might be due to invalid IL or missing references)
		//IL_0032: Unknown result type (might be due to invalid IL or missing references)
		//IL_0038: Unknown result type (might be due to invalid IL or missing references)
		//IL_005e: Unknown result type (might be due to invalid IL or missing references)
		Color white = Color.white;
		white.a = EMono.scene.profile.light.orbitAlphaCurve.Evaluate(EMono.scene.timeRatio);
		white.a *= white.a;
		foreach (EloMapLight light in lights)
		{
			light.sr.color = white;
		}
	}

	public EloMap GetEloMap()
	{
		Initialize(EMono.world.region.elomap);
		return elomap;
	}

	public void OnKillGame()
	{
		((Component)(object)this).SetActive(enable: false);
		if (Object.op_Implicit((Object)(object)transMap))
		{
			((Component)(object)transLight).SetActive(enable: false);
			((Component)(object)transMap).SetActive(enable: false);
		}
		if (Object.op_Implicit((Object)(object)transMap))
		{
			Object.DestroyImmediate((Object)(object)((Component)transMap).gameObject);
			Object.DestroyImmediate((Object)(object)((Component)transLight).gameObject);
			lights.Clear();
		}
	}
}
