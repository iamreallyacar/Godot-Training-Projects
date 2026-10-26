using UnityEngine;

public class EffectIRenderer : Effect
{
	public Card card;

	public Card origin;

	public Point from;

	public float snapInterval;

	public bool follow;

	public TransAnimeData animeData;

	public TransAnime anime;

	private float snapTimer;

	private Vector3 v;

	public EffectIRenderer Play(Card _card, Card _origin, Vector3 _to)
	{
		//IL_0023: Unknown result type (might be due to invalid IL or missing references)
		//IL_0024: Unknown result type (might be due to invalid IL or missing references)
		if (!EMono.core.IsGameStarted)
		{
			Kill();
			return null;
		}
		card = _card;
		origin = _origin;
		destV = _to;
		from = _origin.pos.Copy();
		snapTimer = -0.01f;
		Activate();
		OnUpdate();
		if (Object.op_Implicit((Object)(object)animeData))
		{
			anime = new TransAnime
			{
				data = animeData,
				renderer = card.renderer
			}.Init();
		}
		return this;
	}

	public EffectIRenderer Play(Card origin, Card _card, Point from, Point to = null, float fixY = 0f)
	{
		//IL_002e: Unknown result type (might be due to invalid IL or missing references)
		card = _card;
		snapTimer = -0.01f;
		this.from = from.Copy();
		if (origin.ExistsOnMap)
		{
			_Play(from, origin.renderer.position, fixY, to);
		}
		else
		{
			Play(from, fixY, to);
		}
		if (Object.op_Implicit((Object)(object)animeData))
		{
			anime = new TransAnime
			{
				data = animeData,
				renderer = card.renderer
			}.Init();
		}
		return this;
	}

	public override void OnUpdate()
	{
		//IL_0076: Unknown result type (might be due to invalid IL or missing references)
		//IL_007b: Unknown result type (might be due to invalid IL or missing references)
		//IL_0158: Unknown result type (might be due to invalid IL or missing references)
		//IL_0173: Unknown result type (might be due to invalid IL or missing references)
		//IL_018e: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b0: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b5: Unknown result type (might be due to invalid IL or missing references)
		//IL_00b7: Unknown result type (might be due to invalid IL or missing references)
		//IL_00c2: Unknown result type (might be due to invalid IL or missing references)
		//IL_00cd: Unknown result type (might be due to invalid IL or missing references)
		//IL_00d8: Unknown result type (might be due to invalid IL or missing references)
		//IL_00dd: Unknown result type (might be due to invalid IL or missing references)
		//IL_00e4: Unknown result type (might be due to invalid IL or missing references)
		//IL_00f6: Unknown result type (might be due to invalid IL or missing references)
		//IL_0108: Unknown result type (might be due to invalid IL or missing references)
		//IL_011a: Unknown result type (might be due to invalid IL or missing references)
		//IL_012c: Unknown result type (might be due to invalid IL or missing references)
		//IL_013e: Unknown result type (might be due to invalid IL or missing references)
		RenderParam renderParam = card.GetRenderParam();
		renderParam.color = EMono.scene.screenElin.tileMap.GetApproximateBlocklight(from.cell);
		timer += Core.delta;
		snapTimer -= Core.delta;
		anime?.Update();
		if (snapTimer < 0f || v == Vector3.zero)
		{
			if (follow)
			{
				if (origin.renderer != null)
				{
					Vector3 position = origin.renderer.position;
					Vector3 val = destV * timer / duration * speed;
					v.x = position.x + posFix.x + val.x;
					v.y = position.y + posFix.y + val.y;
					v.z = position.z + posFix.z + val.z;
				}
			}
			else
			{
				v.x = ((Component)this).transform.position.x;
				v.y = ((Component)this).transform.position.y;
				v.z = ((Component)this).transform.position.z;
			}
			if (anime != null)
			{
				v.x += anime.v.x;
				v.y += anime.v.y;
				v.z += anime.v.z;
			}
			snapTimer += snapInterval;
		}
		renderParam.x = v.x;
		renderParam.y = v.y;
		renderParam.z = v.x;
		card.renderer.skip = true;
		if (card.renderer.usePass)
		{
			card.renderer.data.Draw(renderParam);
			return;
		}
		if (!card.renderer.hasActor)
		{
			card.renderer.OnEnterScreen();
		}
		if (Object.op_Implicit((Object)(object)card.renderer.actor))
		{
			card.renderer.actor.OnRender(renderParam);
			card.renderer.isSynced = false;
		}
	}

	public override void OnKill()
	{
		if (card != null && card.renderer.hasActor)
		{
			card.renderer.KillActor();
		}
	}
}
