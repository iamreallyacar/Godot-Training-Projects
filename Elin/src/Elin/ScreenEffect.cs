using UnityEngine;

public class ScreenEffect : EMono
{
	public bool worldParticle;

	public float killDuration;

	public float stopParticleTime;

	private GameObject goParent;

	private float time;

	private bool particleStopped;

	public static void Play(string id)
	{
		Util.Instantiate<ScreenEffect>("Media/Effect/ScreenEffect/" + id, (Component)(object)((Component)Camera.main).transform);
	}

	private void Awake()
	{
		//IL_0054: Unknown result type (might be due to invalid IL or missing references)
		//IL_0059: Unknown result type (might be due to invalid IL or missing references)
		if (Object.op_Implicit((Object)(object)((Component)this).transform.parent))
		{
			goParent = ((Component)((Component)this).transform.parent).gameObject;
		}
		((Component)this).transform.SetParent(((Component)Camera.main).transform, false);
		if (worldParticle)
		{
			ParticleSystem[] componentsInChildren = ((Component)this).GetComponentsInChildren<ParticleSystem>();
			for (int i = 0; i < componentsInChildren.Length; i++)
			{
				MainModule main = componentsInChildren[i].main;
				main.simulationSpace = (ParticleSystemSimulationSpace)1;
			}
		}
	}

	private void Update()
	{
		//IL_0075: Unknown result type (might be due to invalid IL or missing references)
		//IL_007a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0084: Unknown result type (might be due to invalid IL or missing references)
		//IL_0089: Unknown result type (might be due to invalid IL or missing references)
		if (Object.op_Implicit((Object)(object)goParent))
		{
			return;
		}
		time += Time.unscaledDeltaTime;
		if (!particleStopped && stopParticleTime != 0f && time > stopParticleTime)
		{
			ParticleSystem[] componentsInChildren = ((Component)this).GetComponentsInChildren<ParticleSystem>();
			foreach (ParticleSystem val in componentsInChildren)
			{
				if (((Component)((Component)val).transform).tag.Contains("ParticleEmitter"))
				{
					MainModule main = val.main;
					main.loop = false;
					EmissionModule emission = val.emission;
					emission.enabled = false;
				}
			}
			SoundEmitter[] componentsInChildren2 = ((Component)this).GetComponentsInChildren<SoundEmitter>();
			foreach (SoundEmitter val2 in componentsInChildren2)
			{
				if (Object.op_Implicit((Object)(object)val2.source))
				{
					val2.source.Stop(2f);
					val2.source = null;
				}
			}
			particleStopped = true;
		}
		if (time > killDuration)
		{
			Object.Destroy((Object)(object)((Component)this).gameObject);
		}
	}
}
