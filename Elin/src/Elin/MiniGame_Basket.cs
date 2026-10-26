using UnityEngine;

public class MiniGame_Basket : ModMinigame<Shooter>
{
	public Shooter prefab;

	public override string id => "Basket";

	public override void OnActivate()
	{
		//IL_0073: Unknown result type (might be due to invalid IL or missing references)
		//IL_0078: Unknown result type (might be due to invalid IL or missing references)
		//IL_008a: Unknown result type (might be due to invalid IL or missing references)
		//IL_009c: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ae: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d7: Expected Obj, but got Unknown
		if (!Object.op_Implicit((Object)(object)game))
		{
			if (!Object.op_Implicit((Object)(object)prefab))
			{
				prefab = Resources.Load<Shooter>("Basket");
			}
			Debug.Log((object)prefab);
			go = Object.Instantiate<GameObject>(((Component)prefab).gameObject);
			Debug.Log((object)go);
			game = go.GetComponentInChildren<Shooter>();
		}
		SetAudioMixer(go);
		Shooter.game = new Game_Basket
		{
			Deactivate = Deactivate,
			OnPlay = OnPlay,
			ModChangeCoin = (int a) =>
			{
				balance.changeCoin += a;
			},
			ModLastCoin = (int a) =>
			{
				balance.lastCoin += a;
			},
			LastCoin = () => balance.lastCoin
		};
		((Behaviour)EClass.scene.audioListener).enabled = false;
	}

	public override void SlidePosition(float w)
	{
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		((Component)(object)game.transCanvas).Rect().anchoredPosition = new Vector2(w / 2f, 0f);
	}

	public override void OnDeactivate()
	{
		Kill();
		((Behaviour)EClass.scene.audioListener).enabled = true;
	}
}
