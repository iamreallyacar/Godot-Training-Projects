using UnityEngine;

public class RenderDataPcc : RenderDataChara
{
	public Vector3 _scale;

	public override string prefabName => "CharaActorPCC";

	private void OnValidate()
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		_offset = offset;
	}
}
