public class ThirstPersonInfo : EClass
{
	public string he;

	public string his;

	public string him;

	public string himself;

	public string your;

	public bool active;

	public bool thirdperson;

	public void Set(string n)
	{
		active = int.TryParse(n, out var _);
		if (active)
		{
			he = "it".lang();
			his = "its".lang();
			him = "it".lang();
			himself = "itself".lang();
			your = "somethings".lang();
			thirdperson = true;
		}
	}

	public void Set(Card c = null, bool forceThirdPerson = false)
	{
		if (c == null)
		{
			active = false;
			return;
		}
		active = true;
		if (c.IsPC && !forceThirdPerson)
		{
			he = "you".lang();
			his = "your".lang();
			him = "you".lang();
			himself = "yourself".lang();
			your = his;
			thirdperson = false;
		}
		else if (forceThirdPerson || Msg.alwaysVisible || (!EClass.pc.isBlind && EClass.pc.CanSee(c)))
		{
			ref string reference = ref he;
			string text;
			if (c.isChara)
			{
				text = (c.IsMale ? "he".lang() : "she".lang());
			}
			else
			{
				text = "it".lang();
			}
			reference = text;
			ref string reference2 = ref his;
			string text2;
			if (c.isChara)
			{
				text2 = (c.IsMale ? "his".lang() : "hers".lang());
			}
			else
			{
				text2 = "its".lang();
			}
			reference2 = text2;
			ref string reference3 = ref him;
			string text3;
			if (c.isChara)
			{
				text3 = (c.IsMale ? "him".lang() : "her".lang());
			}
			else
			{
				text3 = "it".lang();
			}
			reference3 = text3;
			ref string reference4 = ref himself;
			string text4;
			if (c.isChara)
			{
				text4 = (c.IsMale ? "himself".lang() : "herself".lang());
			}
			else
			{
				text4 = "itself".lang();
			}
			reference4 = text4;
			your = "ones".lang(c.Name);
			thirdperson = true;
		}
		else
		{
			he = "it".lang();
			his = "its".lang();
			him = "it".lang();
			himself = "itself".lang();
			your = (c.isChara ? "someones" : "somethings").lang();
			thirdperson = true;
		}
	}
}
