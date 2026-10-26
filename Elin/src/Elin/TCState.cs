using UnityEngine;

public class TCState : TC
{
	public SpriteRenderer sr;

	public MultiSprite sprites;

	private int index;

	public override Vector3 FixPos
	{
		get
		{
			//IL_0005: Unknown result type (might be due to invalid IL or missing references)
			return TC._setting.statePos;
		}
	}

	public void SetSprite(MultiSprite _sprites)
	{
		if (sprites != _sprites)
		{
			((MonoBehaviour)this).CancelInvoke();
			sprites = _sprites;
			sr.sprite = sprites.frames[0];
			if (sprites.frames.Length > 1)
			{
				index = 0;
				((MonoBehaviour)this).InvokeRepeating("UpdateFrame", sprites.interval, sprites.interval);
			}
		}
	}

	private void OnDisable()
	{
		((MonoBehaviour)this).CancelInvoke();
		sprites = null;
	}

	public void UpdateFrame()
	{
		index++;
		if (index >= sprites.frames.Length)
		{
			index = 0;
		}
		sr.sprite = sprites.frames[index];
	}
}
