public class Zone_DungeonYeek : Zone_DungeonUnfixed
{
	public override bool LockExit => lv <= -4;
}
