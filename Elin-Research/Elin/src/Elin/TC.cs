using UnityEngine;

public class TC : EMono
{
	public static GameSetting.RenderSetting.TCSetting _setting;

	public CardRenderer render;

	public Card owner => render.owner;

	public virtual bool isUI => false;

	public virtual Vector3 FixPos
	{
		get
		{
			//IL_0000: Unknown result type (might be due to invalid IL or missing references)
			return Vector3.zero;
		}
	}

	public void SetOwner(CardRenderer r)
	{
		render = r;
		OnSetOwner();
	}

	public virtual void OnSetOwner()
	{
	}

	public virtual void OnDraw(ref Vector3 pos)
	{
		//IL_0007: Unknown result type (might be due to invalid IL or missing references)
		//IL_000d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0012: Unknown result type (might be due to invalid IL or missing references)
		((Component)this).transform.position = pos + FixPos;
	}

	public void Kill()
	{
		OnKill();
		PoolManager.Despawn((Component)(object)this);
		render = null;
	}

	public virtual void OnKill()
	{
	}
}
