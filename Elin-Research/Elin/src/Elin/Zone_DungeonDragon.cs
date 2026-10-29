public class Zone_DungeonDragon : Zone_DungeonUnfixed
{
	public override bool LockExit => lv <= -6;
}
