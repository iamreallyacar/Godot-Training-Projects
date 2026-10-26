using Newtonsoft.Json;
using Newtonsoft.Json.Serialization;
using UnityEngine;

public class CustomGunEffectData : GameSetting.EffectData
{
	public static readonly JsonSerializerSettings JsonSettings = new JsonSerializerSettings
	{
		NullValueHandling = (NullValueHandling)1,
		ContractResolver = (IContractResolver)new WritablePropertiesOnlyResolver()
	};

	public CustomGunEffectData()
	{
		//IL_002a: Unknown result type (might be due to invalid IL or missing references)
		//IL_002f: Unknown result type (might be due to invalid IL or missing references)
		num = 1;
		delay = 0.1f;
		eject = true;
		firePos = new Vector2(0.23f, 0.04f);
		idSprite = "ranged_gun";
		idSoundEject = "bullet_drop";
	}

	public void ResolveSprite()
	{
		if (!idSprite.IsEmpty())
		{
			string spritePath = idSprite;
			string name = idSprite;
			sprite = ModUtil.LoadSprite(spritePath, null, name) ?? Resources.Load<Sprite>("Media/Effect/General/" + idSprite) ?? Resources.Load<Sprite>(idSprite) ?? Resources.Load<Sprite>("Media/Effect/General/ranged_gun");
		}
	}

	static CustomGunEffectData()
	{
		//IL_0000: Unknown result type (might be due to invalid IL or missing references)
		//IL_0005: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_000d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0017: Expected Obj, but got Unknown
		//IL_001c: Expected Obj, but got Unknown
	}
}
