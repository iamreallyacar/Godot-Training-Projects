public class InvOwnerEnchant : InvOwnerEffect
{
	public bool armor;

	public override bool CanTargetAlly => true;

	public override string langTransfer => "invEnchant";

	public override Thing CreateDefaultContainer()
	{
		int ele;
		if (armor)
		{
			ele = (superior ? 8256 : 8255);
		}
		else
		{
			ele = (superior ? 8251 : 8250);
		}
		return ThingGen.CreateScroll(ele);
	}

	public override bool ShouldShowGuide(Thing t)
	{
		if (t.category.IsChildOf(armor ? "armor" : "weapon"))
		{
			return t.category.id != "relic";
		}
		return false;
	}

	public override void _OnProcess(Thing t)
	{
		EffectId id;
		if (armor)
		{
			id = (superior ? EffectId.EnchantArmorGreat : EffectId.EnchantArmor);
		}
		else
		{
			id = (superior ? EffectId.EnchantWeaponGreat : EffectId.EnchantWeapon);
		}
		ActEffect.Proc(id, 100, state, t.GetRootCard(), t);
	}
}
