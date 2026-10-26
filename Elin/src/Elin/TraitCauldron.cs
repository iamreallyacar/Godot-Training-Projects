public class TraitCauldron : TraitCookingPot
{
	public override string IDReqEle(RecipeSource r)
	{
		string text;
		if (!((r.row as CardRow)?._origin == "dish"))
		{
			text = GetParam(1);
			if (text == null)
			{
				return "handicraft";
			}
		}
		else
		{
			text = "cooking";
		}
		return text;
	}

	public override bool Contains(RecipeSource r)
	{
		if (!(r.idFactory == "cauldron"))
		{
			return r.idFactory == "camppot";
		}
		return true;
	}
}
