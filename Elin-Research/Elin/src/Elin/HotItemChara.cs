using Newtonsoft.Json;
using UnityEngine;

public class HotItemChara : HotItem
{
	[JsonProperty]
	public int uid;

	public Chara chara => RefChara.Get(uid) ?? EClass.pc;

	public override Color SpriteColor
	{
		get
		{
			//IL_0014: Unknown result type (might be due to invalid IL or missing references)
			return new Color(1f, 1f, 1f, 0.9f);
		}
	}

	public override Vector3 SpriteScale
	{
		get
		{
			//IL_000f: Unknown result type (might be due to invalid IL or missing references)
			return new Vector3(0.8f, 0.8f, 1f);
		}
	}

	public override string Name => chara.Name;

	public override bool UseUIObjMaterial => true;

	public override Sprite GetSprite()
	{
		if (chara != null)
		{
			return chara.GetSprite();
		}
		return base.GetSprite();
	}

	public override bool TrySetAct(ActPlan p)
	{
		return base.TrySetAct(p);
	}
}
