public class RenderDataChara : RenderDataCard
{
	public override string prefabName => "CharaActor";

	private void OnValidate()
	{
		//IL_0002: Unknown result type (might be due to invalid IL or missing references)
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		_offset = offset;
	}
}
