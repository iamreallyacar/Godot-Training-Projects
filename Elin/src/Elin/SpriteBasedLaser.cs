using System;
using DG.Tweening;
using DG.Tweening.Core;
using UnityEngine;

public class SpriteBasedLaser : MonoBehaviour
{
	public delegate void LaserHitTriggerHandler(RaycastHit2D hitInfo);

	public Material mat;

	public Vector3 dest;

	public Vector3 fixTip;

	public Vector3 dest2;

	public Vector3 fix;

	public Vector3 fix2;

	public float arcNum;

	public float arcNum2;

	public DOTweenAnimation[] anime;

	public LineRenderer laserLineRendererArc;

	public int laserArcSegments = 20;

	public RandomPositionMover laserOscillationPositionerScript;

	public bool oscillateLaser;

	public float maxLaserLength = 20f;

	public float oscillationSpeed = 1f;

	public GameObject targetGo;

	public ParticleSystem hitSparkParticleSystem;

	public float laserArcMax;

	public float maxLaserRaycastDistance;

	public bool laserRotationEnabled;

	public bool lerpLaserRotation;

	public float turningRate = 3f;

	public float collisionTriggerInterval = 0.25f;

	public LayerMask mask;

	public bool useArc;

	public float oscillationThreshold = 0.2f;

	private GameObject gameObjectCached;

	private float laserAngle;

	private float lerpYValue;

	private float startLaserLength;

	public Transform trail;

	public GameObject startGoPiece;

	public GameObject middleGoPiece;

	public GameObject endGoPiece;

	private float startSpriteWidth;

	private bool waitingForTriggerTime;

	private EmissionModule hitSparkEmission;

	public event LaserHitTriggerHandler OnLaserHitTriggered;

