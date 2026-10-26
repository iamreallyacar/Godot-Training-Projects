using UnityEngine;

public class TileTypeVine : TileTypeObj
{
	public override bool CanStack => true;

	public override bool IsBlockMount => true;

	public override bool UseMountHeight => true;

	public override bool UseHangZFix => true;

	public override int GetDesiredDir(Point p, int d)
	{
		if (p.cell.Back.HasFullBlockOrWallOrFence)
		{
			return 0;
		}
		if (p.cell.Left.HasFullBlockOrWallOrFence)
		{
			return 1;
		}
		if (p.cell.Front.HasFullBlockOrWallOrFence)
		{
			return 2;
		}
		if (p.cell.Right.HasFullBlockOrWallOrFence)
		{
			return 3;
		}
		return -1;
	}

	public override void GetMountHeight(ref Vector3 v, Point p, int d, Card target = null)
	{
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		//IL_0026: Unknown result type (might be due to invalid IL or missing references)
		//IL_0028: Unknown result type (might be due to invalid IL or missing references)
		//IL_0034: Unknown result type (might be due to invalid IL or missing references)
		//IL_0055: Unknown result type (might be due to invalid IL or missing references)
		//IL_0062: Unknown result type (might be due to invalid IL or missing references)
		//IL_0071: Unknown result type (might be due to invalid IL or missing references)
		//IL_007e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0083: Unknown result type (might be due to invalid IL or missing references)
		//IL_0088: Unknown result type (might be due to invalid IL or missing references)
		Point.shared2.Set(p.x, p.z);
		Vector3 val = Point.shared2.Position();
		v.x = val.x;
		v.y = val.y + Point.shared2.sourceBlock.tileType.MountHeight;
		v.z = val.z;
		v += EClass.screen.tileMap.altitudeFix * (float)target.altitude;
		if (target != null)
		{
			v.z += target.Pref.z;
		}
	}
}
