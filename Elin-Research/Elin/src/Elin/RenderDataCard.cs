using UnityEngine;

public class RenderDataCard : RenderData
{
	public CardActor mold;

	public override CardActor CreateActor()
	{
		if (!Object.op_Implicit((Object)(object)mold) && ((Object)this).name == "pcc")
		{
			mold = Resources.Load<CharaActorPCC>("Scene/Render/Actor/CharaActorPCC");
		}
		if ((Object)(object)mold == (Object)null)
		{
			return null;
		}
		return PoolManager.Spawn<CardActor>(mold, (Component)null);
	}
}
