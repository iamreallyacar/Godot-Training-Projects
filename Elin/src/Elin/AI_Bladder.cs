using System.Collections.Generic;

public class AI_Bladder : AIAct
{
	public TraitBath toilet;

	public override IEnumerable<Status> Run()
	{
		if (toilet == null)
		{
			toilet = EClass._map.Installed.traits.GetTraitSet<TraitBath>().GetRandom() as TraitBath;
		}
		if (toilet == null)
		{
			yield return Cancel();
		}
		yield return DoGoto(toilet.owner);
		if (EClass._zone.IsPCFactionOrTent && toilet != null && toilet.owner.Dist(owner) == 1 && toilet.owner.sourceCard._origin == "bathtub")
		{
			owner._Move(toilet.owner.pos);
		}
		Progress_Custom seq = new Progress_Custom
		{
			onProgressBegin = () =>
			{
				owner.SetTempHand(-1, -1);
				owner.SetPCCState((PCCState)1);
				owner.SetCensored(enable: true);
				owner.PlaySound("water");
				owner.Kick(owner.pos, ignoreSelf: true);
				owner.pos.TalkWitnesses(owner, "disgust");
			},
			onProgress = (Progress_Custom p) =>
			{
				//IL_000e: Unknown result type (might be due to invalid IL or missing references)
				//IL_0014: Unknown result type (might be due to invalid IL or missing references)
				owner.renderer.PlayAnime(AnimeID.Shiver);
			},
			onProgressComplete = () =>
			{
				if (toilet == null || !toilet.ExistsOnMap || !toilet.owner.pos.Equals(owner.pos))
				{
					owner.hygiene.Mod(-30);
					EClass._map.SetLiquid(owner.pos.x, owner.pos.z, 1, 3);
				}
				else
				{
					owner.hygiene.Mod(10);
				}
				owner.ShowEmo(Emo.happy);
			}
		}.SetDuration(15, 5);
		yield return Do(seq);
	}

	public override void OnReset()
	{
		owner.SetPCCState((PCCState)0);
		owner.SetCensored(enable: false);
	}
}
