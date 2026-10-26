using UnityEngine;

public class AM_Cinema : AM_BaseTileSelect
{
	public SceneProfile profile;

	public Point destPos;

	public Point center = new Point();

	public override bool IsBuildMode => true;

	public override BaseTileSelector.SelectType selectType => BaseTileSelector.SelectType.None;

	public override bool ShowActionHint => false;

	public override bool ShowMouseoverTarget => false;

	public override bool enableMouseInfo => false;

	public override bool ShowMaskedThings => false;

	public CinemaConfig conf => EClass.player.cinemaConfig;

	public override void OnActivate()
	{
		if (!Object.op_Implicit((Object)(object)profile))
		{
			profile = SceneProfile.Load("cinema");
		}
		EClass.ui.widgets.Activate("ArtTool");
		destPos = null;
	}

	public override void OnDeactivate()
	{
		EClass.ui.widgets.DeactivateWidget("ArtTool");
		EClass.scene.camSupport.grading.cinemaBrightness = 0f;
		EClass.core.config.ApplyGrading();
	}

	public override void OnUpdateInput()
	{
		//IL_0057: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0061: Unknown result type (might be due to invalid IL or missing references)
		//IL_0157: Unknown result type (might be due to invalid IL or missing references)
		//IL_0167: Unknown result type (might be due to invalid IL or missing references)
		//IL_016c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0171: Unknown result type (might be due to invalid IL or missing references)
		//IL_0174: Unknown result type (might be due to invalid IL or missing references)
		//IL_0179: Unknown result type (might be due to invalid IL or missing references)
		//IL_0180: Unknown result type (might be due to invalid IL or missing references)
		//IL_0185: Unknown result type (might be due to invalid IL or missing references)
		//IL_018b: Unknown result type (might be due to invalid IL or missing references)
		//IL_019c: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a6: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ab: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b0: Unknown result type (might be due to invalid IL or missing references)
		if (EInput.leftMouse.clicked && !EClass.ui.isPointerOverUI)
		{
			SE.ClickGeneral();
			EClass.ui.ToggleCanvas();
		}
		if (EInput.rightMouse.down || conf.speed == 0)
		{
			destPos = null;
			return;
		}
		Vector3Int val = ((GridLayout)EClass.screen.grid).WorldToCell(EClass.screen.position);
		center.Set(-val.y, val.x - 1);
		center.Clamp();
		if (destPos == null || destPos.Distance(center) <= 2)
		{
			destPos = new Point();
			for (int i = 0; i < 10000; i++)
			{
				destPos.x = EClass._map.bounds.x + EClass.rnd(EClass._map.bounds.Width);
				destPos.z = EClass._map.bounds.z + EClass.rnd(EClass._map.bounds.Height);
				if (center.Distance(destPos) > EClass._map.bounds.Width)
				{
					break;
				}
			}
		}
		Vector3 val2 = destPos.PositionCenter() - center.PositionCenter();
		Vector3 normalized = val2.normalized;
		BaseGameScreen baseGameScreen = EClass.screen;
		baseGameScreen.position += normalized * Core.delta * (float)conf.speed * 0.5f;
	}
}
