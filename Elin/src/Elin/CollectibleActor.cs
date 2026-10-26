using System;
using UnityEngine;

public class CollectibleActor : EMono
{
	public Hoard.Item item;

	public RigidUpdate[] updates;

	[NonSerialized]
	public float shadowY;

	[NonSerialized]
	public int shadow;

	[NonSerialized]
	public bool paired;

	[NonSerialized]
	public bool active = true;

	[NonSerialized]
	public bool hasSound;

	[NonSerialized]
	public Rigidbody2D rb;

	private void OnCollisionEnter2D(Collision2D collision)
	{
		//IL_004a: Unknown result type (might be due to invalid IL or missing references)
		//IL_004f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0064: Unknown result type (might be due to invalid IL or missing references)
		//IL_0090: Unknown result type (might be due to invalid IL or missing references)
		//IL_0095: Unknown result type (might be due to invalid IL or missing references)
		Hoard hoard = EMono.player.hoard;
		hoard.score++;
		if (hoard.score > hoard.hiScore)
		{
			hoard.hiScore = hoard.score;
		}
		if (hasSound && hoard.maxSounds != 0)
		{
			Vector2 velocity = rb.velocity;
			if (velocity.magnitude > 0.8f && rb.position.y < 3f)
			{
				EMono.Sound.Play(item.Source.sound, Vector2.op_Implicit(rb.position), 0.01f * (float)hoard.volume);
			}
		}
	}

	public void PlaySound(string id = null)
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_0039: Unknown result type (might be due to invalid IL or missing references)
		//IL_003e: Unknown result type (might be due to invalid IL or missing references)
		if (!(rb.position.y < 10f))
		{
			EMono.Sound.Play(id.IsEmpty(item.Source.sound), Vector2.op_Implicit(rb.position), 0.01f * (float)EMono.player.hoard.volume);
		}
	}

	public void Deactivate()
	{
		((Component)this).gameObject.SetActive(false);
		active = false;
		RigidUpdate[] array = updates;
		for (int i = 0; i < array.Length; i++)
		{
			array[i].active = false;
		}
	}
}
