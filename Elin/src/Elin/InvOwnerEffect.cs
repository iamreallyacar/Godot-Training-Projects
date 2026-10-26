public class InvOwnerEffect(Card owner = null, Card container = null, CurrencyType _currency = CurrencyType.Money) : InvOwnerDraglet(owner, container, _currency)
{
	public Chara cc;

	public EffectId idEffect;

	public bool superior;

	public int power = 100;
}
