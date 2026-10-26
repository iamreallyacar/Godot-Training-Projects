using System;
using System.Collections.Generic;
using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using UnityEngine;

public class EffectMeteor : Effect
{
	public Animator aniExplosion;

	public Vector3 startPos;

	public SoundData soundExplode;

	public SpriteRenderer sr2;

	public float time;

	public override void OnPlay()
	{
		//IL_001a: Unknown result type (might be due to invalid IL or missing references)
		//IL_001f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0026: Unknown result type (might be due to invalid IL or missing references)
		//IL_002c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0032: Unknown result type (might be due to invalid IL or missing references)
		//IL_0037: Unknown result type (might be due to invalid IL or missing references)
		//IL_0041: Unknown result type (might be due to invalid IL or missing references)
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0050: Unknown result type (might be due to invalid IL or missing references)
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_006e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0097: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a1: Expected Obj, but got Unknown
		((Renderer)sr).enabled = true;
		((Component)(object)aniExplosion).SetActive(enable: false);
		destV = fromV;
		fromV += startPos + startPos.Random() * 0.2f;
		((Component)this).transform.position = fromV;
		moveTween = (Tween)(object)TweenSettingsExtensions.OnComplete<TweenerCore<Vector3, Vector3, VectorOptions>>(TweenSettingsExtensions.SetDelay<TweenerCore<Vector3, Vector3, VectorOptions>>(TweenSettingsExtensions.SetEase<TweenerCore<Vector3, Vector3, VectorOptions>>(ShortcutExtensions.DOMove(((Component)this).transform, destV, time, false), (Ease)1), startDelay), (TweenCallback)(() =>
		{
			//IL_0043: Unknown result type (might be due to invalid IL or missing references)
			((Renderer)sr).enabled = false;
			((Component)(object)aniExplosion).SetActive(enable: true);
			destPos.Animate(AnimeID.Dig, animeBlock: true);
			onComplete?.Invoke();
			EMono.Sound.Play(soundExplode, destV, 1f);
			if (!EMono.core.config.test.disableShake2)
			{
				Shaker.ShakeCam("meteor");
			}
		}));
	}

	public static void Create(Point center, int radius, int count, Action<int, Point> onComplete)
	{
		List<Point> list = new List<Point>();
		for (int i = 0; i < count; i++)
		{
			Point p = center.Copy();
			Effect effect = Effect.Get("meteor");
			effect.startDelay = Rand.Range(0f, 0.5f);
			if (radius > 0)
			{
				int num = 0;
				if (num < 1000)
				{
					Point point = ((radius == 0) ? center : EMono._map.GetRandomSurface(center.x, center.z, radius));
					foreach (Point item in list)
					{
						point.Equals(item);
					}
					p.Set(point);
					list.Add(point);
				}
			}
			int _i = i;
			effect.onComplete = () =>
			{
				onComplete(_i, p);
			};
			effect.Play(p);
		}
	}

	public static void CreateComet(Point center, Action<int, Point> onComplete, Color color)
	{
		//IL_0040: Unknown result type (might be due to invalid IL or missing references)
		Point p = center.Copy();
		EffectMeteor obj = Effect.Get("meteor_comet") as EffectMeteor;
		obj.onComplete = () =>
		{
			onComplete(0, p);
		};
		obj.sr.color = color;
		obj.Play(p);
	}
}
