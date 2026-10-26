public class TraitChangingRoom : TraitFloorSwitch
{
	public override bool UseAltTiles
	{
		get
		{
			if (owner.ExistsOnMap)
			{
				return owner.pos.HasChara;
			}
			return false;
		}
	}

	public override void OnActivateTrap(Chara c)
	{
		//IL_0020: Unknown result type (might be due to invalid IL or missing references)
		//IL_0026: Invalid comparison between Unknown and I4
		c.PlaySound("Material/leather_drop");
		bool flag = c.pccData == null || (int)c.pccData.state == 0;
		if (c.IsPCC)
		{
			c.SetPCCState((PCCState)(flag ? 2 : 0));
		}
		c.Say(flag ? "cloth_remove" : "cloth_wear", c);
	}
}
