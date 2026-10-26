using UnityEngine;

public class CardActor : Actor
{
	public enum Type
	{
		Default,
		Boat,
		Canvas,
		MultiSprite
	}

	public Card owner;

	public SpriteRenderer sr;

	public SpriteRenderer sr2;

	public SpriteReplacerAnimation srAnime;

	public MaterialPropertyBlock mpb;

	public MaterialPropertyBlock mpb2;

	public Type type;

	private float destLiquid;

	private float spriteTimer;

	private int spriteIndex;

	private bool visible = true;

	private Vector3 originalScale;

	protected static Vector3 tempV;

	protected static Vector3 tempV2;

	public virtual bool isPCC => false;

	public virtual int currentDir => 0;

	private void Awake()
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000c: Unknown result type (might be due to invalid IL or missing references)
		originalScale = ((Component)this).transform.localScale;
	}

	public void SetOwner(Card t)
	{
		//IL_004c: Unknown result type (might be due to invalid IL or missing references)
		//IL_001c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0026: Expected Obj, but got Unknown
		//IL_009f: Unknown result type (might be due to invalid IL or missing references)
		//IL_008a: Unknown result type (might be due to invalid IL or missing references)
		//IL_0094: Expected Obj, but got Unknown
		((Component)this).gameObject.SetActive(true);
		owner = t;
		if (mpb == null)
		{
			mpb = new MaterialPropertyBlock();
		}
		mpb.SetColor("_Mat", EMono.Colors.matColors.TryGetValue(t.material.alias).main);
		if (Object.op_Implicit((Object)(object)sr))
		{
			((Renderer)sr).SetPropertyBlock(mpb);
		}
		if (Object.op_Implicit((Object)(object)sr2))
		{
			if (mpb2 == null)
			{
				mpb2 = new MaterialPropertyBlock();
			}
			mpb2.SetColor("_Mat", Color.white);
			((Renderer)sr2).SetPropertyBlock(mpb2);
		}
		OnSetOwner();
		if (Application.isEditor)
		{
			((Object)((Component)this).gameObject).name = owner.Name;
		}
		if (type == Type.Boat)
		{
			srAnime.SetData(owner.id + "_anime");
		}
		RefreshSprite();
	}

	public virtual void OnSetOwner()
	{
	}

	public virtual void IdleFrame()
	{
	}

	public virtual void NextFrame()
	{
	}

	public virtual void NextDir()
	{
	}

	public virtual int GetFrame()
	{
		return 0;
	}

	public virtual void OnRender(RenderParam p)
	{
		//IL_0253: Unknown result type (might be due to invalid IL or missing references)
		//IL_03cb: Unknown result type (might be due to invalid IL or missing references)
		//IL_03db: Unknown result type (might be due to invalid IL or missing references)
		//IL_031b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0325: Unknown result type (might be due to invalid IL or missing references)
		((Component)(object)this).SetActive(enable: true);
		if (!visible)
		{
			SetVisible(enable: true);
		}
		SubPassData current = SubPassData.Current;
		RenderData data = owner.renderer.data;
		if (data.useOffsetBack && owner != EMono.pc.held)
		{
			bool num;
			if (!data.symmetry)
			{
				if (p.dir == 1)
				{
					goto IL_0079;
				}
				num = p.dir == 2;
			}
			else
			{
				num = p.dir % 2 == 1;
			}
			if (num)
			{
				goto IL_0079;
			}
		}
		tempV.x = p.x + data.offset.x + current.offset.x;
		tempV.y = p.y + data.offset.y + current.offset.y;
		tempV.z = p.z + data.offset.z + current.offset.z;
		goto IL_016b;
		IL_016b:
		if (isPCC)
		{
			RenderDataPcc renderDataPcc = data as RenderDataPcc;
			CharaActorPCC charaActorPCC = this as CharaActorPCC;
			tempV.x = (float)(int)(tempV.x * 100f) * 0.01f;
			tempV.y = (float)(int)(tempV.y * 100f) * 0.01f;
			tempV2.x = charaActorPCC.provider.vCurrent.source.size.x * current.scale.x;
			tempV2.y = charaActorPCC.provider.vCurrent.source.size.y * current.scale.y;
			tempV2.z = renderDataPcc._scale.z * current.scale.z;
			((Component)this).transform.localRotation = current.rotation;
		}
		else
		{
			tempV2.x = originalScale.x * current.scale.x;
			tempV2.y = originalScale.y * current.scale.y;
			tempV2.z = originalScale.z * current.scale.z;
		}
		if (type == Type.Boat)
		{
			float floatY = EMono.scene.screenElin.tileMap.floatY;
			int floatV = EMono.scene.screenElin.tileMap.floatV;
			((Component)sr2).transform.localPosition = new Vector3(0f, -0.005f * floatY, ((Component)sr2).transform.localPosition.z);
			int num2 = 0;
			if (floatV == 1)
			{
				if (floatY < 2f)
				{
					num2 = 0;
				}
				else
				{
					num2 = 1;
				}
			}
			else if (floatY < 3f)
			{
				num2 = 3;
			}
			else
			{
				num2 = 2;
			}
			num2 = ((floatV == 1) ? ((!(floatY < 0f)) ? ((floatY < 3f) ? 1 : 2) : 0) : ((!(floatY < 2f)) ? ((!(floatY < 5f)) ? 2 : 3) : 0));
			srAnime.sr.sprite = srAnime.data.GetSprites().TryGet(num2, returnNull: true);
		}
		((Component)this).transform.position = tempV;
		((Component)this).transform.localScale = tempV2;
		destLiquid = Mathf.Lerp(destLiquid, (float)p.liquidLv, Core.gameDeltaNoPause * (float)((destLiquid > (float)p.liquidLv) ? 90 : 20));
		mpb.SetFloat("_MatColor", p.matColor);
		mpb.SetFloat("_Color", p.color);
		mpb.SetFloat("_Liquid", destLiquid);
		((Renderer)sr).SetPropertyBlock(mpb);
		if (Object.op_Implicit((Object)(object)sr2))
		{
			if (Object.op_Implicit((Object)(object)sr2.sprite))
			{
				mpb2.SetTexture("_MainTex", (Texture)(object)sr2.sprite.texture);
			}
			mpb2.SetTexture("_MaskTex", (Texture)(object)sr.sprite.texture);
			mpb2.SetFloat("_MatColor", p.matColor);
			mpb2.SetFloat("_Color", p.color);
			mpb2.SetFloat("_Liquid", destLiquid);
			((Renderer)sr2).SetPropertyBlock(mpb2);
		}
		SpriteReplacer replacer = owner.sourceCard.replacer;
		if (!replacer.HasSprite(owner.sourceCard.idSprite, data))
		{
			return;
		}
		SpriteData spriteData = replacer.data;
		if (p.snow && replacer.suffixes.TryGetValue("_snow", out var value))
		{
			spriteData = value;
		}
		if (spriteData.frame <= 1)
		{
			return;
		}
		spriteTimer += Core.delta;
		if (spriteTimer >= spriteData.time)
		{
			spriteTimer -= spriteData.time;
			spriteIndex++;
			if (spriteIndex >= spriteData.frame)
			{
				spriteIndex = 0;
			}
			sr.sprite = spriteData.GetSprites().TryGet(spriteIndex, returnNull: true);
			if (Object.op_Implicit((Object)(object)sr.sprite))
			{
				mpb.SetTexture("_MainTex", (Texture)(object)sr.sprite.texture);
			}
		}
		return;
		IL_0079:
		tempV.x = p.x + data.offsetBack.x + current.offset.x;
		tempV.y = p.y + data.offsetBack.y + current.offset.y;
		tempV.z = p.z + data.offsetBack.z + current.offset.z;
		goto IL_016b;
	}

	public virtual void ReloadSprite()
	{
		sr.sprite = null;
		RefreshSprite();
	}

	public virtual void RefreshSprite()
	{
		//IL_0162: Unknown result type (might be due to invalid IL or missing references)
		//IL_0167: Unknown result type (might be due to invalid IL or missing references)
		//IL_016b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0183: Unknown result type (might be due to invalid IL or missing references)
		//IL_0188: Unknown result type (might be due to invalid IL or missing references)
		//IL_018c: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a4: Unknown result type (might be due to invalid IL or missing references)
		//IL_01a9: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ad: Unknown result type (might be due to invalid IL or missing references)
		//IL_01c5: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ca: Unknown result type (might be due to invalid IL or missing references)
		//IL_01ce: Unknown result type (might be due to invalid IL or missing references)
		//IL_01e5: Unknown result type (might be due to invalid IL or missing references)
		//IL_01f5: Unknown result type (might be due to invalid IL or missing references)
		//IL_0207: Unknown result type (might be due to invalid IL or missing references)
		//IL_020c: Unknown result type (might be due to invalid IL or missing references)
		//IL_0287: Unknown result type (might be due to invalid IL or missing references)
		//IL_0290: Unknown result type (might be due to invalid IL or missing references)
		//IL_0295: Unknown result type (might be due to invalid IL or missing references)
		//IL_0299: Unknown result type (might be due to invalid IL or missing references)
		//IL_02b1: Unknown result type (might be due to invalid IL or missing references)
		//IL_02b6: Unknown result type (might be due to invalid IL or missing references)
		//IL_02ba: Unknown result type (might be due to invalid IL or missing references)
		//IL_02d2: Unknown result type (might be due to invalid IL or missing references)
		//IL_02d7: Unknown result type (might be due to invalid IL or missing references)
		//IL_02db: Unknown result type (might be due to invalid IL or missing references)
		//IL_02f3: Unknown result type (might be due to invalid IL or missing references)
		//IL_02f8: Unknown result type (might be due to invalid IL or missing references)
		//IL_02fc: Unknown result type (might be due to invalid IL or missing references)
		//IL_0313: Unknown result type (might be due to invalid IL or missing references)
		//IL_0339: Unknown result type (might be due to invalid IL or missing references)
		//IL_034b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0350: Unknown result type (might be due to invalid IL or missing references)
		switch (type)
		{
		case Type.Canvas:
			if (owner == null || !Object.op_Implicit((Object)(object)sr2))
			{
				break;
			}
			if (owner.c_textureData != null)
			{
				sr2.sprite = owner.GetPaintSprite();
				if (owner.trait is TraitCanvas traitCanvas)
				{
					((Component)sr2).transform.SetLocalScale(traitCanvas.Scale, traitCanvas.Scale, 1f);
					mpb2.SetFloat("_PortraitFilterStrength", (float)(traitCanvas.UsePortraitFilter ? 1 : 0));
				}
			}
			else
			{
				sr2.sprite = null;
			}
			break;
		case Type.Boat:
			((Component)(object)sr2).SetActive(owner.Cell.IsFloorWater);
			break;
		case Type.MultiSprite:
			sr2.sprite = owner.GetSprite();
			break;
		}
		int dir = owner.dir;
		Sprite sprite = owner.GetSprite(dir);
		if (!Object.op_Implicit((Object)(object)sr.sprite))
		{
			sr.sprite = sprite;
		}
		sr.flipX = dir == 1 || dir == 3;
		mpb.SetTexture("_MainTex", (Texture)(object)sprite.texture);
		Rect val = sprite.textureRect;
		float num = val.min.x / (float)((Texture)sprite.texture).width;
		val = sprite.textureRect;
		float num2 = val.min.y / (float)((Texture)sprite.texture).height;
		val = sprite.textureRect;
		float num3 = val.max.x / (float)((Texture)sprite.texture).width;
		val = sprite.textureRect;
		Vector4 val2 = new Vector4(num, num2, num3, val.max.y / (float)((Texture)sprite.texture).height);
		mpb.SetVector("_Rect", val2);
		MaterialPropertyBlock val3 = mpb;
		val = sprite.rect;
		val3.SetFloat("_PixelHeight", val.height);
		if (!Object.op_Implicit((Object)(object)sr2))
		{
			return;
		}
		if (Object.op_Implicit((Object)(object)sr2.sprite) && Object.op_Implicit((Object)(object)sr2.sprite.texture))
		{
			sr2.flipX = dir == 1 || dir == 3;
			sprite = sr2.sprite;
			if (Object.op_Implicit((Object)(object)sprite))
			{
				_ = sprite.textureRect;
				val = sprite.textureRect;
				float num4 = val.min.x / (float)((Texture)sprite.texture).width;
				val = sprite.textureRect;
				float num5 = val.min.y / (float)((Texture)sprite.texture).height;
				val = sprite.textureRect;
				float num6 = val.max.x / (float)((Texture)sprite.texture).width;
				val = sprite.textureRect;
				val2 = new Vector4(num4, num5, num6, val.max.y / (float)((Texture)sprite.texture).height);
				mpb2.SetTexture("_MainTex", (Texture)(object)sprite.texture);
				mpb2.SetVector("_Rect", val2);
				MaterialPropertyBlock val4 = mpb2;
				val = sprite.rect;
				val4.SetFloat("_PixelHeight", val.height);
			}
		}
		else
		{
			sr2.sprite = null;
		}
	}

	public virtual void Kill()
	{
		sr.sprite = null;
		PoolManager.Despawn((Component)(object)((Component)this).transform);
	}

	public void SetVisible(bool enable)
	{
		if (visible != enable)
		{
			visible = enable;
			if (Object.op_Implicit((Object)(object)sr))
			{
				((Renderer)sr).enabled = visible;
			}
			if (Object.op_Implicit((Object)(object)sr2))
			{
				((Renderer)sr2).enabled = visible;
			}
		}
	}
}
