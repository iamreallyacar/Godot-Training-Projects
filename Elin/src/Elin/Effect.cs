using System;
using System.Collections.Generic;
using DG.Tweening;
using DG.Tweening.Core;
using DG.Tweening.Plugins.Options;
using UnityEngine;

public class Effect : SceneObject
{
	public enum Type
	{
		Default,
		Firework
	}

	public Type type;

	public float duration = 1f;

	public float speed;

	public float startDelay;

	public bool lookAtTarget;

	public bool rotate;

	public bool pool;

	public SpriteRenderer sr;

	public ParticleSystem[] systems;

	public Vector3[] dirs;

	public Ease ease;

	public Vector3 posFix;

	public Vector3 randomRange;

	public Tween moveTween;

	public Sprite[] sprites;

	public bool randomFlip;

	public bool randomSpeed;

	public bool test;

	public bool setColor = true;

	public Action onComplete;

	[NonSerialized]
	public int spriteIndex;

	[NonSerialized]
	public float timer;

	[NonSerialized]
	public Vector3 fromV;

	[NonSerialized]
	public Vector3 destV;

	[NonSerialized]
	public Vector3 orgLocalScale;

	[NonSerialized]
	public List<Material> materialsToDestroy;

	[NonSerialized]
	public Point destPos;

	[NonSerialized]
	public Tween killTimer;

	public static EffectManager manager => EffectManager.Instance;

	public static Effect Get(Effect original)
	{
		return Object.Instantiate<Effect>(original);
	}

	public static Effect Get(string id)
	{
		return manager.effects.Get(id);
	}

	public static T Get<T>(string id) where T : Effect
	{
		return manager.effects.Get(id) as T;
	}

