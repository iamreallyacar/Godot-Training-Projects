using UnityEngine;

public class AM_Bird : AM_MiniGame
{
	public override void OnActivate()
	{
		EClass.scene.transFocus = ((Component)EClass.scene.flock._roamers.RandomItem()).transform;
		EClass.screen.SetTargetZoomIndex(2);
		EClass.screen.RefreshTilt();
		((Component)(object)EClass.ui.layerFloat).SetActive(enable: false);
	}

	public override void OnUpdateInput()
	{
		if (EInput.wheel != 0)
		{
			FlockChild component = ((Component)EClass.scene.transFocus).GetComponent<FlockChild>();
			if (EInput.wheel > 0)
			{
				EClass.scene.transFocus = ((Component)EClass.scene.flock._roamers.NextItem(component)).transform;
			}
			else
			{
				EClass.scene.transFocus = ((Component)EClass.scene.flock._roamers.PrevItem(component)).transform;
			}
			EClass.screen.targetZoom = Rand.Range(0.25f, 0.5f);
		}
		if (EInput.rightMouse.down)
		{
			Deactivate();
		}
	}

	public override void OnDeactivate()
	{
		EClass.scene.transFocus = null;
		EClass.screen.RefreshTilt();
		EClass.screen.SetTargetZoomIndex(2);
		((Component)(object)EClass.ui.layerFloat).SetActive(enable: true);
	}
}
