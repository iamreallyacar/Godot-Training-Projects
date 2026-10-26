using UnityEngine;

public class TCSimpleText : EMono
{
	public TextMesh tm;

	public SpriteRenderer sr;

	public int num;

	public static TCSimpleText Spawn()
	{
		return PoolManager.Spawn<TCSimpleText>(EMono.core.refs.tcs.simpleText, (Component)(object)EMono.screen);
	}

	public static TCSimpleText SpawnIcon(Sprite sprite = null)
	{
		TCSimpleText tCSimpleText = PoolManager.Spawn<TCSimpleText>(EMono.core.refs.tcs.simpleTextIcon, (Component)(object)EMono.screen);
		if (Object.op_Implicit((Object)(object)tCSimpleText))
		{
			tCSimpleText.sr.sprite = sprite;
		}
		return tCSimpleText;
	}
}
