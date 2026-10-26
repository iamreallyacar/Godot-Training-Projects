using UnityEngine;

public class TraitRoadSign : Trait
{
	public override bool CanBeMasked => true;

	public override void OnRenderTile(Point point, HitResult result, int dir)
	{
		//IL_004f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0054: Unknown result type (might be due to invalid IL or missing references)
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		//IL_006a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0070: Unknown result type (might be due to invalid IL or missing references)
		int num = ((dir == -1) ? owner.dir : dir);
		Cell cell = point.cell;
		Vector3 val = (num switch
		{
			2 => cell.Back, 
			1 => cell.Right, 
			0 => cell.Front, 
			_ => cell.Left, 
		}).GetPoint().Position();
		EClass.screen.guide.passGuideFloor.Add(val.x, val.y, val.z, 10f, 0.3f);
	}
}
