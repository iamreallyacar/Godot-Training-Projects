using UnityEngine;

public class ESoundSource : EMono
{
	public TC owner;

	public AudioSource source;

	public SoundData data;

	public float maxDistance;

	private void OnEnable()
	{
		Play();
		((MonoBehaviour)this).InvokeRepeating("Refresh", 0f, 0.1f);
	}

	private void OnDisable()
	{
		((MonoBehaviour)this).CancelInvoke();
	}

	public void Play()
	{
		source.clip = data.clip;
		source.loop = data.loop != 0;
		source.volume = data.volume;
		source.pitch = data.pitch * (1f + ((data.randomPitch == 0f) ? 0f : Rand.Range(0f - data.randomPitch, data.randomPitch)));
		source.time = data.startAt;
		((Object)source).name = ((Object)data).name;
		source.spatialBlend = 0f;
		source.Play();
	}

	public void Refresh()
	{
		//IL_0006: Unknown result type (might be due to invalid IL or missing references)
		//IL_0015: Unknown result type (might be due to invalid IL or missing references)
		//IL_001a: Unknown result type (might be due to invalid IL or missing references)
		//IL_001f: Unknown result type (might be due to invalid IL or missing references)
		Vector3 val = ((Component)this).transform.position - EMono.scene.transAudio.position;
		val.z = 0f;
		float magnitude = val.magnitude;
		float num = Mathf.Clamp01(1f - magnitude / maxDistance);
		source.volume = data.volume * num * data.spatial + data.volume * (1f - data.spatial);
	}
}
