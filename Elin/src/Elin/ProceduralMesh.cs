using System.Collections.Generic;
using UnityEngine;

public class ProceduralMesh : ScriptableObject
{
	public Vector2 tiling = Vector2.one;

	public float UVPadding = 0.02f;

	public Vector3 pos = new Vector3(0f, 0f, -1f);

	public Vector3 offset;

	public Vector3 size = Vector3.one;

	public bool top;

	public bool calculateNormal = true;

	private Mesh mesh;

	private List<int> triangles = new List<int>();

	private List<Vector3> vertices = new List<Vector3>();

	private List<Vector2> uv = new List<Vector2>();

	private int triOffset;

	public Mesh GetMesh()
	{
		if (!Object.op_Implicit((Object)(object)mesh))
		{
			Create();
		}
		return mesh;
	}

	public void Create()
	{
		//IL_0001: Unknown result type (might be due to invalid IL or missing references)
		//IL_000b: Expected Obj, but got Unknown
		//IL_0157: Unknown result type (might be due to invalid IL or missing references)
		//IL_015d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0162: Unknown result type (might be due to invalid IL or missing references)
		//IL_0167: Unknown result type (might be due to invalid IL or missing references)
		//IL_0189: Unknown result type (might be due to invalid IL or missing references)
		//IL_018f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0194: Unknown result type (might be due to invalid IL or missing references)
		//IL_0199: Unknown result type (might be due to invalid IL or missing references)
		//IL_01bb: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c1: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c6: Unknown result type (might be due to invalid IL or missing references)
		//IL_01cb: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e7: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ed: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f2: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f7: Unknown result type (might be due to invalid IL or missing references)
		//IL_0067: Unknown result type (might be due to invalid IL or missing references)
		//IL_006d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0072: Unknown result type (might be due to invalid IL or missing references)
		//IL_0077: Unknown result type (might be due to invalid IL or missing references)
		//IL_009f: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00aa: Unknown result type (might be due to invalid IL or missing references)
		//IL_00af: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00dc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fd: Unknown result type (might be due to invalid IL or missing references)
		//IL_0103: Unknown result type (might be due to invalid IL or missing references)
		//IL_0108: Unknown result type (might be due to invalid IL or missing references)
		//IL_010d: Unknown result type (might be due to invalid IL or missing references)
		mesh = new Mesh();
		triOffset = 0;
		triangles.Clear();
		vertices.Clear();
		uv.Clear();
		if (top)
		{
			vertices.AddRange(new Vector3[4]
			{
				new Vector3(0f, size.y, size.z) + pos,
				new Vector3(size.x, size.y, size.z) + pos,
				new Vector3(size.x, size.y, 0f) + pos,
				new Vector3(0f, size.y, 0f) + pos
			});
			uv.AddRange(GetUVs(0));
			AddTriangles();
		}
		else
		{
			vertices.AddRange(new Vector3[4]
			{
				new Vector3(0f, size.y, 0f) + pos,
				new Vector3(size.x, size.y, 0f) + pos,
				new Vector3(size.x, offset.y, 0f) + pos,
				new Vector3(0f, offset.y, 0f) + pos
			});
			uv.AddRange(GetUVs(0));
			AddTriangles();
		}
		mesh.SetVertices(vertices);
		mesh.SetUVs(0, uv);
		mesh.SetTriangles(triangles, 0);
		if (calculateNormal)
		{
			mesh.RecalculateNormals();
		}
	}

	public void AddTriangles()
	{
		triangles.AddRange(new int[6]
		{
			triOffset,
			1 + triOffset,
			2 + triOffset,
			2 + triOffset,
			3 + triOffset,
			triOffset
		});
		triOffset += 4;
	}

	private Vector2[] GetUVs(int id)
	{
		//IL_002a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0088: Unknown result type (might be due to invalid IL or missing references)
		//IL_008d: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c6: Unknown result type (might be due to invalid IL or missing references)
		//IL_00db: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f7: Unknown result type (might be due to invalid IL or missing references)
		//IL_0101: Unknown result type (might be due to invalid IL or missing references)
		//IL_0106: Unknown result type (might be due to invalid IL or missing references)
		//IL_0130: Unknown result type (might be due to invalid IL or missing references)
		//IL_013a: Unknown result type (might be due to invalid IL or missing references)
		//IL_013f: Unknown result type (might be due to invalid IL or missing references)
		Vector2[] array = new Vector2[4];
		Vector2 val = new Vector2(1f / tiling.x, 1f / tiling.y);
		int num = id % (int)tiling.x;
		int num2 = id / (int)tiling.x;
		float num3 = UVPadding / tiling.x;
		array[0] = new Vector2((float)num / tiling.x + num3, 1f - (float)num2 / tiling.y - num3);
		array[1] = new Vector2((float)num / tiling.x + val.x - num3, 1f - (float)num2 / tiling.y - num3);
		array[2] = new Vector2((float)num / tiling.x + val.x - num3, 1f - ((float)num2 / tiling.y + val.y) + num3);
		array[3] = new Vector2((float)num / tiling.x + num3, 1f - ((float)num2 / tiling.y + val.y) + num3);
		return array;
	}

	public ProceduralMesh()
	{
		//IL_0001: Unknown result type (might be due to invalid IL or missing references)
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_0026: Unknown result type (might be due to invalid IL or missing references)
		//IL_002b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0031: Unknown result type (might be due to invalid IL or missing references)
		//IL_0036: Unknown result type (might be due to invalid IL or missing references)
	}
}
