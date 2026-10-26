using System;
using UnityEngine;

public class MissileHomingEffect : MonoBehaviour
{
	[Header("Orbit")]
	[SerializeField]
	private float orbitRadiusMin = 2f;

	[SerializeField]
	private float orbitRadiusMax = 4f;

	[SerializeField]
	private float orbitAngleMin = 220f;

	[SerializeField]
	private float orbitAngleMax = 340f;

	[Header("Timing")]
	[SerializeField]
	private float launchDelayMin;

	[SerializeField]
	private float launchDelayMax = 0.25f;

	[SerializeField]
	private bool useFixedDuration = true;

	[SerializeField]
	private float fixedDurationMin = 0.65f;

	[SerializeField]
	private float fixedDurationMax = 0.95f;

	[SerializeField]
	private float speed = 10f;

	[Header("Rotation")]
	[SerializeField]
	private bool rotateToDirection = true;

	[SerializeField]
	private float rotationOffset;

	private SpriteRenderer spriteRenderer;

	private bool launched;

	private bool startedMoving;

	private float delayElapsed;

	private float launchDelay;

	private float elapsed;

	private float travelDuration;

	private float launchZ;

	private Vector2 startPosition;

	private Vector2 targetPosition;

	private float startRadius;

	private float peakRadius;

	private float startAngle;

	private float totalAngle;

	private float turnSign;

	public bool IsFlying => launched;

	private void Awake()
	{
		spriteRenderer = ((Component)this).GetComponent<SpriteRenderer>();
	}

