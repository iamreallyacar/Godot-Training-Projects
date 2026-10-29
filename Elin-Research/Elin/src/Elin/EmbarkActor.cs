using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using UnityEngine;
using UnityStandardAssets.ImageEffects;

public class EmbarkActor : EMono
{
	public Camera cam;

	public TiltShift tiltShift;

	public ScreenGrading grading;

	public SpriteRenderer sr;

	public SpriteRenderer sr2;

	public ParticleSystem ps;

	public float speed;

	public float speedSky;

	public float skyLevel = 1f;

	public float fadeTime;

	public float targetFade = 1f;

	public bool show;

	public bool crystal;

	public bool isDestroying;

	public DOTweenAnimation anim;

	private void Update()
	{
		//IL_0124: Unknown result type (might be due to invalid IL or missing references)
		//IL_0129: Unknown result type (might be due to invalid IL or missing references)
		//IL_014e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0159: Unknown result type (might be due to invalid IL or missing references)
		//IL_015e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0178: Unknown result type (might be due to invalid IL or missing references)
		//IL_017d: Unknown result type (might be due to invalid IL or missing references)
		if (isDestroying)
		{
			return;
		}
		if (!crystal)
		{
			show = !EMono.core.IsGameStarted;
		}
		if (show)
		{
			DOTweenModuleSprite.DOFade(sr, targetFade, fadeTime);
			skyLevel += Core.delta * speedSky;
			if (skyLevel > targetFade)
			{
				skyLevel = targetFade;
			}
			((ABSAnimationComponent)anim).DOPlay();
		}
		else
		{
			if (!crystal)
			{
				DOTweenModuleSprite.DOFade(sr, 0f, fadeTime);
			}
			skyLevel -= Core.delta * speedSky;
			if (skyLevel < 0f)
			{
				skyLevel = 0f;
			}
			((ABSAnimationComponent)anim).DOPause();
		}
		grading.material.SetFloat("_SkyLevel", skyLevel);
		grading.material.SetFloat("_ViewHeight", 20f);
		grading.material.SetVector("_ScreenPos", Vector4.op_Implicit(Vector3.zero));
		grading.material.SetVector("_Position", Vector4.op_Implicit(((Component)cam).transform.position * speed));
		grading.material.SetVector("_Offset", Vector4.op_Implicit(Vector3.zero));
		grading.SetGrading();
	}

	public void Hide()
	{
		//IL_0014: Unknown result type (might be due to invalid IL or missing references)
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
		//IL_0085: Unknown result type (might be due to invalid IL or missing references)
		//IL_008f: Expected Obj, but got Unknown
		isDestroying = true;
		show = false;
		EmissionModule emission = ps.emission;
		emission.enabled = false;
		DOTween.To((DOGetter<float>)(() => tiltShift.blurArea), (DOSetter<float>)((float x) =>
		{
			tiltShift.blurArea = x;
		}), 0f, fadeTime);
		DOTweenModuleSprite.DOFade(sr2, 0f, fadeTime - 0.1f);
		TweenSettingsExtensions.OnComplete<TweenerCore<Color, Color, ColorOptions>>(DOTweenModuleSprite.DOFade(sr, 0f, fadeTime), (TweenCallback)(() =>
		{
			if (crystal)
			{
				Object.Destroy((Object)(object)((Component)this).gameObject);
			}
		}));
	}
}
