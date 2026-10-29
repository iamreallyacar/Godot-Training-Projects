public class Zone_Void : Zone_Dungeon
{
	public bool IsBossLV
	{
		get
		{
			if (lv % 5 == 0)
			{
				return GetTopZone().GetDeepestLv() == lv;
			}
			return false;
		}
	}

	public override string TextWidgetDate
	{
		get
		{
			if (Boss == null)
			{
				return "";
			}
			return "bossLevel".lang(Boss.Name);
		}
	}

	public override ZoneScaleType ScaleType => ZoneScaleType.Void;

	public override bool LockExit => IsBossLV;

	public override bool CanUnlockExit
	{
		get
		{
			if (Boss != null)
			{
				return Boss.isDead;
			}
			return true;
		}
	}

	public override string IDPlayList
	{
		get
		{
			if (!IsBossLV)
			{
				return base.IDPlayList;
			}
			return "Dungeon_Boss";
		}
	}

	public override void OnGenerateMap()
	{
		_dangerLv = 50;
		if (IsBossLV)
		{
			Boss = SpawnMob(null, SpawnSetting.Boss(DangerLv));
			Chara boss = Boss;
			Hostility hostility = (Boss.c_originalHostility = Hostility.Enemy);
			boss.hostility = hostility;
			foreach (Chara chara in EClass._map.charas)
			{
				if (chara.IsHostile())
				{
					chara.enemy = EClass.pc.party.members.RandomItem();
				}
			}
		}
		base.OnGenerateMap();
	}

	public override void OnActivate()
	{
		if (lv > MinLv && EClass._map.FindThing<TraitStairsDown>() == null && EClass._map.FindThing<TraitStairsLocked>() == null)
		{
			Thing t = ThingGen.Create(biome.style.GetIdStairs(upstairs: false), biome.style.matStairs);
			AddCard(t, EClass._map.GetCenterPos().GetNearestPoint(allowBlock: false, allowChara: false, allowInstalled: false)).Install();
		}
	}
}
