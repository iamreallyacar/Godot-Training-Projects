public class TraitSyringe : Trait
{
	public override bool CanChangeHeight => false;

	public void EffectInject(Chara cc, Chara tc)
	{
		//IL_0039: Unknown result type (might be due to invalid IL or missing references)
		//IL_003f: Unknown result type (might be due to invalid IL or missing references)
		//IL_005f: Unknown result type (might be due to invalid IL or missing references)
		cc.PlaySound("syringe");
		cc.Say("syringe", cc, tc, owner.NameOne);
		tc.PlayEffect("blood").SetParticleColor(EClass.Colors.matColors[tc.material.alias].main).Emit(20);
		tc.AddBlood(2 + EClass.rnd(2));
	}
}
