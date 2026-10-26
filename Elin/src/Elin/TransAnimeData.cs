using UnityEngine;

public class TransAnimeData : ScriptableObject
{
	public int frames;

	public int count = 1;

	public float interval;

	public float mtp;

	public float randomMtp;

	public float randomDelay;

	public bool loop;

	public bool generate;

	public bool directional;

	public bool realtimeGenerate;

	public bool randomFlipX;

	public Vector3 offset;

	public Vector3[] vectors;

	public AnimationCurve curveX;

	public AnimationCurve curveY;

	public AnimationCurve curveZ;

	public int TotalFrame => frames * count;

	public void Awake()
	{
		if (generate)
		{
			Generate();
		}
	}

	public void Generate()
	{
		//IL_004e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0054: Unknown result type (might be due to invalid IL or missing references)
		//IL_0059: Unknown result type (might be due to invalid IL or missing references)
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		//IL_0069: Unknown result type (might be due to invalid IL or missing references)
		//IL_007a: Unknown result type (might be due to invalid IL or missing references)
		//IL_007b: Unknown result type (might be due to invalid IL or missing references)
		vectors = new Vector3[TotalFrame];
		for (int i = 0; i < count; i++)
		{
			for (int j = 0; j < frames; j++)
			{
				float num = 1f / (float)frames * (float)j;
				Vector3 val = (new Vector3(curveX.Evaluate(num), curveY.Evaluate(num), curveZ.Evaluate(num)) + offset) * mtp;
				vectors[i * frames + j] = val;
			}
		}
	}

	public Vector3 GetVector(int frame)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		return vectors[frame];
	}

	private void OnValidate()
	{
		if (realtimeGenerate && generate)
		{
			Generate();
		}
	}

	public void SwapXY()
	{
		AnimationCurve val = curveX;
		curveX = curveY;
		curveY = val;
	}
}
