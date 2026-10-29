using UnityEngine;

public class DramaProp : EMono
{
	public SpriteRenderer sr;

	public AnimeTween aniEnter;

	public AnimeTween aniLeave;

	public void Enter()
	{
		aniEnter.Play(((Component)this).transform);
		OnEnter();
	}

	public virtual void OnEnter()
	{
	}

	public void Leave()
	{
		//IL_0013: Unknown result type (might be due to invalid IL or missing references)
		//IL_0027: Expected Obj, but got Unknown
		aniLeave.Play(((Component)this).transform, () =>
		{
			Kill();
		});
		OnLeave();
	}

	public virtual void OnLeave()
	{
	}

	public void Kill()
	{
		Object.Destroy((Object)(object)((Component)this).gameObject);
	}
}