	private void Awake()
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		orgLocalScale = ((Component)this).transform.localScale;
	}

	public void Play(float delay, Point from, float fixY = 0f, Point to = null, Sprite sprite = null)
	{
		Point _from = from.Copy();
		Point _to = to?.Copy() ?? null;
		TweenUtil.Tween(delay, (Action)(() =>
		{
		}), (Action)(() =>
		{
			Play(_from, fixY, _to, sprite);
		}));
	}

	public Effect Play(Point from, float fixY = 0f, Point to = null, Sprite sprite = null)
	{
		//IL_0008: Unknown result type (might be due to invalid IL or missing references)
		return _Play(from, from.Position(), fixY, to, sprite);
	}

	public Effect _Play(Point from, Vector3 fromV, float fixY = 0f, Point to = null, Sprite sprite = null)
	{
		//IL_00c0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cc: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f3: Unknown result type (might be due to invalid IL or missing references)
		//IL_00de: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ea: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ef: Unknown result type (might be due to invalid IL or missing references)
		//IL_010b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0158: Unknown result type (might be due to invalid IL or missing references)
		//IL_015e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0163: Unknown result type (might be due to invalid IL or missing references)
		//IL_0169: Unknown result type (might be due to invalid IL or missing references)
		//IL_016e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0173: Unknown result type (might be due to invalid IL or missing references)
		//IL_0178: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b6: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a0: Unknown result type (might be due to invalid IL or missing references)
		//IL_018e: Unknown result type (might be due to invalid IL or missing references)
		if (!EMono.core.IsGameStarted)
		{
			Kill();
			return null;
		}
		if (Object.op_Implicit((Object)(object)sprite))
		{
			sr.sprite = sprite;
		}
		if (setColor && from.IsValid)
		{
			float num = 0.07f * (float)(int)from.cell.light + EMono.core.screen.tileMap._baseBrightness;
			num += ((from.cell.HasRoof || from.cell.isShadowed) ? (-0.2f) : 0f);
			if (Object.op_Implicit((Object)(object)sr))
			{
				((Renderer)sr).material.SetVector("_Color", new Vector4(num, num, num, 1f));
			}
		}
		fromV += posFix;
		fromV.y += fixY;
		if (to == null)
		{
			fromV += randomRange.Random();
		}
		this.fromV = fromV;
		destPos = to ?? from;
		((Component)this).transform.position = fromV;
		if (randomFlip)
		{
			sr.flipX = EMono.rnd(2) == 0;
		}
		if (to != null)
		{
			float num2 = Mathf.Min(speed * (float)from.Distance(to), duration);
			destV = to.Position() + posFix + randomRange.Random();
			if (rotate)
			{
				((Component)this).transform.rotation = from.GetRotation(to);
			}
			moveTween = (Tween)(object)TweenSettingsExtensions.SetDelay<TweenerCore<Vector3, Vector3, VectorOptions>>(TweenSettingsExtensions.SetEase<TweenerCore<Vector3, Vector3, VectorOptions>>(ShortcutExtensions.DOMove(((Component)this).transform, destV, num2, false), (Ease)1), startDelay);
		}
		Activate();
		OnPlay();
		OnUpdate();
		return this;
	}

	public Effect Play(Vector3 v)
	{
		//IL_0015: Unknown result type (might be due to invalid IL or missing references)
		//IL_0016: Unknown result type (might be due to invalid IL or missing references)
		//IL_0022: Unknown result type (might be due to invalid IL or missing references)
		//IL_0028: Unknown result type (might be due to invalid IL or missing references)
		//IL_002d: Unknown result type (might be due to invalid IL or missing references)
		if (!EMono.core.IsGameStarted)
		{
			Kill();
			return null;
		}
		fromV = v;
		((Component)this).transform.position = fromV + posFix;
		Activate();
		OnPlay();
		OnUpdate();
		return this;
	}

	protected void Activate()
	{
		if (sprites.Length != 0 && type != Type.Firework)
		{
			((Renderer)sr).enabled = false;
		}
		manager.Add(this);
		killTimer = (Tween)(object)TweenUtil.Tween(startDelay + duration + 0.01f + (float)sprites.Length * 0.01f, (Action)null, (Action)Kill);
	}

	public Effect Flip(bool x = false, bool y = false)
	{
		if (Object.op_Implicit((Object)(object)sr))
		{
			sr.flipX = (sr.flipX ? (!x) : x);
			sr.flipY = (sr.flipY ? (!y) : y);
		}
		return this;
	}

	public Effect SetStartDelay(float a)
	{
		startDelay = a;
		return this;
	}

	public virtual void OnPlay()
	{
	}

	public virtual void OnUpdate()
	{
		if (!((Component)this).gameObject.activeSelf)
		{
			((Component)this).gameObject.SetActive(true);
		}
		timer += (randomSpeed ? Random.Range(Time.deltaTime, Time.deltaTime * 1.5f) : Time.deltaTime);
		if (startDelay != 0f)
		{
			if (timer < startDelay)
			{
				return;
			}
			timer = (startDelay = 0f);
		}
		if (sprites.Length != 0 && type != Type.Firework && timer > duration / (float)sprites.Length)
		{
			timer = 0f;
			spriteIndex++;
			if (spriteIndex >= sprites.Length)
			{
				Kill();
				return;
			}
			((Renderer)sr).enabled = true;
			sr.sprite = sprites[spriteIndex];
		}
	}

	public void Kill()
	{
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		TweenUtil.KillTween(ref killTimer, false);
		TweenUtil.KillTween(ref moveTween, false);
		timer = 0f;
		spriteIndex = 0;
		((Component)this).transform.localScale = orgLocalScale;
		OnKill();
		manager.Remove(this);
		if (pool && manager.effects.usePool)
		{
			PoolManager.DespawnOrDestroy((Component)(object)((Component)this).transform);
		}
		else if (Object.op_Implicit((Object)(object)((Component)this).gameObject))
		{
			Object.Destroy((Object)(object)((Component)this).gameObject);
		}
	}

	public virtual void OnKill()
	{
	}

	public void OnDisable()
	{
		if (Object.op_Implicit((Object)(object)((Component)this).transform.parent) && !test && (!pool || !manager.effects.usePool))
		{
			Kill();
		}
	}

	public void OnDestroy()
	{
		if (materialsToDestroy == null)
		{
			return;
		}
		foreach (Material item in materialsToDestroy)
		{
			Object.Destroy((Object)(object)item);
		}
	}

	public Effect Emit(int num)
	{
		ParticleSystem[] array = systems;
		for (int i = 0; i < array.Length; i++)
		{
			array[i].Emit(num);
		}
		return this;
	}

	public Effect SetParticleColor(Color c)
	{
		//IL_000e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0013: Unknown result type (might be due to invalid IL or missing references)
		//IL_0016: Unknown result type (might be due to invalid IL or missing references)
		//IL_0017: Unknown result type (might be due to invalid IL or missing references)
		ParticleSystem[] array = systems;
		for (int i = 0; i < array.Length; i++)
		{
			MainModule main = array[i].main;
			main.startColor = MinMaxGradient.op_Implicit(c);
		}
		return this;
	}

	public Effect SetParticleColor(Color color, bool changeMaterial = false, string idCol = "_Color")
	{
		//IL_005c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0061: Unknown result type (might be due to invalid IL or missing references)
		//IL_0065: Unknown result type (might be due to invalid IL or missing references)
		//IL_0066: Unknown result type (might be due to invalid IL or missing references)
		//IL_0053: Unknown result type (might be due to invalid IL or missing references)
		if (changeMaterial)
		{
			materialsToDestroy = new List<Material>();
		}
		ParticleSystem[] array = systems;
		foreach (ParticleSystem val in array)
		{
			if (changeMaterial)
			{
				Material material = ((Renderer)((Component)val).GetComponent<ParticleSystemRenderer>()).material;
				if (!manager.effects.usePool || !pool)
				{
					materialsToDestroy.Add(material);
				}
				material.SetColor(idCol, color);
			}
			else
			{
				MainModule main = val.main;
				main.startColor = MinMaxGradient.op_Implicit(color);
			}
		}
		return this;
	}

	public Effect SetScale(float a)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000d: Unknown result type (might be due to invalid IL or missing references)
		Transform transform = ((Component)this).transform;
		transform.localScale *= a;
		return this;
	}
}
