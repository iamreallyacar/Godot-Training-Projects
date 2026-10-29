using UnityEngine;

public class CharaActor : CardActor
{
	public new Chara owner;

	public void SetOwnerAsChara()
	{
		owner = base.owner as Chara;
	}

	public override void OnSetOwner()
	{
		SetOwnerAsChara();
		sr.sprite = owner.GetSprite();
		mpb.SetTexture("_MainTex", (Texture)(object)sr.sprite.texture);
		IdleFrame();
	}

	public override void NextFrame()
	{
		RefreshSprite();
	}

	public override void ReloadSprite()
	{
		if (owner != null)
		{
			sr.sprite = owner.GetSprite();
			RefreshSprite();
		}
	}

	public override void RefreshSprite()
	{
		//IL_0014: Unknown result type (might be due to invalid IL or missing references)
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		//IL_005f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0073: Unknown result type (might be due to invalid IL or missing references)
		//IL_0085: Unknown result type (might be due to invalid IL or missing references)
		//IL_0095: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ac: Unknown result type (might be due to invalid IL or missing references)
		Sprite sprite = sr.sprite;
		Texture2D texture = sprite.texture;
		Rect textureRect = sprite.textureRect;
		if (!isPCC)
		{
			sr.flipX = owner.flipX;
		}
		Vector4 val = new Vector4(textureRect.x / (float)((Texture)texture).width, textureRect.min.y / (float)((Texture)texture).height, textureRect.max.x / (float)((Texture)texture).width, textureRect.max.y / (float)((Texture)texture).height);
		mpb.SetVector("_Rect", val);
		MaterialPropertyBlock val2 = mpb;
		Rect rect = sprite.rect;
		val2.SetFloat("_PixelHeight", rect.height);
	}
}
