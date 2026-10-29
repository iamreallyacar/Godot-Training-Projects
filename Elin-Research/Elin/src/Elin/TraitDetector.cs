public class TraitDetector : TraitItem
{
	public int interval;

	public override bool IsTool => true;

	public override bool CanStack => false;

	public string term => owner.c_idRefName;

	public override void TrySetHeldAct(ActPlan p)
	{
		if (p.IsSelf)
		{
			p.TrySetAct(LangUse, () => OnUse(EClass.pc), owner);
		}
	}

	public override bool OnUse(Chara c)
	{
		Dialog.InputName("dialogDetector", term, (bool cancel, string text) =>
		{
			if (!cancel)
			{
				owner.c_idRefName = text;
				Search();
			}
		});
		return false;
	}

	public override void OnHeld()
	{
		Search();
	}

	public override void OnTickHeld()
	{
		interval--;
		if (interval <= 0)
		{
			Search();
		}
	}

	public void Search()
	{
		if (term.IsEmpty())
		{
			return;
		}
		Card card = null;
		int num = 999;
		foreach (Thing thing in EClass._map.things)
		{
			if (!thing.isMasked && !thing.isRoofItem)
			{
				int num2 = EClass.pc.Dist(thing);
				if ((thing.id.ToLower().Contains(term.ToLower()) || thing.Name.ToLower().Contains(term.ToLower())) && num2 < num)
				{
					num = num2;
					card = thing;
				}
			}
		}
		interval = 10;
		if (card == null)
		{
			EClass.pc.PlaySound("detect_none");
		}
		else
		{
			string text;
			if (num <= 1)
			{
				text = "detected";
			}
			else if (num < 5)
			{
				text = "near";
			}
			else if (num < 15)
			{
				text = "medium";
			}
			else if (num < 30)
			{
				text = "far";
			}
			else
			{
				text = ((num < 50) ? "veryFar" : "superFar");
			}
			string text2 = "detect_" + text;
			EClass.pc.PlaySound(text2);
			interval = ((num <= 1) ? 1 : ((num < 5) ? 2 : ((num < 15) ? 4 : ((num < 30) ? 7 : 10))));
			WidgetMainText.ignoreStack = true;
			Msg.Say((LangGame.Has(text2) ? text2 : "beep").lang());
			WidgetMainText.ignoreStack = false;
		}
		owner.PlayAnime(AnimeID.Hop);
	}

	public override void SetName(ref string s)
	{
		if (!term.IsEmpty())
		{
			s = "_detect".lang(s, term);
		}
	}
}
