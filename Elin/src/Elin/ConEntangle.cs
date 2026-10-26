public class ConEntangle : BadCondition
{
	public override int GetPhase()
	{
		return 0;
	}

	public override bool TryMove(Point p)
	{
		return false;
	}

	public override void Tick()
	{
		if (EClass.rnd(10) == 0 && owner.IsHumanSpeak)
		{
			Chara chara = owner;
			string idTopic;
			if (EClass.rnd(3) != 0)
			{
				if (EClass.rnd(3) != 0)
				{
					idTopic = ((EClass.rnd(3) == 0) ? "labor" : "restrained");
				}
				else
				{
					idTopic = "pervert";
				}
			}
			else
			{
				idTopic = "scold";
			}
			chara.Talk(idTopic);
		}
		base.Tick();
	}
}
