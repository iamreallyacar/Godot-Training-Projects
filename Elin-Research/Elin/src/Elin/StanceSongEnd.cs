using UnityEngine;

public class StanceSongEnd : BaseSong
{
	public override int IdAbility => 6753;

	public override void TickSong()
	{
		if (owner.IsPCFactionOrMinion && EClass._zone.isPeace)
		{
			return;
		}
		foreach (Chara item in owner.pos.ListCharasInRadius(owner, 4, (Chara c) => !c.IsDeadOrSleeping && c.IsHostile(owner)))
		{
			if (owner == null || !owner.ExistsOnMap)
			{
				break;
			}
			if (30 * Mathf.Min(power / 4, 100) / 100 > EClass.rnd(100))
			{
				int num;
				if (EClass.rnd(2) != 0)
				{
					num = ((EClass.rnd(2) == 0) ? 50401 : 50400);
				}
				else
				{
					num = 50402;
				}
				Act act = Element.Create(num, owner.CHA) as Act;
				ActEffect.ProcAt(EffectId.Hand, act.GetPower(owner), BlessedState.Normal, owner, item, item.pos, isNeg: true, new ActRef
				{
					act = act,
					aliasEle = act.source.aliasRef
				});
			}
		}
	}
}