	public void Launch(Vector2 from, Vector2 to)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0022: Unknown result type (might be due to invalid IL or missing references)
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0039: Unknown result type (might be due to invalid IL or missing references)
		//IL_003a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0040: Unknown result type (might be due to invalid IL or missing references)
		//IL_0041: Unknown result type (might be due to invalid IL or missing references)
		//IL_00aa: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ab: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ac: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ef: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e7: Unknown result type (might be due to invalid IL or missing references)
		launchZ = ((Component)this).transform.position.z;
		((Component)this).transform.position = new Vector3(from.x, from.y, launchZ);
		startPosition = from;
		targetPosition = to;
		delayElapsed = 0f;
		elapsed = 0f;
		startedMoving = false;
		launched = true;
		launchDelay = Random.Range(launchDelayMin, launchDelayMax);
		if ((Object)(object)spriteRenderer != (Object)null)
		{
			((Renderer)spriteRenderer).enabled = launchDelay <= 0f;
		}
		Vector2 val = from - to;
		startRadius = val.magnitude;
		if (startRadius < 0.001f)
		{
			startRadius = 0.001f;
			val = Vector2.right * startRadius;
		}
		startAngle = Mathf.Atan2(val.y, val.x);
		float num = Random.Range(orbitAngleMin, orbitAngleMax);
		totalAngle = Mathf.Max(180f, Mathf.Abs(num)) * ((float)Math.PI / 180f);
		turnSign = ((Random.value < 0.5f) ? (-1f) : 1f);
		float num2 = Random.Range(orbitRadiusMin, orbitRadiusMax);
		peakRadius = Mathf.Max(num2, startRadius * 0.75f);
		if (useFixedDuration)
		{
			travelDuration = Mathf.Max(0.001f, Random.Range(fixedDurationMin, fixedDurationMax));
		}
		else
		{
			float num3 = EstimatePathLength();
			travelDuration = num3 / Mathf.Max(0.001f, speed);
		}
		if (launchDelay <= 0f)
		{
			StartMoving();
		}
	}

	private void Update()
	{
		//IL_005f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		//IL_006b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0071: Unknown result type (might be due to invalid IL or missing references)
		//IL_007d: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c0: Unknown result type (might be due to invalid IL or missing references)
		if (!launched)
		{
			return;
		}
		if (!startedMoving)
		{
			delayElapsed += Time.deltaTime;
			if (delayElapsed >= launchDelay)
			{
				StartMoving();
			}
			return;
		}
		elapsed += Time.deltaTime;
		float num = Mathf.Clamp01(elapsed / travelDuration);
		Vector2 val = EvaluatePosition(num);
		((Component)this).transform.position = new Vector3(val.x, val.y, launchZ);
		if (rotateToDirection)
		{
			UpdateRotation(num);
		}
		if (num >= 1f)
		{
			((Component)this).transform.position = new Vector3(targetPosition.x, targetPosition.y, launchZ);
			if ((Object)(object)spriteRenderer != (Object)null)
			{
				((Renderer)spriteRenderer).enabled = false;
			}
			launched = false;
			OnArrive();
		}
	}

	private void StartMoving()
	{
		//IL_0034: Unknown result type (might be due to invalid IL or missing references)
		startedMoving = true;
		elapsed = 0f;
		((Component)this).transform.position = new Vector3(startPosition.x, startPosition.y, launchZ);
		if ((Object)(object)spriteRenderer != (Object)null)
		{
			((Renderer)spriteRenderer).enabled = true;
		}
		if (rotateToDirection)
		{
			UpdateRotation(0f);
		}
	}

	private Vector2 EvaluatePosition(float t)
	{
		//IL_002d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		//IL_0038: Unknown result type (might be due to invalid IL or missing references)
		//IL_003a: Unknown result type (might be due to invalid IL or missing references)
		//IL_003f: Unknown result type (might be due to invalid IL or missing references)
		float num = EvaluateRadius(t);
		float num2 = startAngle + totalAngle * turnSign * t;
		Vector2 val = new Vector2(Mathf.Cos(num2), Mathf.Sin(num2));
		return targetPosition + val * num;
	}

	private Vector2 EvaluateDirection(float t)
	{
		//IL_0043: Unknown result type (might be due to invalid IL or missing references)
		//IL_004a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0052: Unknown result type (might be due to invalid IL or missing references)
		//IL_0059: Unknown result type (might be due to invalid IL or missing references)
		//IL_005e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0061: Unknown result type (might be due to invalid IL or missing references)
		//IL_0066: Unknown result type (might be due to invalid IL or missing references)
		//IL_0069: Unknown result type (might be due to invalid IL or missing references)
		//IL_006f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0074: Unknown result type (might be due to invalid IL or missing references)
		float num = EvaluateRadius(t);
		float num2 = EvaluateRadiusDerivative(t);
		float num3 = startAngle + totalAngle * turnSign * t;
		float num4 = totalAngle * turnSign;
		Vector2 val = new Vector2(Mathf.Cos(num3), Mathf.Sin(num3));
		Vector2 val2 = new Vector2(0f - val.y, val.x);
		return val * num2 + val2 * num * num4;
	}

	private float EvaluateRadius(float t)
	{
		float num = 1f - t;
		return num * num * num * startRadius + 3f * num * num * t * peakRadius + 3f * num * t * t * peakRadius;
	}

	private float EvaluateRadiusDerivative(float t)
	{
		float num = 1f - t;
		return 3f * num * num * (peakRadius - startRadius) - 3f * t * t * peakRadius;
	}

	private void UpdateRotation(float t)
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_0017: Unknown result type (might be due to invalid IL or missing references)
		//IL_001d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0047: Unknown result type (might be due to invalid IL or missing references)
		Vector2 val = EvaluateDirection(t);
		if (!(val.sqrMagnitude < 1E-06f))
		{
			float num = Mathf.Atan2(val.y, val.x) * 57.29578f;
			((Component)this).transform.rotation = Quaternion.Euler(0f, 0f, num + rotationOffset);
		}
	}

	private float EstimatePathLength()
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		//IL_001f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0024: Unknown result type (might be due to invalid IL or missing references)
		//IL_0026: Unknown result type (might be due to invalid IL or missing references)
		//IL_0027: Unknown result type (might be due to invalid IL or missing references)
		//IL_002f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0030: Unknown result type (might be due to invalid IL or missing references)
		float num = 0f;
		Vector2 val = EvaluatePosition(0f);
		for (int i = 1; i <= 32; i++)
		{
			Vector2 val2 = EvaluatePosition((float)i / 32f);
			num += Vector2.Distance(val, val2);
			val = val2;
		}
		return num;
	}

	protected virtual void OnArrive()
	{
	}
}
