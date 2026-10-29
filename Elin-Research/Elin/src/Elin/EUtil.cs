using UnityEngine;

public class EUtil : EMono
{
	public void AddLayer(string s)
	{
		if (Object.op_Implicit((Object)(object)EMono.ui.contextMenu.currentMenu))
		{
			EMono.ui.contextMenu.currentMenu.Hide();
		}
		EMono.ui.AddLayer(s);
	}

	public void ExitGame()
	{
		if (Object.op_Implicit((Object)(object)EMono.ui.contextMenu.currentMenu))
		{
			EMono.ui.contextMenu.currentMenu.Hide();
		}
		EMono.game.Quit();
	}

	public void DestroyGameObject()
	{
		Object.Destroy((Object)(object)((Component)this).gameObject);
	}
}
