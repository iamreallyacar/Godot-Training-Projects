using Newtonsoft.Json;

public class QuestDestZone : QuestRandom
{
	[JsonProperty]
	public int uidDest;

	[JsonProperty]
	public int uidTarget;

	public virtual bool IsDeliver => true;

	public Zone DestZone => RefZone.Get(uidDest);

	public override Chara DestChara
	{
		get
		{
			if (IsDeliver && DestZone == EClass._zone)
			{
				Chara chara = EClass._zone.FindChara(uidTarget);
				if (chara != null && chara.IsAliveInCurrentZone)
				{
					return EClass._zone.FindChara(uidTarget);
				}
			}
			return base.chara;
		}
	}

	public override string RefDrama3
	{
		get
		{
			if (DestZone != null)
			{
				return DestZone.Name;
			}
			return ClientZone?.Name ?? "???";
		}
	}

	public override string RefDrama4
	{
		get
		{
			string text;
			if (uidTarget != 0)
			{
				text = DestZone.dictCitizen.TryGetValue(uidTarget);
				if (text == null)
				{
					return "???";
				}
			}
			else
			{
				text = "";
			}
			return text;
		}
	}

	public void SetDest(Zone z, int target)
	{
		uidDest = z.uid;
		uidTarget = target;
	}
}
