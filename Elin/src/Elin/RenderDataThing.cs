using System.Collections.Generic;
using UnityEngine;

public class RenderDataThing : RenderDataCard
{
	public List<Sprite> sprites;

	public float frameTime;

	public override string prefabName => "ThingActor";

	private void OnValidate()
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		_offset = offset;
	}
}
