using System.Collections.Generic;

public class VirtualDate : Date
{
	public static Date current;

	public bool IsRealTime;

	public HashSet<int> sunMap;

	public BranchMap branchMap;

	public static bool IsActive => current != null;

	public VirtualDate(int elapsedHours = 0)
	{
		for (int i = 0; i < raw.Length; i++)
		{
			raw[i] = EClass.world.date.raw[i];
		}
		min = 0;
		while (elapsedHours > 0)
		{
			hour--;
			if (hour < 0)
			{
				hour = 23;
				day--;
				if (day <= 0)
				{
					day = 30;
					month--;
					if (month <= 0)
					{
						month = 12;
						year--;
					}
				}
			}
			elapsedHours--;
		}
	}

	public BranchMap GetBranchMap()
	{
		if (branchMap == null)
		{
			branchMap = new BranchMap();
			branchMap.Refresh();
		}
		return branchMap;
	}

	public void BuildSunMap()
	{
		sunMap = new HashSet<int>();
		foreach (Card sun in EClass._map.props.installed.traits.suns)
		{
			foreach (Point item in sun.trait.ListPoints(null, onlyPassable: false))
			{
				sunMap.Add(item.index);
			}
		}
	}

	public void SimulateHour()
	{
		hour++;
		if (hour >= 24)
		{
			hour = 0;
			SimulateDay();
		}
		EClass._zone.OnSimulateHour(this);
	}

	public void SimulateDay()
	{
		day++;
		if (day > 30)
		{
			day = 1;
			SimulateMonth();
		}
		EClass._zone.OnSimulateDay(this);
	}

	public void SimulateMonth()
	{
		month++;
		if (month > 12)
		{
			month = 1;
			SimulateYear();
		}
		EClass._zone.OnSimulateMonth(this);
	}

	public void SimulateYear()
	{
		year++;
	}
}