	public void Play(Vector3 to)
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0016: Unknown result type (might be due to invalid IL or missing references)
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		//IL_0026: Unknown result type (might be due to invalid IL or missing references)
		//IL_002c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_004a: Unknown result type (might be due to invalid IL or missing references)
		//IL_004f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0054: Unknown result type (might be due to invalid IL or missing references)
		//IL_0056: Unknown result type (might be due to invalid IL or missing references)
		//IL_0057: Unknown result type (might be due to invalid IL or missing references)
		//IL_005d: Unknown result type (might be due to invalid IL or missing references)
		//IL_005e: Unknown result type (might be due to invalid IL or missing references)
		//IL_006a: Unknown result type (might be due to invalid IL or missing references)
		//IL_006f: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e7: Unknown result type (might be due to invalid IL or missing references)
		//IL_0102: Unknown result type (might be due to invalid IL or missing references)
		//IL_011d: Unknown result type (might be due to invalid IL or missing references)
		((Component)this).transform.position = ((Component)this).transform.position.SetZ(0f);
		dest2 = (dest = to.SetZ(0f) + fix + new Vector3(0.2f, 0.2f, 0f).Random());
		hitSparkEmission = hitSparkParticleSystem.emission;
		gameObjectCached = ((Component)this).gameObject;
		if ((Object)(object)laserLineRendererArc != (Object)null)
		{
			laserLineRendererArc.SetVertexCount(laserArcSegments);
		}
		startLaserLength = maxLaserLength;
		if ((Object)(object)laserOscillationPositionerScript != (Object)null)
		{
			laserOscillationPositionerScript.radius = oscillationThreshold;
		}
		Update();
		Update();
		trail.localScale = middleGoPiece.transform.localScale;
		trail.rotation = middleGoPiece.transform.rotation;
		trail.position = middleGoPiece.transform.position;
		DOTweenAnimation[] array = anime;
		for (int i = 0; i < array.Length; i++)
		{
			((ABSAnimationComponent)array[i]).DOPlay();
		}
	}

	private void OscillateLaserParts(float currentLaserDistance)
	{
		//IL_001b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0132: Unknown result type (might be due to invalid IL or missing references)
		//IL_0142: Unknown result type (might be due to invalid IL or missing references)
		//IL_0143: Unknown result type (might be due to invalid IL or missing references)
		//IL_007a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0094: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ae: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bb: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cd: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f3: Unknown result type (might be due to invalid IL or missing references)
		//IL_0103: Unknown result type (might be due to invalid IL or missing references)
		//IL_0104: Unknown result type (might be due to invalid IL or missing references)
		if (!((Object)(object)laserOscillationPositionerScript == (Object)null))
		{
			lerpYValue = Mathf.Lerp(middleGoPiece.transform.localPosition.y, laserOscillationPositionerScript.randomPointInCircle.y, Time.deltaTime * oscillationSpeed);
			if ((Object)(object)startGoPiece != (Object)null && (Object)(object)middleGoPiece != (Object)null)
			{
				Vector2 val = new Vector2(startGoPiece.transform.localPosition.x, laserOscillationPositionerScript.randomPointInCircle.y);
				Vector2 val2 = Vector2.Lerp(Vector2.op_Implicit(startGoPiece.transform.localPosition), val, Time.deltaTime * oscillationSpeed);
				startGoPiece.transform.localPosition = Vector2.op_Implicit(val2);
				Vector2 val3 = new Vector2(currentLaserDistance / 2f + startSpriteWidth / 4f, lerpYValue);
				middleGoPiece.transform.localPosition = Vector2.op_Implicit(val3);
			}
			if ((Object)(object)endGoPiece != (Object)null)
			{
				Vector2 val4 = new Vector2(currentLaserDistance + startSpriteWidth / 2f, lerpYValue);
				endGoPiece.transform.localPosition = Vector2.op_Implicit(val4);
			}
		}
	}

	private void SetLaserArcVertices(float distancePoint, bool useHitPoint)
	{
		//IL_0077: Unknown result type (might be due to invalid IL or missing references)
		//IL_00af: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b0: Unknown result type (might be due to invalid IL or missing references)
		//IL_0097: Unknown result type (might be due to invalid IL or missing references)
		//IL_009c: Unknown result type (might be due to invalid IL or missing references)
		for (int i = 1; i < laserArcSegments; i++)
		{
			float num = Mathf.Clamp(Mathf.Sin((float)i + Time.time * Random.Range(0.5f, 1.3f)), 0f - laserArcMax + Random.RandomRange(0f, laserArcMax * 0.5f), laserArcMax + Random.RandomRange(0f, laserArcMax * 0.5f));
			Vector2 val = new Vector2((float)i * 1.2f * arcNum2, num);
			if (useHitPoint && i == laserArcSegments - 1)
			{
				laserLineRendererArc.SetPosition(i, Vector2.op_Implicit(new Vector2(distancePoint, 0f)));
			}
			else
			{
				laserLineRendererArc.SetPosition(i, Vector2.op_Implicit(val));
			}
		}
	}

	private void Update()
	{
		//IL_003a: Unknown result type (might be due to invalid IL or missing references)
		//IL_004f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0059: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ff: Unknown result type (might be due to invalid IL or missing references)
		//IL_0104: Unknown result type (might be due to invalid IL or missing references)
		//IL_01d8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01dd: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ed: Unknown result type (might be due to invalid IL or missing references)
		//IL_011a: Unknown result type (might be due to invalid IL or missing references)
		//IL_012a: Unknown result type (might be due to invalid IL or missing references)
		//IL_012f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0134: Unknown result type (might be due to invalid IL or missing references)
		//IL_0136: Unknown result type (might be due to invalid IL or missing references)
		//IL_013c: Unknown result type (might be due to invalid IL or missing references)
		//IL_022f: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c7: Unknown result type (might be due to invalid IL or missing references)
		//IL_01cc: Unknown result type (might be due to invalid IL or missing references)
		//IL_018c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0198: Unknown result type (might be due to invalid IL or missing references)
		//IL_019d: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ae: Unknown result type (might be due to invalid IL or missing references)
		if (!((Object)(object)gameObjectCached != (Object)null))
		{
			return;
		}
		middleGoPiece.transform.localScale = new Vector3(maxLaserLength - startSpriteWidth + 0.2f, middleGoPiece.transform.localScale.y, middleGoPiece.transform.localScale.z);
		if (oscillateLaser)
		{
			OscillateLaserParts(maxLaserLength);
		}
		else
		{
			if ((Object)(object)middleGoPiece != (Object)null)
			{
				middleGoPiece.transform.localPosition = Vector2.op_Implicit(new Vector2(maxLaserLength / 2f + startSpriteWidth / 4f, lerpYValue));
			}
			if ((Object)(object)endGoPiece != (Object)null)
			{
				endGoPiece.transform.localPosition = new Vector3(maxLaserLength + startSpriteWidth / 2f, 0f, 0f) + fixTip;
			}
		}
		if (laserRotationEnabled)
		{
			Vector3 val = dest2 - gameObjectCached.transform.position;
			laserAngle = Mathf.Atan2(val.y, val.x);
			if (laserAngle < 0f)
			{
				laserAngle = (float)Math.PI * 2f + laserAngle;
			}
			float num = laserAngle * 57.29578f;
			if (lerpLaserRotation)
			{
				((Component)this).transform.rotation = Quaternion.Slerp(((Component)this).transform.rotation, Quaternion.AngleAxis(num, ((Component)this).transform.forward), Time.deltaTime * turningRate);
			}
			else
			{
				((Component)this).transform.rotation = Quaternion.AngleAxis(num, ((Component)this).transform.forward);
			}
		}
		maxLaserLength = Vector2.Distance(Vector2.op_Implicit(dest), Vector2.op_Implicit(((Component)this).transform.position)) + startSpriteWidth / 4f + fix2.x;
		if ((Object)(object)hitSparkParticleSystem != (Object)null)
		{
			((Component)hitSparkParticleSystem).transform.position = dest;
			hitSparkEmission.enabled = true;
		}
		if (useArc)
		{
			if (!((Renderer)laserLineRendererArc).enabled)
			{
				((Renderer)laserLineRendererArc).enabled = true;
			}
			SetLaserArcVertices(maxLaserLength, useHitPoint: true);
			SetLaserArcSegmentLength();
		}
		else if (((Renderer)laserLineRendererArc).enabled)
		{
			((Renderer)laserLineRendererArc).enabled = false;
		}
	}

	private void SetLaserArcSegmentLength()
	{
		int vertexCount = Mathf.Abs((int)maxLaserLength) * (int)arcNum;
		laserLineRendererArc.SetVertexCount(vertexCount);
		laserArcSegments = vertexCount;
	}
}
