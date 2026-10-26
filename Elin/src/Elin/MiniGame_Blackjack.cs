using BJ;
using UnityEngine;

public class MiniGame_Blackjack : ModMinigame<Blackjack>
{
	public Blackjack prefab;

	public override string id => "Blackjack";

	public override bool CanExit()
	{
		if (!((Object)(object)game == (Object)null))
		{
			return ((Component)game.btnExit).gameObject.activeSelf;
		}
		return true;
	}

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
				prefab = Resources.Load<Blackjack>("BlackJack");
			}
			Debug.Log((object)prefab);
			go = Object.Instantiate<GameObject>(((Component)prefab).gameObject);
			Debug.Log((object)go);
			game = go.GetComponentInChildren<Blackjack>();
		}
		SetAudioMixer(go);
		Blackjack.game = new Game_Blackjack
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
		game.btnExit.SetOnClick(Exit);
		game.Money = balance.lastCoin;
	}

	public override void SlidePosition(float w)
	{
		//IL_0017: Unknown result type (might be due to invalid IL or missing references)
		game.transCanvas.anchoredPosition = new Vector2(w / 2f, 75f);
	}

	public override void OnDeactivate()
	{
		balance.changeCoin = game.Money - balance.lastCoin;
		if (!game.isGameStarted)
		{
			balance.changeCoin += game.chips;
		}
		Kill();
	}
}
