public class TraitSyringeUnicorn : TraitSyringe
{
	public override void TrySetHeldAct(ActPlan p)
	{
		p.pos.Charas.ForEach((Chara c) =>
		{
			p.TrySetAct("actInject".lang("", c.Name), () =>
			{
				//IL_002e: Unknown result type (might be due to invalid IL or missing references)
				//IL_0034: Unknown result type (might be due to invalid IL or missing references)
				EffectInject(EClass.pc, c);
				c.PlayEffect("heal");
				c.PlaySound("heal_tick");
				c.CureHost(CureType.Unicorn, 100, owner.blessedState);
				owner.ModNum(-1);
				return true;
			}, c);
		});
	}
}
