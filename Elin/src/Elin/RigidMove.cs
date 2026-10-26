using UnityEngine;

public class RigidMove : RigidUpdate
{
	public float force;

	private bool flip;

	private float time;

	private Vector3 dir = new Vector3(1f, 0f, 0f);

	public override void OnFixedUpdate()
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_001d: Unknown result type (might be due to invalid IL or missing references)
		//IL_006f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0075: Unknown result type (might be due to invalid IL or missing references)
		//IL_0080: Unknown result type (might be due to invalid IL or missing references)
		//IL_0085: Unknown result type (might be due to invalid IL or missing references)
		//IL_009a: Unknown result type (might be due to invalid IL or missing references)
		//IL_00be: Unknown result type (might be due to invalid IL or missing references)
		if (!(rb.velocity.y > 0.3f) && !(rb.velocity.y < -0.3f))
		{
			time += RigidUpdate.delta;
			dir.x = ((!flip) ? 1 : (-1));
			((Component)rb).transform.position = ((Component)rb).transform.position + dir * force;
			if (((Component)rb).transform.position.x > RigidUpdate.rightX)
			{
				flip = true;
			}
			else if (((Component)rb).transform.position.x < RigidUpdate.leftX)
			{
				flip = false;
			}
		}
	}

	public RigidMove()
	{
		//IL_0010: Unknown result type (might be due to invalid IL or missing references)
		//IL_0015: Unknown result type (might be due to invalid IL or missing references)
	}
}
