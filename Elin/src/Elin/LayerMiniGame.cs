using UnityEngine;

public class LayerMiniGame : ELayer
{
	public static LayerMiniGame Instance;

	public MiniGame mini;

	public MiniGame.Type type;

	public override void OnAfterInit()
	{
		Instance = this;
		ELayer.pc.SetNoGoal();
		EInput.Consume(consumeAxis: true);
		((Component)(object)ELayer.ui.layerFloat).SetActive(enable: false);
		if (Object.op_Implicit((Object)(object)WidgetCurrentTool.Instance))
		{
			((Component)(object)WidgetCurrentTool.Instance).SetActive(enable: false);
		}
		if (Object.op_Implicit((Object)(object)WidgetEquip.Instance))
		{
			((Component)(object)WidgetEquip.Instance).SetActive(enable: false);
		}
		if (Object.op_Implicit((Object)(object)WidgetSideScreen.Instance))
		{
			Canvas val = ((Component)WidgetSideScreen.Instance).gameObject.AddComponent<Canvas>();
			val.overrideSorting = true;
			val.sortingOrder = -1;
		}
	}

	public override void OnUpdateInput()
	{
		if (mini == null && EInput.leftMouse.clicked)
		{
			SE.Click();
			ELayer.pc.stamina.Mod(-10);
			ELayer.player.EndTurn();
			Debug.Log((object)ELayer.ui.IsPauseGame);
			Debug.Log((object)(ELayer.scene.actionMode.ShouldPauseGame + "/" + ELayer.scene.actionMode));
			Debug.Log((object)ELayer.scene.actionMode.gameSpeed);
			Debug.Log((object)ELayer.pc.turn);
			if (ELayer.pc.isDead || ELayer.pc.IsDisabled)
			{
				Close();
			}
		}
	}

	public override bool OnBack()
	{
		if (mini != null && !mini.CanExit())
		{
			SE.BeepSmall();
			return false;
		}
		return base.OnBack();
	}

	public void Run()
	{
		if (mini != null)
		{
			mini.balance.lastCoin = ELayer.pc.GetCurrency("casino_coin");
			mini.balance.changeCoin = 0;
			mini.OnActivate();
		}
	}

	public override void OnKill()
	{
		if (mini != null)
		{
			mini.Deactivate();
		}
		((Component)(object)ELayer.ui.layerFloat).SetActive(enable: true);
		if (Object.op_Implicit((Object)(object)WidgetCurrentTool.Instance))
		{
			((Component)(object)WidgetCurrentTool.Instance).SetActive(enable: true);
		}
		if (Object.op_Implicit((Object)(object)WidgetEquip.Instance))
		{
			((Component)(object)WidgetEquip.Instance).SetActive(enable: true);
		}
		if (Object.op_Implicit((Object)(object)WidgetSideScreen.Instance))
		{
			Object.Destroy((Object)(object)((Component)WidgetSideScreen.Instance).gameObject.GetComponent<Canvas>());
		}
	}
}
