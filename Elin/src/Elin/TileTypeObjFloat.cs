using UnityEngine;

public class TileTypeObjFloat : TileTypeObj
{
	public override bool CanStack => false;

	public override bool IsSkipLowBlock => true;

	public override bool CanBuiltOnBlock => true;

	public override bool UseMountHeight => true;

	public override bool AlwaysShowShadow => true;

	public override void GetMountHeight(ref Vector3 v, Point p, int d, Card target = null)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0013: Unknown result type (might be due to invalid IL or missing references)
		//IL_0022: Unknown result type (might be due to invalid IL or missing references)
		//IL_002f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0034: Unknown result type (might be due to invalid IL or missing references)
		//IL_0039: Unknown result type (might be due to invalid IL or missing references)
		v = p.Position();
		v += EClass.screen.tileMap.altitudeFix * (float)target.altitude;
	}
}
