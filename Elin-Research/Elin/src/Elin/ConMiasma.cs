using System;
using System.Collections.Generic;
using UnityEngine;

public class ConMiasma : TimeDebuff
{
	public override bool IsElemental => true;

	public void SetResistPenetrationLevel(Chara tc, Chara cc)
	{
		refVal2 = tc.GetResistPenetrationLevel(refVal, AttackSource.Condition, cc);
	}

	public override void Tick()
	{
		Dice dice = Dice.Create("miasma_", power);
		try
		{
			owner.DamageHP(dice.Roll(), refVal, EClass.rnd(power / 2) + power / 4, AttackSource.Condition, null, showEffect: true, null, null, refVal2);
			if (owner.IsAliveInCurrentZone && value > 1)
			{
				for (int i = 0; i < 6; i++)
				{
					foreach (Chara chara in owner.pos.GetRandomPoint(2).Charas)
					{
						if ((!owner.IsPCFaction || chara.IsPCFaction) && (owner.IsPCFaction || !chara.IsPCFaction) && chara.IsFriendOrAbove(owner) && !chara.HasCondition<ConMiasma>())
						{
							Condition condition = chara.AddCondition(Condition.Create(power / 2, (ConMiasma con) =>
							{
								con.givenByPcParty = givenByPcParty;
								con.SetElement(refVal);
								con.refVal2 = refVal2;
							}));
							if (condition != null)
							{
								condition.value = value - 1;
							}
							if (EClass.rnd(2) == 0)
							{
								break;
							}
						}
					}
				}
			}
		}
		catch (Exception ex)
		{
			Debug.Log((object)ex.Message);
			Debug.Log((object)owner);
			Debug.Log((object)refVal);
		}
		Mod(-1);
	}

	public override void OnWriteNote(List<string> list)
	{
		Dice dice = Dice.Create("miasma_", power);
		list.Add("hintDOT".lang(dice.ToString(), sourceElement.GetName().ToLower()));
	}
}
