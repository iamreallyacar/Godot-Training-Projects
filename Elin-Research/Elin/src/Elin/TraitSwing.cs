using System;
using DG.Tweening;

public class TraitSwing : Trait
{
	public bool swinging;

	private Tween tween;

	public override TileMode tileMode
	{
		get
		{
			if (!UseAltTiles)
			{
				return TileMode.Default;
			}
			return TileMode.DefaultNoAnime;
		}
	}

	public override bool UseAltTiles => !swinging;

	public override void OnStepped(Chara c)
	{
		owner.isOn = true;
		swinging = false;
	}

	public override void OnSteppedOut(Chara c)
	{
		//IL_007b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0085: Expected Obj, but got Unknown
		//IL_008c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0096: Expected Obj, but got Unknown
		bool isOn = owner.isOn;
		owner.isOn = owner.pos.HasChara;
		if (isOn && !owner.isOn)
		{
			if (tween != null)
			{
				TweenExtensions.Kill(tween, false);
			}
			swinging = true;
			owner.PlaySound("swing");
			tween = (Tween)(object)TweenSettingsExtensions.OnKill<Tweener>(TweenSettingsExtensions.OnComplete<Tweener>(TweenUtil.Tween(5f, (Action)null, (Action)null), (TweenCallback)(() =>
			{
				swinging = false;
			})), (TweenCallback)(() =>
			{
				swinging = false;
			}));
		}
	}
}
