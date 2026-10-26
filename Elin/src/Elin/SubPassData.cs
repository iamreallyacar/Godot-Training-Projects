using System;
using UnityEngine;

[Serializable]
public class SubPassData
{
	public static SubPassData Default;

	public static SubPassData Current;

	public Vector3 offset;

	public Vector3 scale = Vector3.one;

	public Quaternion rotation = Quaternion.identity;

	public bool enable;

	public bool shadow;

	public SubPassData()
	{
		//IL_0001: Unknown result type (might be due to invalid IL or missing references)
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
	}
}
