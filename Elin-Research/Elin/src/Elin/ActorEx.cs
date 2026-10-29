using System.Collections.Generic;
using UnityEngine;

public class ActorEx : Actor
{
	public enum Type
	{
		Default,
		JukeBox
	}

	public static readonly List<ActorEx> instances = new List<ActorEx>();

	public Type type;

	public Card owner;

	public bool alwaysOn;

	public float outsideRoomVolume = 0.5f;

	public float outsideLotVolume = 0.5f;

	public int maxDistance;

	public int minInterval = 1;

	public int randomInterval;

	private int next;

	public AudioSource audioSource;

	public SoundData data;

	private int sameSoundCount = 1;

	public void SetOwner(Card c)
	{
		owner = c;
		if (type == Type.JukeBox)
		{
			data = (SoundData)(object)EMono.core.refs.dictBGM.TryGetValue(owner.refVal);
		}
		if (Object.op_Implicit((Object)(object)audioSource) && Object.op_Implicit((Object)(object)data))
		{
			audioSource.clip = data.clip;
			audioSource.pitch = data.pitch * (1f + ((data.randomPitch == 0f) ? 0f : Rand.Range(0f - data.randomPitch, data.randomPitch)));
		}
		RefreshNearbyCounts();
		Refresh();
	}

	public float GetVolume()
	{
		if (!EMono._zone.isStarted || !owner.IsInstalled || (Object.op_Implicit((Object)(object)LayerDrama.Instance) && !LayerDrama.Instance.drama.keepAmbientBGM))
		{
			return 0f;
		}
		Room room = EMono.pc.Cell.room;
		Room room2 = owner.Cell.room;
		bool flag = room2 == null || room2.data.atrium || !room2.HasRoof;
		bool flag2 = room == room2 || (room2 == null && (room.data.atrium || !room.HasRoof));
		bool num = flag2 || room?.lot == room2?.lot;
		float num2 = ((alwaysOn || owner.isOn) ? 1f : 0f);
		if (!num)
		{
			num2 *= outsideLotVolume;
		}
		if (!flag2 && room2 != null)
		{
			num2 *= outsideRoomVolume;
		}
		num2 /= (float)sameSoundCount;
		if (num2 <= 0f)
		{
			return 0f;
		}
		if (type == Type.JukeBox)
		{
			num2 *= 0.5f + (flag ? 0.25f : 0f);
			if (flag2)
			{
				int num3 = EMono.pc.Dist(owner);
				if (num3 < 8)
				{
					float num4 = (float)(8 - num3) * SoundManager.current.jukeboxMod - 0.2f;
					if (num4 < SoundManager.bgmDumpMod)
					{
						SoundManager.bgmDumpMod = num4;
					}
				}
			}
		}
		return num2;
	}

	public void Refresh()
	{
		//IL_0137: Unknown result type (might be due to invalid IL or missing references)
		//IL_013c: Unknown result type (might be due to invalid IL or missing references)
		//IL_017e: Unknown result type (might be due to invalid IL or missing references)
		//IL_016c: Unknown result type (might be due to invalid IL or missing references)
		if (!Object.op_Implicit((Object)(object)data))
		{
			return;
		}
		if (owner.parent != EMono.pc.currentZone)
		{
			Debug.LogWarning((object)owner);
			return;
		}
		next--;
		if (next > 0)
		{
			return;
		}
		next = minInterval + Rand.rnd(randomInterval + 1);
		if (maxDistance != 0)
		{
			int num = EMono.pc.Dist(owner);
			if (((Component)this).gameObject.activeSelf)
			{
				if (num > maxDistance)
				{
					((Component)this).gameObject.SetActive(false);
					return;
				}
			}
			else
			{
				if (num > maxDistance)
				{
					return;
				}
				((Component)this).gameObject.SetActive(true);
			}
		}
		float volume = GetVolume();
		if (maxDistance != 0)
		{
			((Component)this).gameObject.SetActive(volume > 0f);
		}
		if (Object.op_Implicit((Object)(object)audioSource))
		{
			audioSource.volume = data.volume * volume;
			if (!audioSource.isPlaying && volume > 0f)
			{
				audioSource.Play();
			}
		}
		if (!(volume <= 0f))
		{
			Vector3 val = owner.pos.PositionCenter();
			val.z = 0f;
			val.x -= 0.64f;
			if (Object.op_Implicit((Object)(object)audioSource))
			{
				((Component)this).transform.position = val;
			}
			else
			{
				SoundManager.current.Play(data, val, volume);
			}
		}
	}

	public void Kill()
	{
		Object.Destroy((Object)(object)((Component)this).gameObject);
	}

	private void OnEnable()
	{
		if (!instances.Contains(this))
		{
			instances.Add(this);
		}
		RefreshNearbyCounts();
	}

	private void OnDisable()
	{
		instances.Remove(this);
		RefreshNearbyCounts();
	}

	private void RefreshNearbyCounts()
	{
		foreach (ActorEx instance in instances)
		{
			if (Object.op_Implicit((Object)(object)instance))
			{
				instance.UpdateSameSoundCount();
			}
		}
	}

	private void UpdateSameSoundCount()
	{
		//IL_0046: Unknown result type (might be due to invalid IL or missing references)
		//IL_004b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0094: Unknown result type (might be due to invalid IL or missing references)
		//IL_0099: Unknown result type (might be due to invalid IL or missing references)
		//IL_009a: Unknown result type (might be due to invalid IL or missing references)
		//IL_009f: Unknown result type (might be due to invalid IL or missing references)
		sameSoundCount = 1;
		if (!Object.op_Implicit((Object)(object)audioSource) || !Object.op_Implicit((Object)(object)audioSource.clip))
		{
			return;
		}
		sameSoundCount = 0;
		float num = 4f;
		AudioClip clip = audioSource.clip;
		Vector3 position = ((Component)this).transform.position;
		foreach (ActorEx instance in instances)
		{
			if (Object.op_Implicit((Object)(object)instance) && Object.op_Implicit((Object)(object)instance.audioSource) && !((Object)(object)instance.audioSource.clip != (Object)(object)clip))
			{
				Vector3 val = ((Component)instance).transform.position - position;
				if (!(val.sqrMagnitude > num))
				{
					sameSoundCount++;
				}
			}
		}
		sameSoundCount = Mathf.Max(1, sameSoundCount);
	}
}
