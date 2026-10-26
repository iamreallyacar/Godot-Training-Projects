public class TraitIndulgence : TraitScroll
{
	public override void OnRead(Chara c)
	{
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		//IL_0026: Unknown result type (might be due to invalid IL or missing references)
		c.PlaySound("holyveil");
		c.PlayEffect("holyveil");
		Msg.Say("indulgence", c);
		if (c.IsPC)
		{
			EClass.player.ModKarma(20);
		}
		owner.ModNum(-1);
	}
}
