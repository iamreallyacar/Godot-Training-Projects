using System.Collections.Generic;

public class AI_Deconstruct : AIAct
{
	public Card target;

	public bool IsValidTarget()
	{
		if (target != null && target.ExistsOnMap)
		{
			return target.isDeconstructing;
		}
		return false;
	}

	public override IEnumerable<Status> Run()
	{
		if (target != null)
		{
			target.SetDeconstruct(deconstruct: true);
		}
		else
		{
			target = EClass._map.props.deconstructing.RandomItem();
		}
		if (!IsValidTarget())
		{
			yield return Cancel();
		}
		yield return DoGoto(target);
		Progress_Custom seq = new Progress_Custom
		{
			canProgress = () => IsValidTarget(),
			onProgressBegin = () =>
			{
			},
			onProgress = (Progress_Custom p) =>
			{
				//IL_0031: Unknown result type (might be due to invalid IL or missing references)
				//IL_0037: Unknown result type (might be due to invalid IL or missing references)
				owner.PlaySound(target.material.GetSoundImpact());
				target.renderer.PlayAnime(AnimeID.Shiver);
			},
			onProgressComplete = () =>
			{
				target.Deconstruct();
			}
		}.SetDuration(30);
		yield return Do(seq);
	}
}
