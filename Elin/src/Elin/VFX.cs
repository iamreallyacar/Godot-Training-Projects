using UnityEngine;

public class VFX : EMono
{
	public ParticleSystem ps;

	public AnimationCurve timeCurve;

	public int baseParticleCount;

	public bool useSunColor;

	public bool dbg;

	public void OnChangeHour()
	{
		//IL_0025: Unknown result type (might be due to invalid IL or missing references)
		//IL_002a: Unknown result type (might be due to invalid IL or missing references)
		//IL_005b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0060: Unknown result type (might be due to invalid IL or missing references)
		//IL_008c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0091: Unknown result type (might be due to invalid IL or missing references)
		int maxParticles = (int)(timeCurve.Evaluate(EMono.scene.timeRatio) * (float)baseParticleCount);
		MainModule main = ps.main;
		main.maxParticles = maxParticles;
		if (useSunColor)
		{
			main.startColor = MinMaxGradient.op_Implicit(EMono.scene.profile.color.sun.Evaluate(EMono.scene.timeRatio));
		}
		if (dbg)
		{
			string text = EMono.scene.timeRatio.ToString();
			MainModule main2 = ps.main;
			Debug.Log((object)(text + "/" + main2.maxParticles));
		}
	}
}
