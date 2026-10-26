using System;
using System.Runtime.CompilerServices;
using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using UnityEngine;

public class ScreenFlash : ScriptableObject
{
	[Serializable]
	[CompilerGenerated]
	private sealed class _003C_003Ec
	{
		public static readonly _003C_003Ec _003C_003E9 = new _003C_003Ec();

		public static DOGetter<Color> _003C_003E9__8_0;

		public static DOSetter<Color> _003C_003E9__8_1;

		public static TweenCallback _003C_003E9__8_2;

		internal Color _003CPlay_003Eb__8_0()
		{
			//IL_0000: Unknown result type (might be due to invalid IL or missing references)
			return currentColor;
		}

		internal void _003CPlay_003Eb__8_1(Color x)
		{
			//IL_0000: Unknown result type (might be due to invalid IL or missing references)
			//IL_0001: Unknown result type (might be due to invalid IL or missing references)
			currentColor = x;
		}

		internal void _003CPlay_003Eb__8_2()
		{
			Reset();
		}
	}

	private static Tween tween;

	public static Color currentColor;

	public static Color clearColor = new Color(0f, 0f, 0f, 0f);

	public Color color;

	public AnimationCurve ease;

	public float duration;

	public static void Reset()
	{
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0011: Unknown result type (might be due to invalid IL or missing references)
		TweenUtil.KillTween(ref tween, false);
		currentColor = clearColor;
	}

	public static void Play(string id, float mtp = 1f)
	{
		ResourceCache.Load<ScreenFlash>("Media/Effect/ScreenEffect/Flash/" + id).Play(mtp);
	}

	public void Play(float mtp = 1f)
	{
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0051: Unknown result type (might be due to invalid IL or missing references)
		//IL_0080: Unknown result type (might be due to invalid IL or missing references)
		//IL_0085: Unknown result type (might be due to invalid IL or missing references)
		//IL_008b: Expected Obj, but got Unknown
		TweenUtil.KillTween(ref tween, false);
		TweenerCore<Color, Color, ColorOptions> val = TweenSettingsExtensions.SetEase<TweenerCore<Color, Color, ColorOptions>>(DOTween.To((DOGetter<Color>)(() =>
		{
			//IL_0000: Unknown result type (might be due to invalid IL or missing references)
			return currentColor;
		}), (DOSetter<Color>)((Color x) =>
		{
			//IL_0000: Unknown result type (might be due to invalid IL or missing references)
			//IL_0001: Unknown result type (might be due to invalid IL or missing references)
			currentColor = x;
		}), color * mtp, duration), ease);
		TweenCallback val2 = _003C_003Ec._003C_003E9__8_2;
		if (val2 == null)
		{
			TweenCallback val3 = () =>
			{
				Reset();
			};
			_003C_003Ec._003C_003E9__8_2 = val3;
			val2 = val3;
		}
		tween = (Tween)(object)TweenSettingsExtensions.OnComplete<TweenerCore<Color, Color, ColorOptions>>(val, val2);
	}

	static ScreenFlash()
	{
		//IL_0014: Unknown result type (might be due to invalid IL or missing references)
		//IL_0019: Unknown result type (might be due to invalid IL or missing references)
	}
}
