using System;
using UnityEngine;
using UnityEngine.UI;

public class UIItemPCCPart : EMono
{
	public ButtonGeneral button;

	public Outline outline;

	[NonSerialized]
	public Sprite[] sprites = new Sprite[16];

	private bool _init;

	public void SetSpriteIndex(int dir, int frame)
	{
		if (_init)
		{
			button.icon.sprite = sprites[dir * 4 + frame];
		}
	}

	public void SetSprites(Texture2D texture)
	{
		//IL_0032: Unknown result type (might be due to invalid IL or missing references)
		//IL_0043: Unknown result type (might be due to invalid IL or missing references)
		//IL_004f: Unknown result type (might be due to invalid IL or missing references)
		int num = ((Texture)texture).width / 4;
		int num2 = ((Texture)texture).height / 4;
		for (int i = 0; i < 4; i++)
		{
			for (int j = 0; j < 4; j++)
			{
				int num3 = j * num;
				int num4 = (3 - i) * num2;
				Rect val = new Rect((float)num3, (float)num4, (float)num, (float)num2);
				sprites[i * 4 + j] = Sprite.Create(texture, val, new Vector2(0.5f, 0.5f), 100f, 0u, (SpriteMeshType)0);
			}
		}
		_init = true;
	}
}
