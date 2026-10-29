using System;
using UnityEngine;

public class RigidExplode : RigidUpdate
{
	public ParticleSystem particle;

	public float force = 20f;

	public float radius = 2.5f;

	public float intervalMin = 5f;

	public float intervalMax = 30f;

	public float massPower = 0.1f;

	public float chance = 0.8f;

	public bool repeat;

	public bool destroy = true;

	public string sound = "explode";

	private float time;

	private float interval = 1f;

	private void Start()
	{
		interval = Random.Range(intervalMin, intervalMax);
	}

	public void Explode()
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_000b: Unknown result type (might be due to invalid IL or missing references)
		//IL_005d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		//IL_0069: Unknown result type (might be due to invalid IL or missing references)
		//IL_003b: Unknown result type (might be due to invalid IL or missing references)
		//IL_003c: Unknown result type (might be due to invalid IL or missing references)
		//IL_007a: Unknown result type (might be due to invalid IL or missing references)
		//IL_007f: Unknown result type (might be due to invalid IL or missing references)
		//IL_009a: Unknown result type (might be due to invalid IL or missing references)
		//IL_009f: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b1: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ca: Unknown result type (might be due to invalid IL or missing references)
		//IL_00fd: Unknown result type (might be due to invalid IL or missing references)
		//IL_0102: Unknown result type (might be due to invalid IL or missing references)
		Vector2 position = rb.position;
		if (Object.op_Implicit((Object)(object)particle))
		{
			ParticleSystem p = Object.Instantiate<ParticleSystem>(particle);
			((Component)p).transform.position = Vector2.op_Implicit(position);
			TweenUtil.Delay(5f, (Action)(() =>
			{
				if (Object.op_Implicit((Object)(object)p) && Object.op_Implicit((Object)(object)((Component)p).gameObject))
				{
					Object.DestroyImmediate((Object)(object)((Component)p).gameObject);
				}
			}));
		}
		RaycastHit2D[] array = Physics2D.CircleCastAll(position, radius, Vector2.op_Implicit(Vector3.forward));
		for (int num = 0; num < array.Length; num++)
		{
			RaycastHit2D val = array[num];
			Rigidbody2D component = ((Component)val.collider).GetComponent<Rigidbody2D>();
			if (Object.op_Implicit((Object)(object)component))
			{
				Vector2 val2 = component.position - position;
				component.AddForce(val2 * force * (1f + component.mass * massPower), (ForceMode2D)1);
			}
		}
		if (!sound.IsEmpty())
		{
			EMono.Sound.Play(sound, Vector2.op_Implicit(rb.position), 1f);
		}
	}

	public override void OnFixedUpdate()
	{
		time += RigidUpdate.delta;
		if (!(time > interval))
		{
			return;
		}
		if (chance >= Random.Range(0f, 1f))
		{
			Explode();
			if (destroy)
			{
				active = false;
				CollectibleActor component = ((Component)this).gameObject.GetComponent<CollectibleActor>();
				if (Object.op_Implicit((Object)(object)component))
				{
					component.Deactivate();
				}
				else
				{
					((Component)this).gameObject.SetActive(false);
				}
				return;
			}
		}
		if (repeat)
		{
			time = 0f;
		}
		else
		{
			active = false;
		}
	}
}
