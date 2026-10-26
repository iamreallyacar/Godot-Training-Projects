public class ConBurning : BadCondition
{
	public override int GetPhase()
	{
		return 0;
	}

	public override void Tick()
	{
		//IL_002d: Unknown result type (might be due to invalid IL or missing references)
		//IL_0033: Unknown result type (might be due to invalid IL or missing references)
		if (value > 10)
		{
			value = 10;
		}
		if (EClass.rnd(2) == 0)
		{
			owner.PlayEffect("fire_step");
			owner.PlaySound("fire_step");
			owner.DamageHP(1 + EClass.rnd(owner.MaxHP / (owner.IsPowerful ? 200 : 20) + 3), AttackSource.Condition);
		}
		Mod(-1);
	}
}
