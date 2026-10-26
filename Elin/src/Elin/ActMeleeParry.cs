public class ActMeleeParry : ActMelee
{
	public override bool AllowCounter => false;

	public override bool AllowParry => false;

	public override bool ShouldRollMax => true;

	public override float BaseDmgMTP => 1.5f;
}
