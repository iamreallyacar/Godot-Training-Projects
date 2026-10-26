using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class HS_ParticleEndSound : MonoBehaviour
{
	[Serializable]
	public class Pool
	{
		public string tag;

		public GameObject prefab;

		public int size;
	}

	public float poolReturnTimer = 1.5f;

	public float explosionMinVolume = 0.3f;

	public float explosionMaxVolume = 0.7f;

	public float explosionPitchMin = 0.75f;

	public float explosionPitchMax = 1.25f;

	public float shootMinVolume = 0.05f;

	public float shootMaxVolume = 0.1f;

	public float shootPitchMin = 0.75f;

	public float shootPitchMax = 1.25f;

	public AudioClip[] audioExplosion;

	public AudioClip[] audioShot;

	public static HS_ParticleEndSound SharedInstance;

	public List<Pool> pools;

	public Dictionary<string, Queue<GameObject>> poolDictionary;

	private void Awake()
	{
		SharedInstance = this;
	}

	private void Start()
	{
		poolDictionary = new Dictionary<string, Queue<GameObject>>();
		foreach (Pool pool in pools)
		{
			Queue<GameObject> queue = new Queue<GameObject>();
			GameObject val = Object.Instantiate<GameObject>(pool.prefab);
			AudioSource component = val.GetComponent<AudioSource>();
			if (pool.tag == "AudioExplosion")
			{
				component.clip = audioExplosion[Random.Range(0, audioExplosion.Length)];
				component.volume = Random.Range(explosionMinVolume, explosionMaxVolume);
				component.pitch = Random.Range(explosionPitchMin, explosionPitchMax);
			}
			else if (pool.tag == "AudioShot")
			{
				component.clip = audioShot[Random.Range(0, audioExplosion.Length)];
				component.volume = Random.Range(shootMinVolume, shootMaxVolume);
				component.pitch = Random.Range(shootPitchMin, shootPitchMax);
			}
			val.transform.parent = ((Component)this).gameObject.transform;
			val.SetActive(false);
			queue.Enqueue(val);
			poolDictionary.Add(pool.tag, queue);
		}
	}

	public GameObject SpawnFromPool(string tag, Vector3 position)
	{
		//IL_0050: Unknown result type (might be due to invalid IL or missing references)
		if (!poolDictionary.ContainsKey(tag))
		{
			Debug.LogWarning((object)("Pool with tag" + tag + " does not excist."));
			return null;
		}
		GameObject val = poolDictionary[tag].Dequeue();
		val.SetActive(true);
		position.z = 0f;
		val.transform.position = position;
		poolDictionary[tag].Enqueue(val);
		return val;
	}

	public void LateUpdate()
	{
		//IL_0052: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ae: Unknown result type (might be due to invalid IL or missing references)
		Particle[] array = new Particle[((Component)this).GetComponent<ParticleSystem>().particleCount];
		int particles = ((Component)this).GetComponent<ParticleSystem>().GetParticles(array);
		for (int i = 0; i < particles; i++)
		{
			if (audioExplosion.Length != 0 && array[i].remainingLifetime < Time.deltaTime)
			{
				GameObject val = SharedInstance.SpawnFromPool("AudioExplosion", array[i].position);
				if ((Object)(object)val != (Object)null)
				{
					((MonoBehaviour)this).StartCoroutine(LateCall(val));
				}
			}
			if (audioShot.Length != 0 && array[i].remainingLifetime >= array[i].startLifetime - Time.deltaTime)
			{
				GameObject val2 = SharedInstance.SpawnFromPool("AudioShot", array[i].position);
				if ((Object)(object)val2 != (Object)null)
				{
					((MonoBehaviour)this).StartCoroutine(LateCall(val2));
				}
			}
		}
	}

	private IEnumerator LateCall(GameObject soundInstance)
	{
		yield return (object)new WaitForSeconds(poolReturnTimer);
		soundInstance.SetActive(false);
	}
}
