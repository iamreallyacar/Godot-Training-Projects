public class TraitBookSecret : TraitBookExp
{
	public override void OnRead(Chara c)
	{
		//IL_0074: Unknown result type (might be due to invalid IL or missing references)
		//IL_007a: Unknown result type (might be due to invalid IL or missing references)
		c.Say("book_secret", c);
		c.Say("dingExp", c);
		c.feat += (c.IsPC ? 1 : 4);
		if (c.IsPC)
		{
			EClass.player.stats.kumi++;
		}
		c.PlaySound("godbless");
		c.PlayEffect("aura_heaven");
		c.Say("spellbookCrumble", owner.Duplicate(1));
		owner.ModNum(-1);
	}
}
