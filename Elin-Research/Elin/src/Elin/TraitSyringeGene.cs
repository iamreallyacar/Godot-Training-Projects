public class TraitSyringeGene : TraitSyringe
{
	public override void TrySetHeldAct(ActPlan p)
	{
		p.pos.Charas.ForEach((Chara c) =>
		{
			p.TrySetAct("actInject".lang("", c.Name), () =>
			{
				//IL_00b4: Unknown result type (might be due to invalid IL or missing references)
				//IL_00ba: Unknown result type (might be due to invalid IL or missing references)
				EffectInject(EClass.pc, c);
				c.AddCondition<ConHallucination>(50);
				TraitGeneMachine traitGeneMachine = c.pos.FindThing<TraitGeneMachine>();
				if (traitGeneMachine != null && traitGeneMachine.GetTarget() == c)
				{
					int remainingHours = EClass.world.date.GetRemainingHours(c.conSuspend.dateFinish);
					remainingHours = remainingHours * 2 / 3 - 10;
					if (remainingHours < 0)
					{
						remainingHours = 0;
					}
					c.conSuspend.dateFinish = EClass.world.date.GetRaw(remainingHours);
					c.PlayEffect("heal_tick");
					c.PlaySound("heal_tick");
				}
				else
				{
					c.ModCorruption(-50);
				}
				owner.ModNum(-1);
				return true;
			}, c);
		});
	}
}
