using DG.Tweening;
using UnityEngine;

public class DramaPropOnev : DramaProp
{
	public Material mat;

	public override void OnEnter()
	{
		TweenSettingsExtensions.From(DOTweenModuleSprite.DOFade(sr, 1f, 2f), 0f, true, false);
		TweenSettingsExtensions.From(ShortcutExtensions.DOFade(mat, 1f, 2f), 0f, true, false);
	}

	public override void OnLeave()
	{
		DOTweenModuleSprite.DOFade(sr, 0f, 2f);
		ShortcutExtensions.DOFade(mat, 0f, 2f);
	}
}
