using UnityEngine;

public class TileTypeWallHang : TileTypeObj
{
	public static bool[] DIRS = new bool[4];

	public override string LangPlaceType => "place_WallMount";

	public override bool CanStack => true;

	public override bool IsBlockMount => true;

	public override bool UseMountHeight => true;

	public override bool UseHangZFix => true;

	public virtual bool NoBackSide => false;

	public override int GetDesiredDir(Point p, int d)
	{
		if (EClass.scene.actionMode != null && EClass.scene.actionMode.IsRoofEditMode())
		{
			return -1;
		}
		Cell cell = p.cell;
		DIRS[0] = cell.Back.sourceBlock.tileType.IsMountBlock && (!cell.Back.sourceBlock.tileType.IsWallOrFence || cell.Back.blockDir != 1);
		DIRS[1] = cell.Left.sourceBlock.tileType.IsMountBlock && (!cell.Left.sourceBlock.tileType.IsWallOrFence || cell.Left.blockDir != 0);
		if (NoBackSide)
		{
			DIRS[2] = false;
			DIRS[3] = false;
		}
		else
		{
			DIRS[2] = cell.Front.sourceBlock.tileType.IsMountBlock && (!cell.Front.sourceBlock.tileType.IsWallOrFence || cell.Front.blockDir != 1);
			DIRS[3] = cell.Right.sourceBlock.tileType.IsMountBlock && (!cell.Right.sourceBlock.tileType.IsWallOrFence || cell.Right.blockDir != 0);
		}
		if (d == -1 || !DIRS[d])
		{
			if (d == -1)
			{
				d = 0;
			}
			for (int i = 0; i < 4; i++)
			{
				if (DIRS[(i + d) % 4])
				{
					return (i + d) % 4;
				}
			}
		}
		if (DIRS[d])
		{
			return d;
		}
		return -1;
	}

	public override void GetMountHeight(ref Vector3 v, Point p, int d, Card target = null)
	{
		//IL_0040: Unknown result type (might be due to invalid IL or missing references)
		//IL_0045: Unknown result type (might be due to invalid IL or missing references)
		//IL_0047: Unknown result type (might be due to invalid IL or missing references)
		//IL_0053: Unknown result type (might be due to invalid IL or missing references)
		//IL_0074: Unknown result type (might be due to invalid IL or missing references)
		//IL_0119: Unknown result type (might be due to invalid IL or missing references)
		//IL_011e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0120: Unknown result type (might be due to invalid IL or missing references)
		//IL_012c: Unknown result type (might be due to invalid IL or missing references)
		//IL_014d: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cf: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d9: Unknown result type (might be due to invalid IL or missing references)
		//IL_008d: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ac: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ee: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f3: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f5: Unknown result type (might be due to invalid IL or missing references)
		//IL_0201: Unknown result type (might be due to invalid IL or missing references)
		//IL_021e: Unknown result type (might be due to invalid IL or missing references)
		//IL_018c: Unknown result type (might be due to invalid IL or missing references)
		//IL_019b: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a8: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ad: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b2: Unknown result type (might be due to invalid IL or missing references)
		//IL_0166: Unknown result type (might be due to invalid IL or missing references)
		//IL_017b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0180: Unknown result type (might be due to invalid IL or missing references)
		//IL_0185: Unknown result type (might be due to invalid IL or missing references)
		//IL_02ca: Unknown result type (might be due to invalid IL or missing references)
		//IL_02cf: Unknown result type (might be due to invalid IL or missing references)
		//IL_02d1: Unknown result type (might be due to invalid IL or missing references)
		//IL_02dd: Unknown result type (might be due to invalid IL or missing references)
		//IL_02fa: Unknown result type (might be due to invalid IL or missing references)
		//IL_025d: Unknown result type (might be due to invalid IL or missing references)
		//IL_026c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0279: Unknown result type (might be due to invalid IL or missing references)
		//IL_027e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0283: Unknown result type (might be due to invalid IL or missing references)
		//IL_0237: Unknown result type (might be due to invalid IL or missing references)
		//IL_024c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0251: Unknown result type (might be due to invalid IL or missing references)
		//IL_0256: Unknown result type (might be due to invalid IL or missing references)
		//IL_0339: Unknown result type (might be due to invalid IL or missing references)
		//IL_0348: Unknown result type (might be due to invalid IL or missing references)
		//IL_0355: Unknown result type (might be due to invalid IL or missing references)
		//IL_035a: Unknown result type (might be due to invalid IL or missing references)
		//IL_035f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0313: Unknown result type (might be due to invalid IL or missing references)
		//IL_0328: Unknown result type (might be due to invalid IL or missing references)
		//IL_032d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0332: Unknown result type (might be due to invalid IL or missing references)
		if (d == 0 && p.z < EClass._map.Size - 1)
		{
			Point.shared2.Set(p.x, p.z + 1);
			Vector3 val = Point.shared2.Position();
			v.x = val.x;
			v.y = val.y + Point.shared2.sourceBlock.tileType.MountHeight;
			v.z = val.z;
			if (Point.shared2.HasWallOrFence)
			{
				v += EClass.screen.tileMap.wallHangFix[0];
			}
			v += EClass.screen.tileMap.altitudeFix * (float)target.altitude;
		}
		else if (d == 1 && p.x > 0)
		{
			Point.shared2.Set(p.x - 1, p.z);
			Vector3 val2 = Point.shared2.Position();
			v.x = val2.x;
			v.y = val2.y + Point.shared2.sourceBlock.tileType.MountHeight;
			v.z = val2.z;
			if (Point.shared2.HasWallOrFence)
			{
				v += EClass.screen.tileMap.wallHangFix[1];
			}
			v += EClass.screen.tileMap.altitudeFix * (float)target.altitude;
		}
		else if (d == 2 && p.z > 0)
		{
			Point.shared2.Set(p.x, p.z - 1);
			Vector3 val3 = p.Position();
			v.x = val3.x;
			v.y = val3.y + p.sourceBlock.tileType.MountHeight;
			v.z = val3.z;
			if (Point.shared2.HasWallOrFence)
			{
				v += EClass.screen.tileMap.wallHangFix[2];
			}
			v += EClass.screen.tileMap.altitudeFix * (float)target.altitude;
		}
		else if (d == 3 && p.x < EClass._map.Size - 1)
		{
			Point.shared2.Set(p.x + 1, p.z);
			Vector3 val4 = p.Position();
			v.x = val4.x;
			v.y = val4.y + p.sourceBlock.tileType.MountHeight;
			v.z = val4.z;
			if (Point.shared2.HasWallOrFence)
			{
				v += EClass.screen.tileMap.wallHangFix[3];
			}
			v += EClass.screen.tileMap.altitudeFix * (float)target.altitude;
		}
		else
		{
			v.y += p.sourceBlock.tileType.MountHeight;
		}
		if (target != null)
		{
			v.z += target.Pref.z;
		}
	}

	protected override HitResult HitTest(Point pos)
	{
		if (GetDesiredDir(pos, -1) == -1)
		{
			return HitResult.Invalid;
		}
		return base.HitTest(pos);
	}
}
