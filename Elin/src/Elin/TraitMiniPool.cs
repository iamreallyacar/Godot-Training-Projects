public class TraitMiniPool : Trait
{
	public override void OnStepped(Chara c)
	{
		//IL_000f: Unknown result type (might be due to invalid IL or missing references)
		//IL_0015: Invalid comparison between Unknown and I4
		if (c.IsPC)
		{
			if ((int)c.pccData.state == 2)
			{
				c.SetPCCState((PCCState)0);
				c.Say("cloth_wear", c);
			}
			else
			{
				c.SetPCCState((PCCState)2);
				c.Say("cloth_remove", c);
			}
			c.PlaySound("Material/leather_drop");
		}
	}
}
