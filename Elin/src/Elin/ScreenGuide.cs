using UnityEngine;

public class ScreenGuide : EMono
{
	public MeshPass passGuideBlock;

	public MeshPass passGuideFloor;

	public MeshPass passArea;

	public MeshPass passBlockMarker;

	public LineRenderer lr;

	public bool isActive = true;

	public void DrawLine(Vector3 from, Vector3 to)
	{
		//IL_0029: Unknown result type (might be due to invalid IL or missing references)
		//IL_0036: Unknown result type (might be due to invalid IL or missing references)
		lr.positionCount = 2;
		from.z = (to.z = -300f);
		lr.SetPosition(0, from);
		lr.SetPosition(1, to);
	}

	public void DrawFloor(Point pos, int tile)
	{
	}

	public void DrawBlock(Point pos, int tile)
	{
	}

	public void OnDrawPass()
	{
	}

	public void OnEndOfFrame()
	{
		lr.positionCount = 0;
	}

	public void DrawWall(Point point, int color, bool useMarkerPass = false, float offsetZ = 0f)
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		//IL_0021: Unknown result type (might be due to invalid IL or missing references)
		//IL_0027: Unknown result type (might be due to invalid IL or missing references)
		//IL_002d: Unknown result type (might be due to invalid IL or missing references)
		int num = -1;
		if (num != -1)
		{
			Vector3 val = point.Position();
			EMono.screen.guide.passGuideFloor.Add(val.x, val.y, val.z - 0.01f);
		}
		SourceBlock.Row sourceBlock = point.sourceBlock;
		RenderParam renderParam = sourceBlock.GetRenderParam(point.matBlock, point.cell.blockDir, point, num);
		renderParam.matColor = color;
		renderParam.z -= 0.01f;
		if (useMarkerPass)
		{
			renderParam.x += sourceBlock.renderData.offset.x;
			renderParam.y += sourceBlock.renderData.offset.y;
			renderParam.z += sourceBlock.renderData.offset.z + offsetZ;
			passBlockMarker.Add(renderParam);
		}
		else
		{
			sourceBlock.renderData.Draw(renderParam);
		}
		if (point.cell.blockDir == 2)
		{
			renderParam.tile *= -1f;
			if (useMarkerPass)
			{
				passBlockMarker.Add(renderParam);
			}
			else
			{
				sourceBlock.renderData.Draw(renderParam);
			}
		}
	}
}
