public class TraitPlamoBox : TraitItem
{
	public override string LangUse => "actOpen";

	public override bool OnUse(Chara c)
	{
		if (EClass._zone.IsRegion)
		{
			Msg.SayCannotUseHere();
			return false;
		}
		if (owner.isNPCProperty)
		{
			Msg.Say("notGood");
			return false;
		}
		EClass.pc.Say("openDoor", EClass.pc, owner);
		string id;
		if (EClass.rnd(5) != 0)
		{
			id = ((EClass.rnd(4) == 0) ? "plamo_bird" : "plamo");
		}
		else
		{
			id = "plamo_stand";
		}
		Thing thing = ThingGen.Create(id);
		thing.DyeRandom();
		EClass.pc.Pick(thing);
		owner.ModNum(-1);
		return base.OnUse(c);
	}
}
