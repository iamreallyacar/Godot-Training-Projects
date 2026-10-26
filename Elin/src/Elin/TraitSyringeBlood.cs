public class TraitSyringeBlood : TraitSyringe
{
	public override void TrySetHeldAct(ActPlan p)
	{
		p.pos.Charas.ForEach((Chara c) =>
		{
			p.TrySetAct("actInject".lang("", c.Name), () =>
			{
				EffectInject(EClass.pc, c);
				EClass.pc.PickOrDrop(EClass.pc.pos, CraftUtil.MakeBloodSample(EClass.pc, c));
				owner.ModNum(-1);
				return true;
			}, c);
		});
	}
}
