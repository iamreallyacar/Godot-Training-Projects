public class Zone_CaveElona : Zone
{
	public override bool UseFog => lv <= 0;

	public override ZoneTransition.EnterState RegionEnterState => ZoneTransition.EnterState.Bottom;
}
