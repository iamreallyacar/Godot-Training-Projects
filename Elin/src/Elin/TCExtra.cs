using UnityEngine;

public class TCExtra : TC
{
	public enum Type
	{
		None,
		Light,
		Effect,
		QuestBoard
	}

	public enum Hack
	{
		None,
		Candle
	}

	public Type type;

	public Hack hack;

	public Vector3 fixPos;

	public Vector3 heldPos;

	public Vector3 heldPosFlip;

	public float flipFixX;

	public bool flipSR;

	public bool flipSelf;

	public bool onlyInstalled = true;

	public bool useOffsetBack = true;

	public bool alwaysFlip;

	public bool flipBack;

	public bool colorParticle;

	public SpriteRenderer sr;

	public Transform[] listTrans;

	public Vector3[] dirPos;

	private SourceMaterial.Row _mat;

	private Vector3 v;

	private Vector3 originalScale;

	private Vector3 originalAngle;

	public override Vector3 FixPos
	{
		get
		{
			//IL_0001: Unknown result type (might be due to invalid IL or missing references)
			return fixPos;
		}
	}

	private void Awake()
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0018: Unknown result type (might be due to invalid IL or missing references)
		//IL_001d: Unknown result type (might be due to invalid IL or missing references)
		originalScale = ((Component)this).transform.localScale;
		originalAngle = ((Component)this).transform.localEulerAngles;
	}

	public override void OnDraw(ref Vector3 pos)
	{
		//IL_024b: Unknown result type (might be due to invalid IL or missing references)
		//IL_01b1: Unknown result type (might be due to invalid IL or missing references)
		//IL_02cb: Unknown result type (might be due to invalid IL or missing references)
		//IL_0534: Unknown result type (might be due to invalid IL or missing references)
		//IL_033a: Unknown result type (might be due to invalid IL or missing references)
		//IL_05a6: Unknown result type (might be due to invalid IL or missing references)
		//IL_0578: Unknown result type (might be due to invalid IL or missing references)
		//IL_05e9: Unknown result type (might be due to invalid IL or missing references)
		//IL_05bb: Unknown result type (might be due to invalid IL or missing references)
		//IL_06e7: Unknown result type (might be due to invalid IL or missing references)
		//IL_074c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0717: Unknown result type (might be due to invalid IL or missing references)
		//IL_0761: Unknown result type (might be due to invalid IL or missing references)
		//IL_0768: Unknown result type (might be due to invalid IL or missing references)
		//IL_0773: Unknown result type (might be due to invalid IL or missing references)
		//IL_072c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0733: Unknown result type (might be due to invalid IL or missing references)
		//IL_073e: Unknown result type (might be due to invalid IL or missing references)
		if (_mat != owner.material)
		{
			_mat = owner.material;
			RefreshColor();
		}
		RenderData data = owner.renderer.data;
		bool flag = owner.dir == 2 || owner.dir == 3;
		bool flag2 = owner.parent is Chara && (owner.parent as Chara).held == owner;
		bool flag3 = owner.dir % 2 == 1;
		bool flag4 = (alwaysFlip || !flag2) & flag3;
		if (flag && flipBack)
		{
			flag4 = !flag4;
		}
		bool flag5 = (useOffsetBack && data.useOffsetBack) & flag;
		if (owner.renderer.hasActor && owner.isChara)
		{
			v.x = owner.renderer.position.x + (flag5 ? data.offsetBack.x : data.offset.x);
			v.y = owner.renderer.position.y + (flag5 ? data.offsetBack.y : data.offset.y);
			v.z = owner.renderer.position.z + (flag5 ? data.offsetBack.z : data.offset.z) + FixPos.z + (flag2 ? (-0.5f) : 0f) + ((!flag2) ? 0f : (flag3 ? heldPosFlip.z : heldPos.z));
		}
		else if (dirPos.Length == 0)
		{
			v.x = owner.renderer.position.x + (flag5 ? data.offsetBack.x : data.offset.x) * (float)((!flag4) ? 1 : (-1)) + FixPos.x + flipFixX * (float)((!flag4) ? 1 : (-1)) + ((!flag2) ? 0f : (flag3 ? heldPosFlip.x : heldPos.x));
			v.y = owner.renderer.position.y + (flag5 ? data.offsetBack.y : data.offset.y) + FixPos.y + ((!flag2) ? 0f : (flag3 ? heldPosFlip.y : heldPos.y));
			v.z = owner.renderer.position.z + (flag5 ? data.offsetBack.z : data.offset.z) + FixPos.z + (flag2 ? (-0.5f) : 0f) + ((!flag2) ? 0f : (flag3 ? heldPosFlip.z : heldPos.z));
		}
		else
		{
			v.x = owner.renderer.position.x + (flag5 ? data.offsetBack.x : data.offset.x) + dirPos[owner.dir % dirPos.Length].x + ((!flag2) ? 0f : (flag3 ? heldPosFlip.x : heldPos.x));
			v.y = owner.renderer.position.y + (flag5 ? data.offsetBack.y : data.offset.y) + dirPos[owner.dir % dirPos.Length].y + ((!flag2) ? 0f : (flag3 ? heldPosFlip.y : heldPos.y));
			v.z = owner.renderer.position.z + (flag5 ? data.offsetBack.z : data.offset.z) + dirPos[owner.dir % dirPos.Length].z + (flag2 ? (-0.5f) : 0f) + ((!flag2) ? 0f : (flag3 ? heldPosFlip.z : heldPos.z));
		}
		((Component)this).transform.position = v;
		if (flipSR && sr.flipX != flag4)
		{
			sr.flipX = flag4;
		}
		if (flipSelf)
		{
			((Component)this).transform.localScale = (Vector3)(flag4 ? new Vector3(originalScale.x * -1f, originalScale.y, originalScale.z) : originalScale);
			((Component)this).transform.localEulerAngles = (Vector3)(flag4 ? new Vector3(originalAngle.x * -1f, originalAngle.y, originalAngle.z) : originalAngle);
		}
		bool flag6 = (!onlyInstalled || owner.IsInstalled || owner.isRoofItem) && owner.trait.UseExtra;
		switch (type)
		{
		case Type.QuestBoard:
			flag6 = false;
			foreach (Quest global in EMono.game.quests.globalList)
			{
				if (global.IsVisibleOnQuestBoard() && global.isNew)
				{
					flag6 = true;
				}
			}
			break;
		case Type.Effect:
			if (flag6)
			{
				TraitEffect traitEffect = owner.trait as TraitEffect;
				if (traitEffect.timer < Time.realtimeSinceStartup)
				{
					traitEffect.timer = Time.realtimeSinceStartup - Time.realtimeSinceStartup % traitEffect.Interval + traitEffect.Interval + traitEffect.data.delay;
					traitEffect.Proc(v);
				}
			}
			break;
		}
		if (hack == Hack.Candle)
		{
			Transform[] array = listTrans;
			foreach (Transform val in array)
			{
				if (flag4)
				{
					if (val.localPosition.z > 0f)
					{
						val.localPosition = val.localPosition.SetZ(0f - val.localPosition.z);
					}
				}
				else if (val.localPosition.z < 0f)
				{
					val.localPosition = val.localPosition.SetZ(0f - val.localPosition.z);
				}
			}
		}
		if (owner.isHidden && owner.isChara && !EMono.pc.CanSee(owner.Chara))
		{
			flag6 = false;
		}
		if (((Component)this).gameObject.activeSelf != flag6)
		{
			((Component)this).gameObject.SetActive(flag6);
		}
	}

	public override void OnSetOwner()
	{
		base.OnSetOwner();
		RefreshColor();
	}

	public void RefreshColor()
	{
		//IL_0030: Unknown result type (might be due to invalid IL or missing references)
		//IL_0027: Unknown result type (might be due to invalid IL or missing references)
		//IL_0035: Unknown result type (might be due to invalid IL or missing references)
		//IL_003e: Unknown result type (might be due to invalid IL or missing references)
		//IL_0053: Unknown result type (might be due to invalid IL or missing references)
		//IL_006f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0074: Unknown result type (might be due to invalid IL or missing references)
		//IL_009d: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00a9: Unknown result type (might be due to invalid IL or missing references)
		//IL_00ad: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00bc: Unknown result type (might be due to invalid IL or missing references)
		if (Object.op_Implicit((Object)(object)sr))
		{
			Color color = owner.trait.ColorExtra ?? Color.white;
			color.a = sr.color.a;
			sr.color = color;
		}
		if (colorParticle)
		{
			ParticleSystem[] componentsInChildren = ((Component)this).GetComponentsInChildren<ParticleSystem>();
			for (int i = 0; i < componentsInChildren.Length; i++)
			{
				MainModule main = componentsInChildren[i].main;
				Color color2 = (owner.isDyed ? owner.DyeMat : owner.material).GetColor();
				MinMaxGradient startColor = main.startColor;
				main.startColor = MinMaxGradient.op_Implicit(color2.SetAlpha(startColor.color.a));
			}
		}
	}
}
